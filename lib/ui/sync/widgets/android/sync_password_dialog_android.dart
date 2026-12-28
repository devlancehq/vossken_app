import 'package:material_ui/material_ui.dart';

import '../../../core/ui/android/password_dialog_android.dart';
import '../../view_models/sync_password_viewmodel.dart';
import '../sync_password_form.dart';

/// Asks for the master password. Returns true once sync goes on.
Future<bool?> showSyncPasswordDialogAndroid(
  BuildContext context,
  SyncPasswordReason reason,
) => showDialog<bool>(
  context: context,
  builder: (context) => SyncPasswordForm(
    reason: reason,
    builder: (context, form) => PasswordDialogAndroid(form: form),
  ),
);
