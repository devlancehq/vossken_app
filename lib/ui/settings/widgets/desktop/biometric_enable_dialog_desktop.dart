import 'package:flutter/widgets.dart';

import '../../../../domain/models/biometric/biometric_support.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';
import '../../../core/ui/desktop/password_dialog_desktop.dart';
import '../biometric_enable_form.dart';

/// Returns what went wrong, or null.
Future<Exception?> showBiometricEnableDialogDesktop(
  BuildContext context,
  BiometricKind kind,
) {
  return showDialogDesktop<Exception>(
    context: context,
    barrierLabel: context.l10n.cancelAction,
    builder: (context) => BiometricEnableForm(
      kind: kind,
      builder: (context, form) => PasswordDialogDesktop(form: form),
    ),
  );
}
