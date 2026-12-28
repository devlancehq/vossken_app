import 'package:flutter/widgets.dart';

import '../../../domain/models/conflict/conflict_choice.dart';
import '../../../domain/models/conflict/conflict_comparison.dart';
import '../../../domain/models/conflict/item_conflict.dart';
import '../../../domain/models/conflict/version_origin.dart';
import '../../../domain/models/item/field_kind.dart';
import '../../../domain/models/item/item_field.dart';
import '../../../domain/models/item/item_icon.dart';
import '../../../domain/models/item/item_summary.dart';
import '../../../l10n/l10n.dart';
import '../../core/field_values.dart';
import '../view_models/conflict_viewmodel.dart';
import '../view_models/conflicts_viewmodel.dart';
import 'sync_text.dart';

extension ConflictItemText on ItemSummary {
  String title(AppLocalizations l10n) =>
      unsupported ? l10n.itemUnsupportedTitle : name;
}

extension VersionOriginText on VersionOrigin {
  String device(AppLocalizations l10n) => thisDevice
      ? l10n.conflictThisDevice
      : switch (deviceName) {
          null || '' => l10n.conflictUnknownDevice,
          final name => name,
        };
}

extension ItemConflictText on ItemConflict {
  /// Where else the item was changed, if that is known.
  String details(BuildContext context) {
    final l10n = context.l10n;
    final origins = [?copyOrigin, ?itemOrigin];
    if (origins.isEmpty) return l10n.conflictRowUnknown;
    final origin = origins.firstWhere(
      (origin) => !origin.thisDevice,
      orElse: () => origins.first,
    );
    return l10n.conflictRowOrigin(
      origin.device(l10n),
      timeText(context, origin.at),
    );
  }
}

extension ConflictOutcomeText on ConflictOutcome {
  String text(AppLocalizations l10n) =>
      l10n.conflictOutcome(choice.name, name);
}

/// A line of the comparison.
typedef ConflictRow = ({
  ItemIcon? icon,
  String label,
  String title,
  String text,

  /// Null for the name and the folder.
  FieldComparison? field,
});

extension ConflictText on ConflictViewModel {
  /// The item's name, or an empty text until it is loaded.
  String itemName(AppLocalizations l10n) => switch (comparison?.item) {
    null => '',
    final item => item.unsupported ? l10n.itemUnsupportedTitle : item.name,
  };

  String lead(AppLocalizations l10n) {
    final name = itemName(l10n);
    final first = comparison?.itemOrigin?.device(l10n);
    final second = comparison?.copyOrigin?.device(l10n);
    return first == null || second == null || first == second
        ? l10n.conflictLead(name)
        : l10n.conflictLeadDevices(name, first, second);
  }

  /// What differs comes first.
  List<ConflictRow> rows(AppLocalizations l10n) {
    final comparison = this.comparison;
    if (comparison == null) return const [];
    ConflictRow row(String label, String current, String other) => (
      icon: null,
      label: label,
      title: l10n.conflictDifferent(label),
      text: l10n.conflictValues(current, other),
      field: null,
    );
    String path(List<String> names) =>
        names.isEmpty ? l10n.itemNoFolder : names.join(' › ');
    return [
      if (!comparison.sameName)
        row(l10n.newItemNameLabel, comparison.item.name, comparison.copy.name),
      if (!comparison.sameFolder)
        row(l10n.conflictFolder, path(itemPath), path(copyPath)),
      for (final field in comparison.fields)
        if (!field.same) _row(l10n, field),
      for (final field in comparison.fields)
        if (field.same) _row(l10n, field),
    ];
  }

  ConflictRow _row(AppLocalizations l10n, FieldComparison comparison) {
    final field = comparison.field;
    final label = field.unknown ? l10n.fieldUnknown : field.label;
    return (
      icon: ItemIcon.forKinds([?field.kind]),
      label: label,
      title: comparison.same
          ? l10n.conflictSame(label)
          : l10n.conflictDifferent(label),
      text: _values(l10n, comparison),
      field: comparison,
    );
  }

  String _values(AppLocalizations l10n, FieldComparison field) {
    final shown = revealed(field);
    final current = _value(l10n, field.inItem, shown?.inItem);
    final other = _value(l10n, field.inCopy, shown?.inCopy);
    if (field.same) return current;
    // Such as another label, or a setup key that is never shown.
    final saysNothing =
        current == other && !canReveal(field) ||
        field.inItem != null &&
            field.inCopy != null &&
            field.field.kind == FieldKind.totp;
    return saysNothing
        ? l10n.conflictDetailsDiffer
        : l10n.conflictValues(current, other);
  }

  String _value(AppLocalizations l10n, ItemField? field, String? revealed) {
    if (field == null) return l10n.conflictMissing;
    if (field.unknown) return l10n.fieldUnknownText;
    final part = field.mainPart;
    if (part == null) return field.summary ?? '';
    if (part.empty) return l10n.fieldEmpty;
    final value = revealed ?? part.value;
    return switch (field.kind) {
      FieldKind.totp => maskedCode,
      FieldKind.key when field.isFile => field.fileName ?? maskedValue,
      FieldKind.date when value != null => formatDate(value),
      _ => value ?? maskedValue,
    };
  }

  String choiceTitle(BuildContext context, ConflictChoice choice) {
    final l10n = context.l10n;
    String version(String name, VersionOrigin? origin) => origin == null
        ? name
        : l10n.conflictOrigin(
            name,
            origin.device(l10n),
            timeText(context, origin.at),
          );
    return switch (choice) {
      ConflictChoice.current => version(
        l10n.conflictCurrent,
        comparison?.itemOrigin,
      ),
      ConflictChoice.other => version(
        l10n.conflictOther,
        comparison?.copyOrigin,
      ),
      ConflictChoice.both => l10n.conflictBoth,
    };
  }

  String choiceText(AppLocalizations l10n, ConflictChoice choice) =>
      switch (choice) {
        ConflictChoice.current => l10n.conflictCurrentText,
        ConflictChoice.other => l10n.conflictOtherText,
        ConflictChoice.both => l10n.conflictBothText(
          comparison?.copy.name ?? '',
        ),
      };
}
