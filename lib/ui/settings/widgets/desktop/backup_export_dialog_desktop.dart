import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/backup/export_result.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/password_dialog_desktop.dart';
import '../../view_models/backup_export_viewmodel.dart';
import '../backup_export_form.dart';

/// Returns the result once a backup is saved.
Future<ExportResult?> showBackupExportDialogDesktop(BuildContext context) {
  return showDialogDesktop<ExportResult>(
    context: context,
    barrierLabel: context.l10n.cancelAction,
    builder: (context) => ChangeNotifierProvider(
      create: (context) => BackupExportViewModel(
        backupExportUseCase: context.read(),
        autoLockRepository: context.read(),
      ),
      builder: (context, _) => BackupExportForm(
        viewModel: context.read(),
        text: context.l10n.backupExportLeadDesktop,
        action: context.l10n.backupExportActionDesktop,
        onError: showErrorDesktop,
        builder: (context, form) => PasswordDialogDesktop(
          form: form,
          help: context.l10n.backupExportConfirmDesktop,
          note: context.l10n.backupExportOld,
        ),
      ),
    ),
  );
}
