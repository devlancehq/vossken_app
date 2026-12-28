import 'dart:convert';
import 'dart:typed_data';

import '../../../data/repositories/secret_key/secret_key_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../utils/bytes.dart';
import '../../../utils/result.dart';
import '../../errors.dart';

/// Reads the stored Secret Key to show it, only while the vault is unlocked.
class SecretKeyReadUseCase {
  const SecretKeyReadUseCase({
    required this._sessionRepository,
    required this._secretKeyRepository,
  });

  final SessionRepository _sessionRepository;
  final SecretKeyRepository _secretKeyRepository;

  /// Slow. Checks the master password first. [password] is zeroed.
  Future<Result<String>> readWithPassword(Uint8List password) async =>
      switch (await _sessionRepository.verifyPassword(password)) {
        Ok() => await read(),
        Error(:final error) => Result.error(error),
      };

  /// Drop the result as soon as it is no longer shown.
  Future<Result<String>> read() async {
    if (!_sessionRepository.isUnlocked) return _locked;
    final Uint8List secretKey;
    switch (await _secretKeyRepository.read()) {
      case Error(:final error):
        return Result.error(error);
      case Ok(value: null):
        return const Result.error(AppException(AppError.secretKeyMissing));
      case Ok(:final value?):
        secretKey = value;
    }
    try {
      if (!_sessionRepository.isUnlocked) return _locked;
      return Result.ok(utf8.decode(secretKey));
    } on FormatException {
      return const Result.error(AppException(AppError.secretKeyUnusable));
    } finally {
      wipe(secretKey);
    }
  }

  static const _locked = Result<String>.error(
    VosskenException(VosskenError.locked, 'The vault is locked'),
  );
}
