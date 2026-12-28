import 'package:flutter/foundation.dart';
import 'package:vossken_app/data/repositories/biometric/biometric_repository.dart';
import 'package:vossken_app/domain/models/biometric/biometric_gate.dart';
import 'package:vossken_app/domain/models/biometric/biometric_prompt.dart';
import 'package:vossken_app/domain/models/biometric/biometric_support.dart';
import 'package:vossken_app/utils/result.dart';

class BiometricRepositoryFake extends BiometricRepository {
  BiometricRepositoryFake({List<String>? log}) : log = log ?? [];

  final List<String> log;

  /// The next call with this name fails with the error, once.
  final failNext = <String, Exception>{};
  BiometricGate gateValue = const BiometricGate.ready();
  List<int>? stored = [5, 5];

  @override
  BiometricSupport support = const BiometricSupport(
    availability: BiometricAvailability.available,
    kind: BiometricKind.fingerprint,
  );

  @override
  bool get isEnabled => stored != null;

  /// What [load] finds from now on, for example after enrolling.
  BiometricSupport? nextSupport;

  Result<T> _end<T>(String name, T Function() body) {
    log.add(name);
    final error = failNext.remove(name);
    if (error != null) return Result.error(error);
    final result = Result.ok(body());
    notifyListeners();
    return result;
  }

  @override
  Future<void> load() async {
    log.add('loadBiometrics');
    if (nextSupport case final next?) {
      support = next;
      notifyListeners();
    }
  }

  @override
  Future<BiometricGate> gate() async => gateValue;

  @override
  Future<Result<void>> enable(
    Uint8List masterKey,
    String binding,
    BiometricPrompt prompt,
  ) async => _end('enableBiometrics', () => stored = [...masterKey]);

  @override
  Future<Result<Uint8List>> unlock(
    String binding,
    BiometricPrompt prompt,
  ) async => _end('biometricPrompt', () => Uint8List.fromList(stored!));

  @override
  Future<Result<void>> invalidate() async =>
      _end('invalidateBiometrics', () => stored = null);

  @override
  Future<Result<void>> recordPasswordUnlock() async =>
      _end('recordPasswordUnlock', () {});

  @override
  Future<Result<void>> disable() async =>
      _end('disableBiometrics', () => stored = null);
}
