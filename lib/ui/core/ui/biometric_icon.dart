import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show LucideIcons;

import '../../../domain/models/biometric/biometric_support.dart';

/// The icon on iOS and desktop. Apple's own aren't in the icon font.
IconData biometricIcon(BiometricKind kind) => switch (kind) {
  BiometricKind.face || BiometricKind.faceId => LucideIcons.scanFace,
  _ => LucideIcons.fingerprint,
};
