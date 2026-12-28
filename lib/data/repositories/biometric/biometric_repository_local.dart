import 'dart:convert';
import 'dart:typed_data';

import 'package:vossken_biolock/vossken_biolock.dart' as biolock;

import '../../../domain/errors.dart';
import '../../../domain/models/biometric/biometric_gate.dart';
import '../../../domain/models/biometric/biometric_prompt.dart';
import '../../../domain/models/biometric/biometric_support.dart';
import '../../../utils/result.dart';
import '../../services/file_service.dart';
import '../../services/vault_path_service.dart';
import 'biometric_repository.dart';

typedef _State = ({
  int passwordUnlockMs,
  int bootMs,
  bool lockout,
  bool changed,
});

/// The state file holds only times and flags. The core reads and writes the
/// same file with the same rules, so change both together.
class BiometricRepositoryLocal extends BiometricRepository {
  BiometricRepositoryLocal({
    required this._biolock,
    required this._fileService,
    required this._vaultPathService,
    this._now = DateTime.now,
  });

  static const _account = 'vault';
  static const _format = 1;
  static const _maxBytes = 1024;
  static const _passwordInterval = Duration(days: 14);

  /// The boot time is derived from the clock, so it drifts a little.
  static const _tolerance = Duration(minutes: 1);

  final biolock.VosskenBiolock _biolock;
  final FileService _fileService;
  final VaultPathService _vaultPathService;
  final DateTime Function() _now;

  BiometricSupport _support = const BiometricSupport();
  bool _isEnabled = false;

  @override
  BiometricSupport get support => _support;

  @override
  bool get isEnabled => _isEnabled;

  @override
  Future<void> load() async {
    final support = await _biolock.support();
    final enabled = await _run(() => _biolock.isEnabled(_account));
    _set(
      support: BiometricSupport(
        availability: switch (support.availability) {
          biolock.BiometricAvailability.available =>
            BiometricAvailability.available,
          biolock.BiometricAvailability.notEnrolled =>
            BiometricAvailability.notEnrolled,
          biolock.BiometricAvailability.unavailable =>
            BiometricAvailability.unavailable,
        },
        kind: switch (support.kind) {
          biolock.BiometricKind.fingerprint => BiometricKind.fingerprint,
          biolock.BiometricKind.face => BiometricKind.face,
          biolock.BiometricKind.faceId => BiometricKind.faceId,
          biolock.BiometricKind.touchId => BiometricKind.touchId,
          biolock.BiometricKind.other => BiometricKind.other,
        },
      ),
      enabled: enabled is Ok<bool> && enabled.value,
    );
  }

  @override
  Future<BiometricGate> gate() async {
    await load();
    final state = await _read();
    if (state != null && state.changed) {
      return const BiometricGate.passwordRequired(BiometricReason.changed);
    }
    if (!_isEnabled ||
        _support.availability != BiometricAvailability.available) {
      return const BiometricGate.off();
    }
    if (state == null) {
      return const BiometricGate.passwordRequired(BiometricReason.unknown);
    }
    if (state.lockout) {
      return const BiometricGate.passwordRequired(BiometricReason.lockout);
    }
    final bootMs = await _bootMs();
    if (bootMs == null ||
        (bootMs - state.bootMs).abs() > _tolerance.inMilliseconds) {
      return const BiometricGate.passwordRequired(BiometricReason.restart);
    }
    final age = _now().millisecondsSinceEpoch - state.passwordUnlockMs;
    // A clock that went back can't tell how long it has been.
    if (age > _passwordInterval.inMilliseconds ||
        age < -_tolerance.inMilliseconds) {
      return const BiometricGate.passwordRequired(
        BiometricReason.passwordTooOld,
      );
    }
    return const BiometricGate.ready();
  }

  @override
  Future<Result<void>> enable(
    Uint8List masterKey,
    String binding,
    BiometricPrompt prompt,
  ) async {
    final stored = await _run(
      () => _biolock.enable(_account, masterKey, binding, _toPlugin(prompt)),
    );
    if (stored is Error<void>) return stored;
    final written = await _write(await _freshState());
    if (written is Error<void>) {
      await _run(() => _biolock.disable(_account));
      _set(enabled: false);
      return written;
    }
    _set(enabled: true);
    return const Result.ok(null);
  }

