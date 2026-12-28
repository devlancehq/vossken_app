import '../../../data/repositories/secret_key/secret_key_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../utils/result.dart';

/// Deletes keys that an earlier install left in the secure store. On iOS and
/// macOS they outlive an uninstall. Nothing is deleted while there is a vault
/// file, or when that can't be checked.
class LeftoverKeysUseCase {
  const LeftoverKeysUseCase({
    required this._sessionRepository,
    required this._secretKeyRepository,
  });

  final SessionRepository _sessionRepository;
  final SecretKeyRepository _secretKeyRepository;

  /// Call before a new vault is made.
  Future<Result<void>> clear() async =>
      switch (await _sessionRepository.vaultExists()) {
        Ok(value: true) => const Result.ok(null),
        Ok() => await _secretKeyRepository.clearLeftovers(),
        Error(:final error) => Result.error(error),
      };

  /// Call at every start. Clears once per install.
  Future<Result<void>> clearOnFirstStart() async {
    switch (await _secretKeyRepository.isInstallMarked()) {
      case Error(:final error):
        return Result.error(error);
      case Ok(value: true):
        return const Result.ok(null);
      case Ok():
        final cleared = await clear();
        if (cleared is Error<void>) return cleared;
        return _secretKeyRepository.markInstall();
    }
  }
}
