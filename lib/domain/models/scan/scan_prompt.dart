import 'package:freezed_annotation/freezed_annotation.dart';

part 'scan_prompt.freezed.dart';

/// The texts of the QR scanner.
@freezed
abstract class ScanPrompt with _$ScanPrompt {
  const factory ScanPrompt({
    required String title,

    /// Shown under the viewfinder.
    required String hint,

    /// Shown below [hint], smaller.
    required String details,
    required String close,

    /// A second button that closes the scanner, to type the code instead.
    required String instead,

    /// Names the button for the light.
    required String torch,

    /// iOS: shown instead of the camera while the screen is captured.
    required String hidden,
  }) = _ScanPrompt;
}
