import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../core/ui/ios/password_dialog_ios.dart';
import '../../view_models/sync_password_viewmodel.dart';
import '../sync_password_form.dart';

/// Asks for the master password. Returns true once sync goes on.
Future<bool?> showSyncPasswordDialogIos(
  BuildContext context,
  SyncPasswordReason reason,
) => showCupertinoDialog<bool>(
  context: context,
  builder: (context) => SyncPasswordForm(
    reason: reason,
    builder: (context, form) => PasswordDialogIos(form: form),
  ),
);
