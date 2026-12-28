import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../field_text.dart';

/// Tells how a passkey gets into the vault, or that the system is too old.
Future<void> showPasskeyInfoSheetAndroid(
  BuildContext context, {
  String? systemWithoutPasskeys,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (context) => _Sheet(systemWithoutPasskeys),
);

class _Sheet extends StatelessWidget {
  const _Sheet(this.systemWithoutPasskeys);

  final String? systemWithoutPasskeys;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.passkeyInfoTitle,
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
              child: Text(
                l10n.passkeyInfoText,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            if (systemWithoutPasskeys case final version?)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                leading: Icon(Icons.info_outline, color: colors.primary),
                title: Text(l10n.passkeysUnsupported),
                subtitle: Text(l10n.passkeysUnsupportedTextAndroid(version)),
              )
            else
              for (final (index, (title, text)) in passkeySteps(l10n).indexed)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  leading: CircleAvatar(
                    radius: 14,
                    backgroundColor: colors.secondaryContainer,
                    foregroundColor: colors.onSecondaryContainer,
                    child: Text(
                      '${index + 1}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onSecondaryContainer,
                      ),
                    ),
                  ),
                  title: Text(title),
                  subtitle: Text(text),
                ),
            const SizedBox(height: 16),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.passkeyInfoAction),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
