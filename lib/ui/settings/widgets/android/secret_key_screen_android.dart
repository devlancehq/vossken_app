import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/android_theme.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/password_dialog_android.dart';
import '../../../core/ui/android/secret_key_card_android.dart';
import '../../../core/ui/icon_note.dart';
import '../../view_models/secret_key_viewmodel.dart';
import '../secret_key_view.dart';

class SecretKeyScreenAndroid extends StatelessWidget {
  const SecretKeyScreenAndroid({super.key, required this.viewModel});

  final SecretKeyViewModel viewModel;

  static Future<Exception?> _confirm(
    BuildContext context,
    SecretKeyViewModel viewModel,
  ) => showDialog<Exception>(
    context: context,
    builder: (context) => SecretKeyConfirmForm(
      viewModel: viewModel,
      builder: (context, form) => PasswordDialogAndroid(form: form),
    ),
  );

  @override
  Widget build(BuildContext context) => SecretKeyView(
    viewModel: viewModel,
    confirm: _confirm,
    onError: showErrorAndroid,
    builder: (context, view) {
      final theme = Theme.of(context);
      final l10n = context.l10n;
      final viewModel = view.viewModel;
      final isShown = viewModel.isShown;
      final noteStyle = theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      );
      return Scaffold(
        appBar: AppBar(title: Text(l10n.emergencyKitSecretKey)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  isShown ? l10n.secretKeyShownLead : l10n.secretKeyLead,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (isShown) ...[
                SecretKeyCardAndroid(
                  secretKey: viewModel.visibleSecretKey,
                  isCaptured: viewModel.isCaptured,
                  copied: viewModel.copied,
                  onCopy: view.copy,
                  onSavePdf: view.savePdf,
                ),
                IconNote(
                  icon: Icons.timer_outlined,
                  text: l10n.secretKeyHides(
                    SecretKeyViewModel.shownFor.inSeconds,
                  ),
                  style: noteStyle,
                ),
                IconNote(
                  icon: Icons.screenshot_monitor_outlined,
                  text: l10n.secretKeyScreenshots,
                  style: noteStyle,
                ),
              ] else ...[
                GroupedList(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.key_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(l10n.secretKeySaved),
                      subtitle: Text(l10n.secretKeyStoreAndroid),
                    ),
                  ],
                ),
                IconNote(
                  icon: Icons.description_outlined,
                  text: l10n.secretKeyKit,
                  style: noteStyle,
                ),
              ],
            ],
          ),
        ),
        bottomNavigationBar: BottomAppBar(
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: isShown
              ? OutlinedButton.icon(
                  style: AndroidTheme.largeButton(context),
                  onPressed: viewModel.hide,
                  icon: const Icon(Icons.visibility_off_outlined),
                  label: Text(l10n.secretKeyHide),
                )
              : FilledButton(
                  style: AndroidTheme.largeButton(context),
                  onPressed: view.show,
                  child: Text(l10n.secretKeyShow),
                ),
        ),
      );
    },
  );
}
