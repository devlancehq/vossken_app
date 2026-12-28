import 'package:freezed_annotation/freezed_annotation.dart';

part 'biometric_gate.freezed.dart';

/// Whether biometrics can unlock the vault now.
@freezed
sealed class BiometricGate with _$BiometricGate {
  /// Turned off, or not usable on this device.
  const factory BiometricGate.off() = BiometricOff;

  const factory BiometricGate.ready() = BiometricReady;

  const factory BiometricGate.passwordRequired(BiometricReason reason) =
      BiometricPasswordRequired;
}

/// Why the master password is needed.
enum BiometricReason {
  /// The device restarted since the last password unlock.
  restart,

  /// The last password unlock is too long ago.
  passwordTooOld,

  /// Too many failed attempts.
  lockout,

  /// The enrolled biometrics or the master password changed. The key was
  /// deleted, so biometric unlock has to be turned on again.
  changed,

  /// The state can't be read.
  unknown,
}
