import 'dart:typed_data';

import 'package:vossken_biolock/vossken_biolock.dart';

/// Like the real plugin it zeroes the secret it is given, and deletes a secret
/// that is opened with another binding.
class VosskenBiolockFake implements VosskenBiolock {
  final stored = <String, ({Uint8List secret, String binding})>{};
  final prompts = <BiolockPrompt>[];
  BiometricSupport supportValue = const BiometricSupport(
    BiometricAvailability.available,
    BiometricKind.fingerprint,
  );
  int bootMs = 1700000000000;

  /// The next call of a method fails with the code set for its name.
  final failNext = <String, BiolockErrorCode>{};

  @override
  Future<BiometricSupport> support() async => supportValue;

  @override
  Future<bool> isEnabled(String account) async {
    _check('isEnabled');
    return stored.containsKey(account);
  }

  @override
  Future<void> enable(
    String account,
    Uint8List secret,
    String binding,
    BiolockPrompt prompt,
  ) async {
    final copy = Uint8List.fromList(secret);
    secret.fillRange(0, secret.length, 0);
    prompts.add(prompt);
    _check('enable');
    stored[account] = (secret: copy, binding: binding);
  }

  @override
  Future<Uint8List> unlock(
    String account,
    String binding,
    BiolockPrompt prompt,
  ) async {
    prompts.add(prompt);
    _check('unlock');
    final entry = stored[account];
    if (entry == null) {
      throw const BiolockException(BiolockErrorCode.notEnabled);
    }
    if (entry.binding != binding) {
      stored.remove(account);
      throw const BiolockException(BiolockErrorCode.tampered);
    }
    return Uint8List.fromList(entry.secret);
  }

  @override
  Future<void> disable(String account) async {
    _check('disable');
    stored.remove(account);
  }

  @override
  Future<int> bootTimeMillis() async {
    _check('bootTimeMillis');
    return bootMs;
  }

  void _check(String method) {
    final code = failNext.remove(method);
    if (code != null) throw BiolockException(code);
  }
}
