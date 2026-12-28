import 'package:flutter/foundation.dart';

import '../../../domain/models/biometric/biometric_gate.dart';
import '../../../domain/models/biometric/biometric_prompt.dart';
import '../../../domain/models/biometric/biometric_support.dart';
import '../../../utils/result.dart';

/// Biometric unlock on this device. The master password is still needed after
/// a restart, after a lockout and once every 14 days.
abstract class BiometricRepository extends ChangeNotifier {
  /// Known after [load].
  BiometricSupport get support;

  /// Known after [load].
  bool get isEnabled;

  /// Reads [support] and [isEnabled]. Any failure counts as off.
  Future<void> load();

  /// What the unlock screen can offer now. A state that can't be read needs
  /// the master password.
  Future<BiometricGate> gate();

  /// Shows the system prompt and stores [masterKey], which is zeroed.
  /// [binding] names the vault and device it belongs to. Only call this right
  /// after the master password was checked.
  Future<Result<void>> enable(
    Uint8List masterKey,
    String binding,
    BiometricPrompt prompt,
  );

  /// Shows the system prompt and returns the master key. The caller zeroes
  /// it. Check [gate] first.
  Future<Result<Uint8List>> unlock(String binding, BiometricPrompt prompt);

  /// Deletes a key that the vault no longer accepts.
  Future<Result<void>> invalidate();

  /// Call after every unlock with the master password.
  Future<Result<void>> recordPasswordUnlock();

  /// Deletes the stored key. Shows no prompt.
  Future<Result<void>> disable();
}
