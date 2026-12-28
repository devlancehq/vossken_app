import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/session/session_repository.dart';
import 'package:vossken_app/domain/models/vault/unlock_result.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/utils/bytes.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_core/vossken_core.dart';

/// One vault in memory. Calls are written to [log].
class SessionRepositoryFake extends Fake
    with ChangeNotifier
    implements SessionRepository {
  SessionRepositoryFake({List<String>? log}) : log = log ?? [];

  static const secretKey = 'V1-TEST';

  final List<String> log;

  /// The next call with this name fails with the error, once.
  final failNext = <String, Exception>{};
  List<int> password = [1, 1];
  Uint8List? unlockedWith;

  /// What [load] finds while the state is unknown.
  VaultState onDisk = VaultState.none;

  VaultState _state = VaultState.none;

  @override
  VaultState get state => _state;

  set state(VaultState value) {
    _state = value;
    notifyListeners();
  }

  @override
  bool get isUnlocked => state == VaultState.unlocked;

  Result<T> _end<T>(
    String name,
    T Function() body, [
    List<Uint8List> secrets = const [],
  ]) {
    log.add(name);
    secrets.forEach(wipe);
    final error = failNext.remove(name);
    return error == null ? Result.ok(body()) : Result.error(error);
  }

  @override
  Future<Result<VaultState>> load() async => _end('load', () {
    if (state == VaultState.unknown) state = onDisk;
    return state;
  });

  @override
  Future<Result<bool>> vaultExists() async =>
      _end('vaultExists', () => state != VaultState.none);

  @override
  Future<Result<bool>> checkOutsideChanges() async =>
      _end('checkOutsideChanges', () => false);

  @override
  Future<Result<String>> create(Uint8List password) async {
    this.password = [...password];
    return _end('create', () {
      state = VaultState.unlocked;
      return secretKey;
    }, [password]);
  }

  @override
  Future<Result<UnlockResult>> unlock(
    Uint8List password,
    Uint8List secretKey,
  ) async {
    final isRight = '$password' == '${this.password}';
    unlockedWith = Uint8List.fromList(secretKey);
    return _unlock('unlock', isRight, [password, secretKey]);
  }

  @override
  Future<Result<UnlockResult>> unlockWithMasterKey(
    Uint8List masterKey,
    Uint8List secretKey,
  ) async => _unlock('unlockWithMasterKey', true, [masterKey, secretKey]);

  Result<UnlockResult> _unlock(
    String name,
    bool isRight,
    List<Uint8List> secrets,
  ) {
    if (!isRight) {
      failNext[name] = const VosskenException(
        VosskenError.wrongPassword,
        'Test',
      );
    }
    return _end(name, () {
      state = VaultState.unlocked;
      return const UnlockResult(damagedIds: []);
    }, secrets);
  }

  @override
  Future<Result<void>> lock() async {
    if (isUnlocked) state = VaultState.locked;
    return _end('lock', () {});
  }

  @override
  Future<Result<void>> verifyPassword(Uint8List password) async =>
      _end('verifyPassword', () {}, [password]);

  @override
  Future<Result<void>> changePassword(
    Uint8List current,
    Uint8List next,
  ) async => _end('changePassword', () {}, [current, next]);

  @override
  Future<Result<Uint8List>> biometricKey(Uint8List password) async =>
      _end('biometricKey', () => Uint8List.fromList([5, 5]), [password]);

  @override
  Future<Result<String>> biometricBinding() async =>
      _end('biometricBinding', () => 'binding');

  /// What [damagedIds] returns.
  List<String> damaged = const ['d1'];

  @override
  Future<Result<List<String>>> damagedIds() async =>
      _end('damagedIds', () => damaged);

  @override
  Future<Result<void>> deleteVault(
    Uint8List password, {
    Future<void> Function()? onVerified,
  }) async {
    final isRight = '$password' == '${this.password}';
    if (!isRight) {
      failNext['deleteVault'] = const VosskenException(
        VosskenError.wrongPassword,
        'Test',
      );
    } else {
      await onVerified?.call();
      // The vault is locked and closed before its file goes.
      state = VaultState.locked;
      await Future<void>.delayed(Duration.zero);
    }
    return _end('deleteVault', () => state = VaultState.none, [password]);
  }

  static const vaultIdValue = '0123456789abcdef';

  @override
  Future<Result<String>> vaultId() async => const Result.ok(vaultIdValue);
}
