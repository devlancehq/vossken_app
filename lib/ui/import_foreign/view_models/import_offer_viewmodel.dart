import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/import_foreign/import_foreign_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/vault/vault_state.dart';
import '../../../utils/result.dart';

/// Follows the passwords that other apps offer. An offer waits until the vault
/// is unlocked.
class ImportOfferViewModel extends ChangeNotifier {
  ImportOfferViewModel({
    required this._importForeignRepository,
    required this._sessionRepository,
    required this._autoLockRepository,
  }) {
    _importForeignRepository.addListener(notifyListeners);
    _sessionRepository.addListener(notifyListeners);
  }

  final ImportForeignRepository _importForeignRepository;
  final SessionRepository _sessionRepository;
  final AutoLockRepository _autoLockRepository;

  /// Whether to open the import now. Null if there is nothing to do yet.
  Result<void>? check() {
    if (!_importForeignRepository.hasOffer) return null;
    // The time without use can have run out in the other app.
    _autoLockRepository.appShown();
    switch (_sessionRepository.state) {
      case VaultState.unknown || VaultState.locked:
        return null;
      case VaultState.none:
        _importForeignRepository.dropOffer();
        return const Result.error(
          AppException(AppError.transferWithoutVault),
        );
      case VaultState.unlocked:
        return const Result.ok(null);
    }
  }

  @override
  void dispose() {
    _importForeignRepository.removeListener(notifyListeners);
    _sessionRepository.removeListener(notifyListeners);
    super.dispose();
  }
}
