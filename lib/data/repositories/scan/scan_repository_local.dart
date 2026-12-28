import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:vossken_scan/vossken_scan.dart';

import '../../../domain/errors.dart';
import '../../../domain/models/scan/scan_prompt.dart';
import '../../../utils/result.dart';
import 'scan_repository.dart';

class ScanRepositoryLocal implements ScanRepository {
  /// [_vaultState] notifies when the result of [_isUnlocked] may have changed.
  ScanRepositoryLocal({
    required this._scanner,
    required this._vaultState,
    required this._isUnlocked,
  }) : _wasUnlocked = _isUnlocked() {
    _vaultState.addListener(_onVaultChanged);
  }

  final VosskenScan _scanner;
  final Listenable _vaultState;
  final bool Function() _isUnlocked;
  bool _wasUnlocked;
  bool _isOpen = false;

  @override
  bool get isSupported => _scanner.isSupported;

  @override
  Future<Result<String?>> scan(ScanPrompt prompt) => _run(
    () => _scanner.scan(
      ScanTexts(
        title: prompt.title,
        hint: prompt.hint,
        details: prompt.details,
        close: prompt.close,
        instead: prompt.instead,
        torch: prompt.torch,
        hidden: prompt.hidden,
      ),
    ),
  );

  @override
  Future<Result<List<String>?>> scanScreen() => _run(_scanner.scanScreen);

  @override
  Future<Result<List<String>?>> scanImage() => _run(_scanner.scanImage);

  Future<Result<T?>> _run<T>(Future<T?> Function() scan) async {
    if (_isOpen) return const Result.ok(null);
    _isOpen = true;
    try {
      return Result.ok(await scan());
    } on ScanException catch (e) {
      return switch (e.code) {
        ScanErrorCode.busy => const Result.ok(null),
        ScanErrorCode.denied => _error(AppError.scanCameraDenied),
        ScanErrorCode.unavailable => _error(AppError.scanUnavailable),
        ScanErrorCode.screenUnavailable => _error(
          AppError.scanScreenUnavailable,
        ),
        ScanErrorCode.tooLarge => _error(AppError.scanTooLarge),
        ScanErrorCode.failed => _error(AppError.scanFailed),
      };
    } finally {
      _isOpen = false;
    }
  }

  @override
  Future<Result<void>> close() async {
    try {
      return Result.ok(await _scanner.close());
    } on ScanException {
      return _error(AppError.scanFailed);
    }
  }

  @override
  void dispose() => _vaultState.removeListener(_onVaultChanged);

  void _onVaultChanged() {
    final isUnlocked = _isUnlocked();
    if (_wasUnlocked && !isUnlocked && _isOpen) unawaited(close());
    _wasUnlocked = isUnlocked;
  }

  static Result<T> _error<T>(AppError error) =>
      Result.error(AppException(error));
}
