import 'package:freezed_annotation/freezed_annotation.dart';

part 'biometric_support.freezed.dart';

enum BiometricAvailability {
  available,

  /// The hardware is there, but nothing is enrolled.
  notEnrolled,

  /// No strong biometrics or no secure hardware.
  unavailable,
}

enum BiometricKind { fingerprint, face, faceId, touchId, other }

@freezed
abstract class BiometricSupport with _$BiometricSupport {
  const factory BiometricSupport({
    @Default(BiometricAvailability.unavailable)
    BiometricAvailability availability,
    @Default(BiometricKind.other) BiometricKind kind,
  }) = _BiometricSupport;
}
