import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/item/field_kind.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/item_icons.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../field_text.dart';
import 'passkey_info_sheet_android.dart';

/// Returns the kind of the new field. A passkey can't be added by hand, so
/// that choice only leads to an explanation.
/// [systemWithoutPasskeys] is the system's version if it is too old for them.
Future<FieldKind?> showFieldKindSheetAndroid(
  BuildContext context, {
  String? systemWithoutPasskeys,
}) async {
  final kind = await showModalBottomSheet<FieldKind>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => const FieldKindSheetAndroid(),
  );
  if (kind != FieldKind.passkey) return kind;
  if (context.mounted) {
    await showPasskeyInfoSheetAndroid(
      context,
      systemWithoutPasskeys: systemWithoutPasskeys,
    );
  }
  return null;
}

class FieldKindSheetAndroid extends StatelessWidget {
  const FieldKindSheetAndroid({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final l10n = context.l10n;
    final header = text.titleSmall?.copyWith(color: colors.primary);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(l10n.addFieldAction, style: text.titleLarge),
                  Text(
                    l10n.addFieldText,
                    style: text.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Semantics(
                header: true,
                child: Text(l10n.addFieldBasic, style: header),
              ),
            ),
            const _KindList(visibleKinds),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Semantics(
                header: true,
                child: Text(l10n.addFieldHidden, style: header),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                spacing: 8,
                children: [
                  Icon(
                    Icons.visibility_off_outlined,
                    size: 16,
                    color: colors.onSurfaceVariant,
                  ),
                  Expanded(
                    child: Text(
                      l10n.addFieldHiddenHelp,
                      style: text.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const _KindList([...hiddenKinds, FieldKind.passkey]),
          ],
        ),
      ),
    );
  }
}

class _KindList extends StatelessWidget {
  const _KindList(this.kinds);

  final List<FieldKind> kinds;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GroupedList(
      children: [
        for (final kind in kinds)
          ListTile(
            leading: GroupedListIcon(kind.icon.android),
            title: Text(kind.title(l10n)),
            subtitle: Text(kind.details(l10n)),
            onTap: () => Navigator.of(context).pop(kind),
          ),
      ],
    );
  }
}
