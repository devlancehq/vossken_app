import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/biometric/biometric_support.dart';
import '../../../core/ui/ios/password_dialog_ios.dart';
import '../biometric_enable_form.dart';

/// Returns what went wrong, or null.
Future<Exception?> showBiometricEnableDialogIos(
  BuildContext context,
  BiometricKind kind,
) {
  return showCupertinoDialog<Exception>(
    context: context,
    builder: (context) => BiometricEnableForm(
      kind: kind,
      builder: (context, form) => PasswordDialogIos(form: form),
    ),
  );
}
