import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/session/session_repository.dart';

/// Runs the auto-lock while the vault is unlocked.
class AutoLockViewModel extends ChangeNotifier {
  AutoLockViewModel({
    required this._sessionRepository,
    required this._autoLockRepository,
  }) {
    _sessionRepository.addListener(_onSessionChange);
    if (_sessionRepository.isUnlocked) _autoLockRepository.start();
  }

  final SessionRepository _sessionRepository;
  final AutoLockRepository _autoLockRepository;

  /// Call on every touch, key and scroll.
  void activity() => _autoLockRepository.activity();

  /// Call when the app is visible again.
  void appShown() => _autoLockRepository.appShown();

  void _onSessionChange() {
    _sessionRepository.isUnlocked
        ? _autoLockRepository.start()
        : _autoLockRepository.stop();
  }

  @override
  void dispose() {
    _sessionRepository.removeListener(_onSessionChange);
    super.dispose();
  }
}
