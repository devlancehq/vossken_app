import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/android_theme.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/visibility_button_android.dart';
import '../../../core/ui/icon_note.dart';
import '../../view_models/backup_export_viewmodel.dart';
import '../backup_export_form.dart';

class BackupExportScreenAndroid extends StatelessWidget {
  const BackupExportScreenAndroid({super.key, required this.viewModel});

  final BackupExportViewModel viewModel;

  @override
  Widget build(BuildContext context) => BackupExportForm(
    viewModel: viewModel,
    text: context.l10n.backupExportLead,
    action: context.l10n.backupExportAction,
    onError: showErrorAndroid,
    builder: (context, form) {
      final theme = Theme.of(context);
      final l10n = context.l10n;
      final supporting = theme.colorScheme.onSurfaceVariant;
      return Scaffold(
        appBar: AppBar(title: Text(form.title)),
        body: AbsorbPointer(
          absorbing: form.isBusy,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    form.text,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: supporting,
                    ),
                  ),
                ),
                GroupedList(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.inventory_2_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(l10n.backupExportWhole),
                      subtitle: Text(l10n.backupExportWholeText),
                    ),
                  ],
                ),
                TextField(
                  focusNode: form.focus,
                  autofocus: true,
                  obscureText: form.obscured,
                  enableSuggestions: false,
                  autocorrect: false,
                  textInputAction: TextInputAction.done,
                  onChanged: form.setPassword,
                  onEditingComplete: form.submitFromKeyboard,
                  decoration: InputDecoration(
                    labelText: l10n.createVaultPasswordLabel,
                    prefixIcon: const Icon(Icons.lock_outline),
                    helperText: l10n.backupExportConfirm,
                    helperMaxLines: 3,
                    errorText: form.error,
                    errorMaxLines: 3,
                    suffixIcon: VisibilityButtonAndroid(
                      obscured: form.obscured,
                      onPressed: form.toggleObscured,
                    ),
                  ),
                ),
                IconNote(
                  icon: Icons.history,
                  text: l10n.backupExportOld,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: supporting,
                  ),
                ),
              ],
            ),
          ),
        ),
        // The scaffold leaves this bar behind the keyboard.
        bottomNavigationBar: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: BottomAppBar(
            height: 80,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: FilledButton(
              style: AndroidTheme.largeButton(context),
              onPressed: form.submit,
              child: form.isBusy
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    )
                  : Text(form.action),
            ),
          ),
        ),
      );
    },
  );
}
