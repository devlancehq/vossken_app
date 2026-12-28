import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/android_theme.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/field_error_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/secret_key_field_android.dart';
import '../../../core/ui/android/visibility_button_android.dart';
import '../../view_models/restore_vault_viewmodel.dart';
import '../restore_vault_form.dart';

class RestoreVaultScreenAndroid extends StatelessWidget {
  const RestoreVaultScreenAndroid({super.key, required this.viewModel});

  final RestoreVaultViewModel viewModel;

  @override
  Widget build(BuildContext context) => RestoreVaultForm(
    viewModel: viewModel,
    onError: showErrorAndroid,
    builder: (context, form) {
      final theme = Theme.of(context);
      final colors = theme.colorScheme;
      final l10n = context.l10n;
      final viewModel = form.viewModel;
      final hasFile = viewModel.info != null;
      return Scaffold(
        appBar: AppBar(),
        body: AbsorbPointer(
          absorbing: form.isRunning,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Text(
                        l10n.restoreVaultTitle,
                        style: theme.textTheme.headlineSmall,
                      ),
                      Text(
                        l10n.restoreVaultSubtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                GroupedList(
                  children: [
                    if (hasFile)
                      ListTile(
                        leading: const GroupedListIcon(
                          Icons.description_outlined,
                        ),
                        title: Text(viewModel.fileName),
                        subtitle: Text(form.fileDetails),
                        trailing: TextButton(
                          onPressed: form.pick,
                          child: Text(l10n.backupImportChange),
                        ),
                        contentPadding: const EdgeInsetsDirectional.only(
                          start: 16,
                          end: 8,
                        ),
                      )
                    else
                      ListTile(
                        leading: const GroupedListIcon(
                          Icons.upload_file_outlined,
                        ),
                        title: Text(l10n.backupImportChoose),
                        subtitle: Text(l10n.backupImportChooseText),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: form.pick,
                      ),
                  ],
                ),
                if (form.fileError case final error?)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: FieldErrorAndroid(error),
                  ),
                if (hasFile) ...[
                  TextField(
                    key: const ValueKey('password'),
                    controller: form.password,
                    focusNode: form.passwordFocus,
                    obscureText: viewModel.obscurePassword,
                    enableSuggestions: false,
                    autocorrect: false,
                    textInputAction: TextInputAction.next,
                    onChanged: viewModel.setPassword,
                    // The default would focus the visibility button first.
                    onEditingComplete: form.secretKeyFocus.requestFocus,
                    decoration: InputDecoration(
                      labelText: l10n.createVaultPasswordLabel,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: VisibilityButtonAndroid(
                        obscured: viewModel.obscurePassword,
                        onPressed: viewModel.toggleObscurePassword,
                      ),
                    ),
                  ),
                  SecretKeyFieldAndroid(
                    key: const ValueKey('secretKey'),
                    label: l10n.emergencyKitSecretKey,
                    controller: form.secretKey,
                    focusNode: form.secretKeyFocus,
                    onChanged: viewModel.setSecretKey,
                    onEditingComplete: form.secretKeyFocus.unfocus,
                    help: l10n.restoreVaultKeysHelp,
                    error: form.secretKeyError,
                  ),
                ],
              ],
            ),
          ),
        ),
        // The scaffold leaves this bar behind the keyboard.
        bottomNavigationBar: hasFile
            ? Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: BottomAppBar(
                  height: 80,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: FilledButton(
                    style: AndroidTheme.largeButton(context),
                    onPressed: form.submit,
                    child: form.isRunning
                        ? const SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(strokeWidth: 3),
                          )
                        : Text(l10n.restoreVaultAction),
                  ),
                ),
              )
            : null,
      );
    },
  );
}
