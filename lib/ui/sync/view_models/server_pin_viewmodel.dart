import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/sync/sync_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/sync/server_link.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

enum ServerPinProblem {
  /// It isn't a whole pin.
  invalid,

  /// The server answers with another key.
  wrong,
  unreachable,
  unsupportedServer,
  serverFailed,
  tooManyAttempts,
}

/// Takes the new pin of a server that got a new key.
class ServerPinViewModel extends ChangeNotifier {
  ServerPinViewModel({
    required this._syncRepository,
    required this._autoLockRepository,
  }) {
    save = Command0(_save);
  }

  final SyncRepository _syncRepository;
  final AutoLockRepository _autoLockRepository;

  /// Asks the server first. The value is false if the user has to correct
  /// something, see [problem].
  late final Command0<bool> save;

  bool _disposed = false;
  String _pin = '';
  ServerPinProblem? _problem;

  /// The one that the server's key doesn't match any more.
  late final String currentPin = _syncRepository.status.pin;

  ServerPinProblem? get problem => _problem;

  bool get canSave => _pin.trim().isNotEmpty;

  void setPin(String value) {
    _autoLockRepository.activity();
    if (value == _pin) return;
    _pin = value;
    _problem = null;
    notifyListeners();
  }

  Future<Result<bool>> _save() async {
    final pin = _pin.trim();
    if (!ServerLink.isPin(pin)) return _fail(ServerPinProblem.invalid);
    switch (await _syncRepository.setPin(pin)) {
      case Ok():
        return const Result.ok(true);
      case Error(:final error):
        final problem = switch (error) {
          VosskenException(error: VosskenError.serverIdentityChanged) =>
            ServerPinProblem.wrong,
          VosskenException(error: VosskenError.invalidArgument) =>
            ServerPinProblem.invalid,
          VosskenException(error: VosskenError.network) =>
            ServerPinProblem.unreachable,
          VosskenException(error: VosskenError.serverUnsupported) =>
            ServerPinProblem.unsupportedServer,
          VosskenException(error: VosskenError.serverError) =>
            ServerPinProblem.serverFailed,
          VosskenException(error: VosskenError.tooManyRequests) =>
            ServerPinProblem.tooManyAttempts,
          _ => null,
        };
        return problem == null ? Result.error(error) : _fail(problem);
    }
  }

  Result<bool> _fail(ServerPinProblem problem) {
    _problem = problem;
    if (!_disposed) notifyListeners();
    return const Result.ok(false);
  }

  @override
  void dispose() {
    _disposed = true;
    save.dispose();
    super.dispose();
  }
}
