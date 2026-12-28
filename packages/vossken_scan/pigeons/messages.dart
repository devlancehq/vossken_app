// Regenerate with `dart run pigeon --input pigeons/messages.dart` from this
// package, then format lib/.
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'vossken_scan',
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut: 'android/src/main/kotlin/com/vossken/scan/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.vossken.scan'),
    swiftOut: 'darwin/vossken_scan/Sources/vossken_scan/Messages.g.swift',
  ),
)
class ScanTextsMessage {
  ScanTextsMessage({
    required this.title,
    required this.hint,
    required this.details,
    required this.close,
    required this.instead,
    required this.torch,
    required this.hidden,
  });

  final String title;
  final String hint;
  final String details;
  final String close;
  final String instead;
  final String torch;
  final String hidden;
}

/// Fails with the name of a `ScanErrorCode`, without details.
@HostApi()
abstract class ScanHostApi {
  /// Scans with the camera. Android and iOS only.
  @async
  String? scan(ScanTextsMessage texts);

  /// The QR codes in a window or on a screen the user picks. macOS only.
  @async
  List<String>? scanScreen();

  /// The QR codes in an image file the user picks. macOS only.
  @async
  List<String>? scanImage();

  void close();
}
