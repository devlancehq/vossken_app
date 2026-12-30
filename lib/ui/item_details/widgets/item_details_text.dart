import '../../../domain/models/item/field_kind.dart';
import '../../../domain/models/item/item_field.dart';
import '../../../domain/models/item/item_icon.dart';
import '../../../domain/models/item/vault_item.dart';
import '../../../l10n/l10n.dart';
import '../../core/field_values.dart';
import '../view_models/item_details_viewmodel.dart';
import 'item_details_view.dart';

extension VaultItemText on VaultItem {
  String title(AppLocalizations l10n) =>
      unsupported ? l10n.itemUnsupportedTitle : name;

  /// What deleting the item means, with a warning about data that its passkeys
  /// may protect.
  String deleteText(AppLocalizations l10n) {
    final passkeys = fields.where((field) => field.mayProtectData).toList();
    return [
      l10n.itemDeleteText(fields.length),
      if (passkeys.length == 1)
        l10n.itemDeletePasskeyText(passkeys.single.website)
      else if (passkeys.isNotEmpty)
        l10n.itemDeletePasskeysText,
    ].join('\n\n');
  }
}

extension ItemFieldText on ItemField {
  ItemIcon get icon => ItemIcon.forKinds([?kind]);

  /// What stands above the value.
  String title(AppLocalizations l10n) => unknown
      ? l10n.fieldUnknown
      : wordCount == null
      ? label
      : '$label · $wordCount';

  String actionLabel(
    AppLocalizations l10n,
    FieldAction action, {
    bool copied = false,
  }) => switch (action) {
    FieldAction.show => l10n.showSecret(label),
    FieldAction.hide => l10n.hideSecret(label),
    FieldAction.open => l10n.fieldOpenAction(label),
    FieldAction.saveFile => l10n.fieldSaveFileAction(label),
    FieldAction.copy =>
      copied ? l10n.fieldCopied : l10n.fieldCopyAction(label),
  };
}

extension FieldDisplay on ItemDetailsViewModel {
  /// The value as the user reads it, with dots for a hidden one.
  String textOf(AppLocalizations l10n, ItemField field) {
    if (field.unknown) return l10n.fieldUnknownText;
    if (isEmpty(field)) return l10n.fieldEmpty;
    final value = valueOf(field);
    return switch (field.kind) {
      FieldKind.totp => value == null ? maskedCode : formatCode(value),
      // The full address is what gets copied and opened.
      FieldKind.url when value != null => _shortUrl(value),
      FieldKind.date when value != null => formatDate(value),
      _ => value ?? maskedValue,
    };
  }

  /// The words of a revealed wallet words field.
  List<String>? wordsOf(ItemField field) =>
      field.kind == FieldKind.walletWords ? valueOf(field)?.split(' ') : null;

  /// Whether [textOf] is a placeholder instead of the value.
  bool isPlaceholder(ItemField field) => field.unknown || isEmpty(field);
}

/// Such as "changed 2 days ago".
String changedText(AppLocalizations l10n, DateTime changedAt, DateTime now) {
  DateTime day(DateTime time) {
    final local = time.toLocal();
    return DateTime.utc(local.year, local.month, local.day);
  }

  final days = day(now).difference(day(changedAt)).inDays;
  return switch (days) {
    < 1 => l10n.itemChangedToday,
    1 => l10n.itemChangedYesterday,
    < 7 => l10n.itemChangedDays(days),
    < 30 => l10n.itemChangedWeeks(days ~/ 7),
    < 365 => l10n.itemChangedMonths(days ~/ 30),
    _ => l10n.itemChangedYears(days ~/ 365),
  };
}

/// Without `https://`, and without the slash after a bare host.
String _shortUrl(String url) => url
    .replaceFirst('https://', '')
    .replaceFirstMapped(RegExp(r'^([^/]+)/$'), (match) => match[1]!);
