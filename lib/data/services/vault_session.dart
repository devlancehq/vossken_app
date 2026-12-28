import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:vossken_core/vossken_core.dart';

import '../../domain/models/vault/vault_state.dart';
import '../../utils/bytes.dart';
import '../../utils/result.dart';

/// The one open vault, shared by the repositories. It holds the only handle.
///
/// Listeners are told when [state] changes. A locked vault can keep its
/// handle, so calls that work on a locked vault still go through [run].
class VaultSession extends ChangeNotifier {
  VaultSession({required this._core});

  final VosskenCore _core;
  final _changes = StreamController<void>.broadcast();

  VaultHandle? _vault;
  VaultState _state = VaultState.unknown;

  /// Changes with every state change, so a call can tell whether the session
  /// it started in is still the current one.
  var _epoch = 0;
  var _runningLocks = 0;
  var _lockCount = 0;
  var _disposed = false;

  VosskenCore get core => _core;

  VaultState get state => _state;

  bool get isUnlocked => _state == VaultState.unlocked;

  /// Fires when records were written, so open lists reload.
  Stream<void> get changes => _changes.stream;

  void noVault() => _setState(VaultState.none);

  /// There is a vault, but it isn't unlocked.
  void markLocked() => _setState(VaultState.locked);

  /// Makes [vault] the open vault and closes any earlier one.
  Future<void> attach(VaultHandle vault, {required bool unlocked}) async {
    final earlier = _vault;
    if (_disposed) return _release(vault);
    _vault = vault;
    // A new vault is a new session, even when the state stays the same.
    _epoch++;
    _setState(unlocked ? VaultState.unlocked : VaultState.locked);
    if (earlier != null && earlier != vault) await _release(earlier);
  }

  /// How often a lock was asked for. Read it before an unlock starts and
  /// give it to [markUnlocked].
  int get lockCount => _lockCount;

  /// Does nothing if a lock is running or was asked for after [lockCount] was
  /// [since]: the lock wins, even if the core locked before it unlocked.
  void markUnlocked({required int since}) {
    if (_vault == null || _runningLocks > 0 || _lockCount != since) return;
    _setState(VaultState.unlocked);
  }

  /// Tells [changes] about a write that didn't go through [run].
  void notifyChanged() {
    if (!_disposed) _changes.add(null);
  }

  /// Locks the vault. The state is locked at once, whatever the core does.
  ///
  /// If the core can't lock, the vault is closed instead. If that fails too,
  /// the handle is kept so that another call can try again.
  Future<Result<void>> lock() async {
    _lockCount++;
    if (isUnlocked) _setState(VaultState.locked);
    final vault = _vault;
    if (vault == null) return const Result.ok(null);
    _runningLocks++;
    try {
      await _core.lock(vault);
      return const Result.ok(null);
    } on Exception {
      return await _close(vault);
    } finally {
      _runningLocks--;
    }
  }

  /// Locks and closes the vault. The state is none only if it was closed.
  Future<Result<void>> close() async {
    if (isUnlocked) _setState(VaultState.locked);
    final vault = _vault;
    if (vault != null) {
      final closed = await _close(vault);
      if (closed is Error<void>) return closed;
      if (_vault != null) return const Result.ok(null);
    }
    _setState(VaultState.none);
    return const Result.ok(null);
  }

  /// Runs [call] on the open vault, locked or not.
  ///
  /// With [writes], a successful call is announced on [changes]. If the core
  /// says that the vault is locked or gone, the state follows.
  Future<Result<T>> run<T>(
    Future<T> Function(VosskenCore core, VaultHandle vault) call, {
    bool writes = false,
  }) async {
    final vault = _vault;
    final epoch = _epoch;
    if (vault == null) {
      return const Result.error(
        VosskenException(VosskenError.invalidHandle, 'This vault is not open'),
      );
    }
    final result = await _guard(() => call(_core, vault));
    switch (result) {
      case Ok():
        if (writes) notifyChanged();
      case Error(error: VosskenException(error: VosskenError.invalidHandle)):
        if (vault == _vault) {
          _vault = null;
          if (isUnlocked) _setState(VaultState.locked);
        }
      case Error(error: VosskenException(error: VosskenError.locked)):
        // An earlier session's call must not lock the current one.
        if (epoch == _epoch && isUnlocked) _setState(VaultState.locked);
      case Error():
    }
    return result;
  }

  /// Runs a [call] that needs no vault.
  Future<Result<T>> runWithoutVault<T>(
    Future<T> Function(VosskenCore core) call,
  ) => _guard(() => call(_core));

  /// Like [run], but refused without asking the core unless the vault is
  /// unlocked. What a read returns after a lock is dropped.
  Future<Result<T>> runUnlocked<T>(
    Future<T> Function(VosskenCore core, VaultHandle vault) call, {
    bool writes = false,
  }) async {
    const locked = VosskenException(
      VosskenError.locked,
      'The vault is locked',
    );
    if (!isUnlocked) return const Result.error(locked);
    final epoch = _epoch;
    final result = await run(call, writes: writes);
    if (writes || epoch == _epoch || result is Error<T>) return result;
    if (result case Ok(value: final Uint8List bytes)) wipe(bytes);
    return const Result.error(locked);
  }

  @override
  void dispose() {
    _disposed = true;
    final vault = _vault;
    _vault = null;
    if (vault != null) unawaited(_release(vault));
    unawaited(_changes.close());
    super.dispose();
  }

  /// A handle the core no longer knows counts as closed.
  Future<Result<void>> _close(VaultHandle vault) async {
    final result = await _guard(() => _core.close(vault));
    if (result case Error(:final error)
        when error is! VosskenException ||
            error.error != VosskenError.invalidHandle) {
      return result;
    }
    if (_vault == vault) _vault = null;
    return const Result.ok(null);
  }

  static Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Result.ok(await call());
    } on FormatException {
      return const Result.error(
        VosskenException(VosskenError.internal, 'Internal error'),
      );
    } on Exception catch (e) {
      return Result.error(e);
    }
  }

  /// Closing also locks, so a failure leaves nothing to do here.
  Future<void> _release(VaultHandle vault) async => _close(vault);

  void _setState(VaultState state) {
    if (_disposed || state == _state) return;
    _state = state;
    _epoch++;
    notifyListeners();
  }
}
