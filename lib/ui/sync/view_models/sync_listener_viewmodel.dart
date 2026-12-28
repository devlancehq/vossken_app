import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/server_link/server_link_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../data/repositories/sync/sync_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/vault/vault_state.dart';
import '../../../utils/result.dart';

/// Where an opened setup link leads.
enum ServerLinkTarget {
  /// The link waits for the page that turns sync on.
  setUp,

  /// Sync is on already.
  sync,
}

/// Follows the app itself: whether it is in the foreground, and the setup
/// links that it is opened with. A link waits until the vault is unlocked.
class SyncListenerViewModel extends ChangeNotifier {
  SyncListenerViewModel({
    required this._syncRepository,
    required this._serverLinkRepository,
    required this._sessionRepository,
  }) {
    _serverLinkRepository.addListener(notifyListeners);
    _sessionRepository.addListener(notifyListeners);
  }

  final SyncRepository _syncRepository;
  final ServerLinkRepository _serverLinkRepository;
  final SessionRepository _sessionRepository;

  void setForeground(bool foreground) {
    _syncRepository.setForeground(foreground);
    // A website can have saved a passkey while the app was in the background.
    if (foreground) unawaited(_sessionRepository.checkOutsideChanges());
  }

  /// What to do now. Null if there is nothing.
  Future<Result<ServerLinkTarget>?> openLink() async {
    if (_serverLinkRepository.takeRejected()) {
      return const Result.error(AppException(AppError.invalidServerLink));
    }
    if (_serverLinkRepository.pending == null) return null;
    switch (_sessionRepository.state) {
      case VaultState.unknown || VaultState.locked:
        return null;
      case VaultState.none:
        // The open join page takes a link by itself.
        await Future<void>.value();
        if (_serverLinkRepository.take() == null) return null;
        return const Result.error(
          AppException(AppError.serverLinkWithoutVault),
        );
      case VaultState.unlocked:
        // Right after an unlock the status isn't known yet.
        final status = await _syncRepository.refreshStatus();
        // The open setup page takes a link by itself.
        if (_serverLinkRepository.pending == null) return null;
        if (status case Ok(:final value) when value.on) {
          _serverLinkRepository.take();
          return const Result.ok(ServerLinkTarget.sync);
        }
        return const Result.ok(ServerLinkTarget.setUp);
    }
  }

  @override
  void dispose() {
    _serverLinkRepository.removeListener(notifyListeners);
    _sessionRepository.removeListener(notifyListeners);
    super.dispose();
  }
}
