// Regenerate with `dart run pigeon --input pigeons/messages.dart` from this
// package, then format lib/.
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'vossken_shield',
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut: 'android/src/main/kotlin/com/vossken/shield/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.vossken.shield'),
    swiftOut: 'darwin/vossken_shield/Sources/vossken_shield/Messages.g.swift',
  ),
)
/// Fails with the code `failed`, without details.
@HostApi()
abstract class ShieldHostApi {
  void copySensitive(Uint8List value, int? expirySeconds);

  void clearClipboardIfOurs();

  void setSecureScreen(bool enabled);

  bool isScreenCaptured();

  void setPrivacyCover(bool enabled);

  bool privacyCoverBlocksCapture();
}

@FlutterApi()
abstract class ShieldFlutterApi {
  void onScreenCaptureChanged(bool captured);

  void onSystemLocked();
}
