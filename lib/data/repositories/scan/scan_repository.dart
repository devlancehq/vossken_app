import '../../../domain/models/scan/scan_prompt.dart';
import '../../../utils/result.dart';

/// The QR scanner. It closes when the vault locks.
abstract class ScanRepository {
  /// Whether [scan] works on this platform.
  bool get isSupported;

  /// Scans with the camera. The scanned text, or null if the scanner was closed or is already open.
  Future<Result<String?>> scan(ScanPrompt prompt);

  /// The texts of the QR codes in a window or on a screen the user picks. Null
  /// if they picked none.
  Future<Result<List<String>?>> scanScreen();

  /// The texts of the QR codes in an image file the user picks. Null if they
  /// picked none.
  Future<Result<List<String>?>> scanImage();

  Future<Result<void>> close();

  void dispose();
}
