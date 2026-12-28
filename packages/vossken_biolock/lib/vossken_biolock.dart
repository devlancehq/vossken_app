/// A secret wrapped by a hardware key that needs strong biometrics.
library;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';

import 'src/messages.g.dart';

enum BiometricAvailability {
  available,

  /// The hardware is there, but nothing is enrolled.
  notEnrolled,

  /// No strong biometrics or no secure hardware.
  unavailable,
}

enum BiometricKind { fingerprint, face, faceId, touchId, other }

class BiometricSupport {
  const BiometricSupport(this.availability, this.kind);

  static const none = BiometricSupport(
    BiometricAvailability.unavailable,
    BiometricKind.other,
  );

  final BiometricAvailability availability;
  final BiometricKind kind;
}

/// The texts of the system prompt.
class BiolockPrompt {
  const BiolockPrompt({
    required this.title,
    required this.subtitle,
    required this.reason,
    required this.cancel,
    this.fallback = '',
  });

  /// Android only.
  final String title;

  /// Android only.
  final String subtitle;

  /// iOS and macOS only.
  final String reason;

  final String cancel;

  /// iOS and macOS: the button after a failed attempt. Empty for none.
  final String fallback;
}

enum BiolockErrorCode {
  unavailable,
  notEnrolled,

  /// The user or the system closed the prompt.
  cancelled,

  /// Too many attempts.
  lockout,

  /// The enrolled biometrics changed. The key and the secret were deleted.
  invalidated,

  /// The stored data didn't open. The key and the secret were deleted.
  tampered,

  /// Nothing is stored for this account.
  notEnabled,

  unknown,
}

class BiolockException implements Exception {
  const BiolockException(this.code);

  final BiolockErrorCode code;

  @override
  String toString() => 'BiolockException(${code.name})';
}

class VosskenBiolock {
  VosskenBiolock({@visibleForTesting BiolockHostApi? api})
    : _api = api ?? BiolockHostApi();

  final BiolockHostApi _api;

  /// What this device offers. Any failure counts as [BiometricSupport.none].
  Future<BiometricSupport> support() async {
    try {
      final support = await _api.support();
      return BiometricSupport(
        BiometricAvailability.values.byName(support.availability.name),
        BiometricKind.values.byName(support.kind.name),
      );
    } on Exception {
      return BiometricSupport.none;
    }
  }

  Future<bool> isEnabled(String account) =>
      _guard(() => _api.isEnabled(account));

  /// Prompts, then stores [secret] wrapped with a new hardware key. It only
  /// opens again with the same [binding]. [secret] is zeroed when the call
  /// ends.
  Future<void> enable(
    String account,
    Uint8List secret,
    String binding,
    BiolockPrompt prompt,
  ) async {
    try {
      await _guard(
        () => _api.enable(account, secret, binding, _message(prompt)),
      );
    } finally {
      secret.fillRange(0, secret.length, 0);
    }
  }

  /// Prompts, then returns the secret. The caller zeroes it.
  Future<Uint8List> unlock(
    String account,
    String binding,
    BiolockPrompt prompt,
  ) async {
    final secret = await _guard(
      () => _api.unlock(account, binding, _message(prompt)),
    );
    // The channel may hand over a read-only view, which can't be zeroed.
    return Uint8List.fromList(secret);
  }

  /// Deletes the key and the secret, without a prompt.
  Future<void> disable(String account) => _guard(() => _api.disable(account));

  /// When the device started, in milliseconds since the epoch.
  Future<int> bootTimeMillis() => _guard(_api.bootTimeMillis);

  static PromptMessage _message(BiolockPrompt prompt) => PromptMessage(
    title: prompt.title,
    subtitle: prompt.subtitle,
    reason: prompt.reason,
    cancel: prompt.cancel,
    fallback: prompt.fallback,
  );

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException catch (e) {
      throw BiolockException(
        BiolockErrorCode.values.asNameMap()[e.code] ??
            BiolockErrorCode.unknown,
      );
    }
  }
}
