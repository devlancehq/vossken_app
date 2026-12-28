import 'dart:typed_data';

import 'package:vossken_keystore/vossken_keystore.dart';

import '../../../domain/errors.dart';
import '../../../utils/result.dart';
import 'secret_key_repository.dart';

class SecretKeyRepositoryLocal implements SecretKeyRepository {
  SecretKeyRepositoryLocal({required this._keystore});

  static const _account = 'vault';

  final VosskenKeystore _keystore;

  @override
  Future<Result<void>> save(Uint8List secretKey) =>
      _run(() => _keystore.save(_account, secretKey), _secretKeyError);

  @override
  Future<Result<Uint8List?>> read() =>
      _run(() => _keystore.read(_account), _secretKeyError);

  @override
  Future<Result<void>> delete() =>
      _run(() => _keystore.delete(_account), _secretKeyError);

  @override
  Future<Result<bool>> isInstallMarked() =>
      _run(_keystore.isInstallMarked, _leftoversError);

  @override
  Future<Result<void>> markInstall() =>
      _run(_keystore.markInstall, _leftoversError);

  @override
  Future<Result<void>> clearLeftovers() =>
      _run(_keystore.deleteAll, _leftoversError);

  static AppError _secretKeyError(KeystoreErrorCode code) => switch (code) {
    KeystoreErrorCode.keyUnusable ||
    KeystoreErrorCode.corrupted => AppError.secretKeyUnusable,
    KeystoreErrorCode.unavailable ||
    KeystoreErrorCode.accessDenied ||
    KeystoreErrorCode.unknown => AppError.secureStoreFailed,
  };

  static AppError _leftoversError(KeystoreErrorCode _) =>
      AppError.leftoverKeysNotCleared;

  static Future<Result<T>> _run<T>(
    Future<T> Function() call,
    AppError Function(KeystoreErrorCode) toError,
  ) async {
    try {
      return Result.ok(await call());
    } on KeystoreException catch (e) {
      return Result.error(AppException(toError(e.code)));
    }
  }
}
