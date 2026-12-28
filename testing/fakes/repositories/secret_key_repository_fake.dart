import 'dart:async';
import 'dart:typed_data';

import 'package:vossken_app/data/repositories/secret_key/secret_key_repository.dart';
import 'package:vossken_app/utils/bytes.dart';
import 'package:vossken_app/utils/result.dart';

class SecretKeyRepositoryFake implements SecretKeyRepository {
  SecretKeyRepositoryFake({List<String>? log}) : log = log ?? [];

  final List<String> log;

  /// The next call with this name fails with the error, once.
  final failNext = <String, Exception>{};
  List<int>? stored;

  /// Holds saves back until it completes.
  Completer<void>? saveGate;
  bool isMarked = false;

  /// The last secret given out by [read].
  Uint8List? lastRead;

  Result<T> _end<T>(String name, T Function() body) {
    log.add(name);
    final error = failNext.remove(name);
    return error == null ? Result.ok(body()) : Result.error(error);
  }

  @override
  Future<Result<void>> save(Uint8List secretKey) async {
    final copy = [...secretKey];
    wipe(secretKey);
    await saveGate?.future;
    return _end('saveSecretKey', () => stored = copy);
  }

  @override
  Future<Result<Uint8List?>> read() async => _end('readSecretKey', () {
    final secretKey = stored;
    return lastRead = secretKey == null ? null : Uint8List.fromList(secretKey);
  });

  @override
  Future<Result<void>> delete() async =>
      _end('deleteSecretKey', () => stored = null);

  @override
  Future<Result<bool>> isInstallMarked() async =>
      _end('isInstallMarked', () => isMarked);

  @override
  Future<Result<void>> markInstall() async =>
      _end('markInstall', () => isMarked = true);

  @override
  Future<Result<void>> clearLeftovers() async =>
      _end('clearLeftovers', () => stored = null);
}