  @override
  Future<Result<Uint8List>> unlock(
    String binding,
    BiometricPrompt prompt,
  ) async {
    final result = await _run(
      () => _biolock.unlock(_account, binding, _toPlugin(prompt)),
    );
    if (result case Error(error: AppException(:final error))) {
      if (error == AppError.biometricLockout) {
        if (await _read() case final state?) {
          await _write((
            passwordUnlockMs: state.passwordUnlockMs,
            bootMs: state.bootMs,
            lockout: true,
            changed: state.changed,
          ));
        }
      } else if (error == AppError.biometricChanged) {
        await invalidate();
      }
    }
    return result;
  }

  @override
  Future<Result<void>> invalidate() async {
    final deleted = await _run(() => _biolock.disable(_account));
    _set(enabled: false);
    final state = await _read() ?? await _freshState();
    final written = await _write((
      passwordUnlockMs: state.passwordUnlockMs,
      bootMs: state.bootMs,
      lockout: state.lockout,
      changed: true,
    ));
    return deleted is Error<void> ? deleted : written;
  }

  @override
  Future<Result<void>> recordPasswordUnlock() async {
    if (!_isEnabled && await _read() == null) return const Result.ok(null);
    return _write(await _freshState());
  }

  @override
  Future<Result<void>> disable() async {
    final deleted = await _run(() => _biolock.disable(_account));
    if (deleted is Error<void>) return deleted;
    _set(enabled: false);
    return switch (await _vaultPathService.biometricStateFilePath()) {
      Ok(value: final path) => await _fileService.deleteFile(path),
      Error(:final error) => Result.error(error),
    };
  }

  void _set({BiometricSupport? support, required bool enabled}) {
    support ??= _support;
    if (support == _support && enabled == _isEnabled) return;
    _support = support;
    _isEnabled = enabled;
    notifyListeners();
  }

  Future<int?> _bootMs() async =>
      switch (await _run(_biolock.bootTimeMillis)) {
        Ok(:final value) => value,
        Error() => null,
      };

  Future<_State> _freshState() async => (
    passwordUnlockMs: _now().millisecondsSinceEpoch,
    // 0 never matches a boot time, so the next unlock needs the password.
    bootMs: await _bootMs() ?? 0,
    lockout: false,
    changed: false,
  );

  Future<_State?> _read() async {
    if (await _vaultPathService.biometricStateFilePath() case Ok(
      value: final path,
    )) {
      final text = await _fileService.readString(path, maxBytes: _maxBytes);
      if (text case Ok(:final value?)) return _parse(value);
    }
    return null;
  }

  Future<Result<void>> _write(_State state) async {
    final json = jsonEncode({
      'format': _format,
      'passwordUnlockMs': state.passwordUnlockMs,
      'bootMs': state.bootMs,
      'lockout': state.lockout,
      'changed': state.changed,
    });
    return switch (await _vaultPathService.biometricStateFilePath()) {
      Ok(value: final path) => await _fileService.writeStringAtomic(
        path,
        json,
      ),
      Error(:final error) => Result.error(error),
    };
  }

  /// Null unless the file is exactly what [_write] writes.
  static _State? _parse(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (json
        case {
          'format': _format,
          'passwordUnlockMs': final int passwordUnlockMs,
          'bootMs': final int bootMs,
          'lockout': final bool lockout,
          'changed': final bool changed,
        }
        when json.length == 5) {
      return (
        passwordUnlockMs: passwordUnlockMs,
        bootMs: bootMs,
        lockout: lockout,
        changed: changed,
      );
    }
    return null;
  }

  static biolock.BiolockPrompt _toPlugin(BiometricPrompt prompt) =>
      biolock.BiolockPrompt(
        title: prompt.title,
        subtitle: prompt.subtitle,
        reason: prompt.reason,
        cancel: prompt.cancel,
        fallback: prompt.fallback,
      );

  static Future<Result<T>> _run<T>(Future<T> Function() call) async {
    try {
      return Result.ok(await call());
    } on biolock.BiolockException catch (e) {
      return Result.error(
        AppException(switch (e.code) {
          biolock.BiolockErrorCode.cancelled => AppError.biometricCancelled,
          biolock.BiolockErrorCode.lockout => AppError.biometricLockout,
          biolock.BiolockErrorCode.invalidated ||
          biolock.BiolockErrorCode.tampered ||
          biolock.BiolockErrorCode.notEnabled => AppError.biometricChanged,
          biolock.BiolockErrorCode.unavailable ||
          biolock.BiolockErrorCode.notEnrolled =>
            AppError.biometricUnavailable,
          biolock.BiolockErrorCode.unknown => AppError.biometricFailed,
        }),
      );
    }
  }
}
