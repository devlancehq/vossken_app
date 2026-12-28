import 'package:flutter/widgets.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';
import '../../../core/ui/desktop/password_dialog_desktop.dart';
import '../../view_models/sync_password_viewmodel.dart';
import '../sync_password_form.dart';

/// Asks for the master password. Returns true once sync goes on.
Future<bool?> showSyncPasswordDialogDesktop(
  BuildContext context,
  SyncPasswordReason reason,
) => showDialogDesktop<bool>(
  context: context,
  barrierLabel: context.l10n.cancelAction,
  builder: (context) => SyncPasswordForm(
    reason: reason,
    builder: (context, form) => PasswordDialogDesktop(form: form),
  ),
);
