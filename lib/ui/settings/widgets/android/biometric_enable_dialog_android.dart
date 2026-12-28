import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/biometric/biometric_support.dart';
import '../../../core/ui/android/password_dialog_android.dart';
import '../biometric_enable_form.dart';

/// Returns what went wrong, or null.
Future<Exception?> showBiometricEnableDialogAndroid(
  BuildContext context,
  BiometricKind kind,
) {
  return showDialog<Exception>(
    context: context,
    builder: (context) => BiometricEnableForm(
      kind: kind,
      builder: (context, form) => PasswordDialogAndroid(form: form),
    ),
  );
}
