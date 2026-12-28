// Regenerate with `dart run pigeon --input pigeons/messages.dart` from this
// package, then format lib/.
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'vossken_keystore',
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut: 'android/src/main/kotlin/com/vossken/keystore/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.vossken.keystore'),
    swiftOut:
        'darwin/vossken_keystore/Sources/vossken_keystore/Messages.g.swift',
  ),
)
/// Fails with the name of a `KeystoreErrorCode`, without details.
@HostApi()
abstract class KeystoreHostApi {
  @async
  void save(String account, Uint8List secret);

  @async
  Uint8List? read(String account);

  @async
  void delete(String account);

  @async
  void deleteAll();

  bool isInstallMarked();

  void markInstall();
}
