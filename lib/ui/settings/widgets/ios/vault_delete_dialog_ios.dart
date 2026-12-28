import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/password_dialog_ios.dart';
import '../settings_text.dart';
import '../vault_delete_form.dart';

Future<void> showVaultDeleteDialogIos(
  BuildContext context, {
  required DateTime? lastBackup,
  required String syncHost,
}) {
  return showCupertinoDialog<void>(
    context: context,
    builder: (context) => VaultDeleteForm(
      title: context.l10n.vaultDeleteTitle,
      text: syncHost.isNotEmpty
          ? context.l10n.vaultDeleteTextSynced(syncHost)
          : lastBackup == null
          ? context.l10n.vaultDeleteText
          : context.l10n.vaultDeleteTextBackup(backupDate(lastBackup)),
      onError: showErrorIos,
      builder: (context, form) =>
          PasswordDialogIos(form: form, isDestructive: true),
    ),
  );
}
