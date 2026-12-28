import 'dart:async';

import 'package:vossken_shield/vossken_shield.dart';

import '../../../domain/errors.dart';
import '../../../utils/result.dart';
import 'screen_protection_repository.dart';

class ScreenProtectionRepositoryLocal extends ScreenProtectionRepository {
  ScreenProtectionRepositoryLocal({required this._shield});

  final VosskenShield _shield;
  StreamSubscription<bool>? _captures;
  Future<void> _lastChange = Future.value();
  bool _isDisposed = false;

  bool _isCaptured = false;
  bool _isAppWide = false;
  bool _isAppWideFixed = false;
  int _holders = 0;

  @override
  bool get isCaptured => _isCaptured;

  @override
  bool get isProtecting => _holders > 0;

  @override
  bool get isAppWide => _isAppWide;

  @override
  bool get isAppWideFixed => _isAppWideFixed;

  @override
  Future<Result<void>> start() async {
    // A change that arrives while the first read runs is newer than its answer.
    var changed = false;
    _captures ??= _shield.screenCaptureChanges.listen((captured) {
      changed = true;
      _setCaptured(captured);
    });
    final captured = await _run(_shield.isScreenCaptured);
    if (!changed) _setCaptured(captured is! Ok<bool> || captured.value);
    final fixed = await _run(_shield.privacyCoverBlocksCapture);
    _isAppWideFixed = fixed is Ok<bool> && fixed.value;
    _notify();
    return _run(() => _shield.setPrivacyCover(enabled: true));
  }

  @override
  Future<Result<void>> protect() => _enqueue(() async {
    if (_holders == 0 && !_isAppWide) {
      final secured = await _setSecure(true);
      if (secured is Error<void>) return secured;
    }
    _holders++;
    _notify();
    return const Result.ok(null);
  });

  @override
  Future<Result<void>> release() => _enqueue(() async {
    if (_holders == 0) return const Result.ok(null);
    _holders--;
    _notify();
    if (_holders > 0 || _isAppWide) return const Result.ok(null);
    return _setSecure(false);
  });

  @override
  Future<Result<void>> setAppWide({required bool enabled}) =>
      _enqueue(() async {
        if (enabled == _isAppWide) return const Result.ok(null);
        if (_holders == 0) {
          final secured = await _setSecure(enabled);
          if (secured is Error<void>) return secured;
        }
        _isAppWide = enabled;
        _notify();
        return const Result.ok(null);
      });

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(_captures?.cancel());
    super.dispose();
  }

  void _setCaptured(bool captured) {
    if (captured == _isCaptured) return;
    _isCaptured = captured;
    _notify();
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  /// Runs changes one after another, so a slow system call can't leave a
  /// secret unprotected. They never run inside the caller, which may be a
  /// widget's dispose.
  Future<Result<void>> _enqueue(Future<Result<void>> Function() change) {
    final result = _lastChange.then((_) => change());
    _lastChange = result;
    return result;
  }

  Future<Result<void>> _setSecure(bool enabled) =>
      _run(() => _shield.setSecureScreen(enabled: enabled));

  static Future<Result<T>> _run<T>(Future<T> Function() call) async {
    try {
      return Result.ok(await call());
    } on ShieldException {
      return const Result.error(AppException(AppError.screenProtectionFailed));
    }
  }
}
