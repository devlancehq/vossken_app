import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';

/// Asks what happens to the copy on the server. Returns whether to delete it,
/// or null to leave sync on.
Future<bool?> showSyncTurnOffSheetAndroid(BuildContext context) =>
    showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => const _Sheet(),
    );

class _Sheet extends StatefulWidget {
  const _Sheet();

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  bool _deletes = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    Widget option(bool deletes, String title, String text) =>
        RadioListTile<bool>(
          value: deletes,
          controlAffinity: ListTileControlAffinity.trailing,
          title: Text(title),
          subtitle: Text(text),
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                l10n.syncTurnOffTitle,
                style: theme.textTheme.titleLarge,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 16),
              child: Text(
                l10n.syncTurnOffText,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            RadioGroup<bool>(
              groupValue: _deletes,
              onChanged: (value) => setState(() => _deletes = value ?? false),
              child: Column(
                children: [
                  option(
                    false,
                    l10n.syncTurnOffKeep,
                    l10n.syncTurnOffKeepText,
                  ),
                  option(
                    true,
                    l10n.syncTurnOffDelete,
                    l10n.syncTurnOffDeleteText,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: 8,
              overflowSpacing: 8,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancelAction),
                ),
                FilledButton(
                  style: _deletes
                      ? FilledButton.styleFrom(
                          backgroundColor: colors.error,
                          foregroundColor: colors.onError,
                        )
                      : null,
                  onPressed: () => Navigator.of(context).pop(_deletes),
                  child: Text(
                    _deletes ? l10n.syncTurnOffDeleteAction : l10n.syncTurnOff,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
