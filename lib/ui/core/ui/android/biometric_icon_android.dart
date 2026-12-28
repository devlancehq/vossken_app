import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/biometric/biometric_support.dart';

IconData biometricIconAndroid(BiometricKind kind) =>
    kind == BiometricKind.face ? Icons.face : Icons.fingerprint;
