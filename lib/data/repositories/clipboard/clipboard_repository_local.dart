import 'package:flutter/services.dart';
import 'package:vossken_shield/vossken_shield.dart';

import '../../../domain/errors.dart';
import '../../../domain/models/settings/settings.dart';
import '../../../utils/result.dart';
import 'clipboard_repository.dart';

class ClipboardRepositoryLocal extends ClipboardRepository {
  ClipboardRepositoryLocal({
    required this._shield,
    this._now = DateTime.now,
  });

  final VosskenShield _shield;
  final DateTime Function() _now;
  DateTime? _lastCopy;
  Duration? _expiry = const Settings().clipboardExpiry.duration;

  @override
  DateTime? get lastCopy => _lastCopy;

  @override
  void setExpiry(Duration? expiry) => _expiry = expiry;

  @override
  Future<Result<void>> copySensitive(Uint8List value) => _run(() async {
    await _shield.copySensitive(value, expiry: _expiry);
    _lastCopy = _now();
    notifyListeners();
  });

  @override
  Future<Result<void>> copyPlain(String value) =>
      _run(() => Clipboard.setData(ClipboardData(text: value)));

  @override
  Future<Result<String?>> paste() => _run(
    () async => (await Clipboard.getData(Clipboard.kTextPlain))?.text,
  );

  @override
  Future<Result<void>> clear() => _run(() async {
    await _shield.clearClipboardIfOurs();
    if (_lastCopy == null) return;
    _lastCopy = null;
    notifyListeners();
  });

  static Future<Result<T>> _run<T>(Future<T> Function() call) async {
    try {
      return Result.ok(await call());
    } on Exception {
      return const Result.error(AppException(AppError.clipboardFailed));
    }
  }
}
