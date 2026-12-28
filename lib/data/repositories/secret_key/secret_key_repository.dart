import 'dart:typed_data';

import '../../../utils/result.dart';

/// The Secret Key in the system's secure store, and what an earlier install
/// left there. There is no weaker fallback when the store fails.
abstract class SecretKeyRepository {
  /// [secretKey] is the UTF-8 display form. It is zeroed.
  Future<Result<void>> save(Uint8List secretKey);

  /// Null if none is stored. The caller zeroes it. Fails with
  /// `secretKeyUnusable` if the stored key can't be read any more, so it has
  /// to be entered again.
  Future<Result<Uint8List?>> read();

  Future<Result<void>> delete();

  /// Whether this install has run before. On iOS and macOS stored items
  /// outlive an uninstall, so an unmarked install can find old ones.
  Future<Result<bool>> isInstallMarked();

  Future<Result<void>> markInstall();

  /// Deletes everything the app keeps in the secure store. Only call this
  /// when there is no vault file.
  Future<Result<void>> clearLeftovers();
}
