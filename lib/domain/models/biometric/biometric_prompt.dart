import 'package:freezed_annotation/freezed_annotation.dart';

part 'biometric_prompt.freezed.dart';

/// The texts of the system prompt.
@freezed
abstract class BiometricPrompt with _$BiometricPrompt {
  const factory BiometricPrompt({
    /// Android only.
    required String title,

    /// Android only.
    required String subtitle,

    /// iOS and macOS only.
    required String reason,
    required String cancel,

    /// iOS and macOS: the button after a failed attempt. Empty for none.
    @Default('') String fallback,
  }) = _BiometricPrompt;
}
