import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/clipboard/clipboard_repository.dart';
import '../../../data/repositories/conflict/conflict_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../data/repositories/sync/sync_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/sync/sync_phase.dart';
import '../../../domain/models/sync/sync_status.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// Shows how sync is doing and turns it off.
class SyncViewModel extends ChangeNotifier {
  SyncViewModel({
    required this._syncRepository,
    required this._sessionRepository,
    required this._clipboardRepository,
    required this._conflictRepository,
  }) {
    syncNow = Command0(_syncNow);
    copyVaultId = Command0(_copyVaultId);
    turnOff = Command1(_turnOff);
    _syncRepository.addListener(notifyListeners);
    _changes = _conflictRepository.changes.listen((_) => _countConflicts());
    unawaited(_load());
    unawaited(_countConflicts());
  }

  final SyncRepository _syncRepository;
  final SessionRepository _sessionRepository;
  final ClipboardRepository _clipboardRepository;
  final ConflictRepository _conflictRepository;
  late final StreamSubscription<void> _changes;

  /// A failure shows up in [phase] and [problem].
  late final Command0<void> syncNow;
  late final Command0<void> copyVaultId;

  /// Its argument is whether the copy on the server is deleted too.
  late final Command1<void, bool> turnOff;

  bool _disposed = false;
  String? _vaultId;
  bool _copied = false;
  int _conflictCount = 0;

  SyncPhase get phase => _syncRepository.phase;

  SyncStatus get status => _syncRepository.status;

  bool get isOn => status.on;

  /// When a run last succeeded since the app started.
  DateTime? get lastSyncedAt => _syncRepository.lastSyncedAt;

  /// Why the last run failed, if [phase] doesn't say it.
  Exception? get problem => _syncRepository.problem;

  /// Whether the server hid changes or sent old ones in the last run.
  bool get hasServerMisbehaved =>
      _syncRepository.lastResult?.serverMisbehaved ?? false;

  /// Null until it is read.
  String? get vaultId => _vaultId;

  /// Whether the vault ID was copied.
  bool get copied => _copied;

  /// How many devices joined since the user last looked.
  int get newDevices => status.newDevices;

  /// Items of which the user has to choose a version.
  int get conflictCount => _conflictCount;

  /// Whether the server can be asked for the devices.
  bool get canSeeDevices =>
      phase == SyncPhase.idle || phase == SyncPhase.syncing;

  bool get canSync =>
      (phase == SyncPhase.idle || phase == SyncPhase.stopped) &&
      !turnOff.running;

  Future<void> _load() async {
    final result = await _sessionRepository.vaultId();
    if (_disposed) return;
    if (result case Ok(:final value)) {
      _vaultId = value;
      notifyListeners();
    }
  }

  Future<void> _countConflicts() async {
    final result = await _conflictRepository.list();
    if (_disposed) return;
    if (result case Ok(:final value) when value.length != _conflictCount) {
      _conflictCount = value.length;
      notifyListeners();
    }
  }

  Future<Result<void>> _syncNow() async {
    await _syncRepository.syncNow();
    return const Result.ok(null);
  }

  Future<Result<void>> _copyVaultId() async {
    final vaultId = _vaultId;
    if (vaultId == null) return const Result.ok(null);
    final result = await _clipboardRepository.copyPlain(vaultId);
    if (result is Ok<void> && !_disposed) {
      _copied = true;
      notifyListeners();
    }
    return result;
  }

  Future<Result<void>> _turnOff(bool deleteFromServer) async {
    final result = await _syncRepository.disable(
      deleteFromServer: deleteFromServer,
    );
    return switch (result) {
      Error(error: VosskenException(error: VosskenError.network))
          when deleteFromServer =>
        const Result.error(AppException(AppError.syncCopyNotDeleted)),
      _ => result,
    };
  }

  @override
  void dispose() {
    _disposed = true;
    _syncRepository.removeListener(notifyListeners);
    unawaited(_changes.cancel());
    syncNow.dispose();
    copyVaultId.dispose();
    turnOff.dispose();
    super.dispose();
  }
}
