import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/password_dialog_desktop.dart';
import '../settings_text.dart';
import '../vault_delete_form.dart';

/// Returns true if the user wants to export a backup first.
Future<bool?> showVaultDeleteDialogDesktop(
  BuildContext context, {
  required DateTime? lastBackup,
  required String syncHost,
}) {
  return showDialogDesktop<bool>(
    context: context,
    barrierLabel: context.l10n.cancelAction,
    builder: (context) => VaultDeleteForm(
      title: context.l10n.vaultDeleteTitleDesktop,
      text: syncHost.isNotEmpty
          ? context.l10n.vaultDeleteTextSyncedDesktop(syncHost)
          : context.l10n.vaultDeleteTextDesktop,
      onError: showErrorDesktop,
      builder: (context, form) => PasswordDialogDesktop(
        form: form,
        isDestructive: true,
        warning: syncHost.isNotEmpty
            ? context.l10n.vaultDeleteWarningSyncedDesktop
            : lastBackup == null
            ? context.l10n.vaultDeleteWarningDesktop
            : context.l10n.vaultDeleteWarningBackupDesktop(
                backupDate(lastBackup),
              ),
        otherAction: ShadButton.outline(
          enabled: !form.isBusy,
          onPressed: () => Navigator.of(context).pop(true),
          child: Flexible(
            child: Text(
              context.l10n.backupExportFirst,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    ),
  );
}
