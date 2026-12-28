import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/password_dialog_android.dart';
import '../settings_text.dart';
import '../vault_delete_form.dart';

Future<void> showVaultDeleteDialogAndroid(
  BuildContext context, {
  required DateTime? lastBackup,
  required String syncHost,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => VaultDeleteForm(
      title: context.l10n.vaultDeleteTitle,
      text: syncHost.isNotEmpty
          ? context.l10n.vaultDeleteTextSynced(syncHost)
          : lastBackup == null
          ? context.l10n.vaultDeleteText
          : context.l10n.vaultDeleteTextBackup(backupDate(lastBackup)),
      onError: showErrorAndroid,
      builder: (context, form) =>
          PasswordDialogAndroid(form: form, isDestructive: true),
    ),
  );
}
