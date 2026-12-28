// Regenerate with `dart run pigeon --input pigeons/messages.dart` from this
// package, then format lib/.
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'vossken_paths',
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut: 'android/src/main/kotlin/com/vossken/paths/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.vossken.paths'),
    swiftOut: 'darwin/vossken_paths/Sources/vossken_paths/Messages.g.swift',
  ),
)
/// Fails with the code `appGroupNotConfigured` or `failed`, without details.
@HostApi()
abstract class PathsHostApi {
  String vaultDirectory();

  String deviceModel();
}
