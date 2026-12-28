import 'dart:async';

import '../../../utils/result.dart';
import 'auto_lock_repository.dart';

class AutoLockRepositoryLocal implements AutoLockRepository {
  AutoLockRepositoryLocal({
    required this._lock,
    required Stream<void> systemLocks,
    this._timeout = const Duration(minutes: 5),
    this._createTimer = Timer.new,
    this._now = DateTime.now,
  }) {
    _systemLocks = systemLocks.listen((_) {
      if (_isRunning) unawaited(_lockNow());
    });
  }

  final Future<Result<void>> Function() _lock;
  final Timer Function(Duration, void Function()) _createTimer;
  final DateTime Function() _now;
  late final StreamSubscription<void> _systemLocks;

  Duration? _timeout;
  Timer? _timer;
  DateTime? _lastUse;
  bool _isRunning = false;

  @override
  bool get isRunning => _isRunning;

  @override
  Duration? get timeout => _timeout;

  @override
  void setTimeout(Duration? timeout) {
    _timeout = timeout;
    activity();
  }

  @override
  void start() {
    _isRunning = true;
    activity();
  }

  @override
  void stop() {
    _isRunning = false;
    _timer?.cancel();
    _timer = null;
    _lastUse = null;
  }

  @override
  void activity() {
    if (!_isRunning) return;
    _lastUse = _now();
    _startTimer(_timeout);
  }

  @override
  void appShown() {
    final timeout = _timeout;
    final lastUse = _lastUse;
    if (!_isRunning || timeout == null || lastUse == null) return;
    final idle = _now().difference(lastUse);
    // Negative means the clock was set back, so the real time is unknown.
    if (idle.isNegative || idle >= timeout) {
      unawaited(_lockNow());
    } else {
      _startTimer(timeout - idle);
    }
  }

  @override
  Future<T> whileSystemSheet<T>(Future<T> Function() body) async {
    try {
      return await body();
    } finally {
      activity();
    }
  }

  @override
  void dispose() {
    stop();
    unawaited(_systemLocks.cancel());
  }

  void _startTimer(Duration? duration) {
    _timer?.cancel();
    _timer = duration == null
        ? null
        : _createTimer(duration, () => unawaited(_lockNow()));
  }

  Future<void> _lockNow() async {
    stop();
    // The vault may still be open after a failure, so keep trying.
    if (await _lock() is Error<void>) start();
  }
}
