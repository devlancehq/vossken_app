import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/clipboard/clipboard_repository.dart';
import '../../../data/repositories/server_link/server_link_repository.dart';
import '../../../data/repositories/sync/sync_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/scan/scan_prompt.dart';
import '../../../domain/models/sync/server_link.dart';
import '../../../domain/models/sync/sync_server.dart';
import '../../../domain/use_cases/scan/scan_qr_use_case.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

enum SyncSetupStep {
  /// The address, the pin and the invite.
  server,
  checked,

  /// The master password, the device's name and what else is needed.
  confirm,
}

/// What the user can correct in a field.
enum SyncSetupProblem {
  invalidAddress,
  unreachable,
  unsupportedServer,
  serverFailed,
  tooManyAttempts,
  invalidPin,

  /// The server answers with another key.
  wrongPin,
  invalidInvite,

  /// The invite is wrong, used or expired.
  refusedInvite,

  /// The server doesn't have this vault yet.
  missingInvite,
  wrongPassword,

  /// Another vault with this ID is on the server.
  vaultTaken,
  invalidVaultId,

  /// The Secret Key has a typo.
  invalidSecretKey,

  /// The server doesn't say whether the vault ID, the password or the Secret
  /// Key is wrong.
  wrongKeys,
}

/// Connects this device with a server. The server is checked before anything
/// about the vault is asked. What happens then is up to [submit].
abstract class SyncSetupViewModel extends ChangeNotifier {
  SyncSetupViewModel({
    required this._syncRepository,
    required this._scanQrUseCase,
    required this._serverLinkRepository,
    required this._clipboardRepository,
  }) {
    scan = Command1(_scan);
    pasteLink = Command0(_pasteLink);
    check = Command0(_check);
    finish = Command0(_finish);
    _takeLink();
    _serverLinkRepository.addListener(_onLink);
    unawaited(_loadDeviceName());
  }

  final SyncRepository _syncRepository;
  final ScanQrUseCase _scanQrUseCase;
  final ServerLinkRepository _serverLinkRepository;
  final ClipboardRepository _clipboardRepository;

  /// Ends with [linkError] if the code can't be used.
  late final Command1<void, ScanPrompt> scan;
  late final Command0<void> pasteLink;

  /// Slow. Sends nothing about the vault.
  late final Command0<void> check;

  /// Slow. The value is false if the user has to correct something, see
  /// [problem].
  late final Command0<bool> finish;

  bool _disposed = false;
  SyncSetupStep _step = SyncSetupStep.server;
  String _address = '';
  String _pin = '';
  String _invite = '';
  String _password = '';
  String _deviceName = '';
  bool _isNameEdited = false;
  bool _obscurePassword = true;
  SyncServer? _server;
  SyncSetupProblem? _problem;
  AppError? _linkError;

  SyncSetupStep get step => _step;

  String get address => _address;

  String get pin => _pin;

  String get invite => _invite;

  @protected
  String get password => _password;

  String get deviceName => _deviceName;

  bool get obscurePassword => _obscurePassword;

  /// The server that was checked.
  SyncServer? get server => _server;

  SyncSetupProblem? get problem => _problem;

  /// Why a scanned or pasted link can't be used.
  AppError? get linkError => _linkError;

  bool get isBusy => check.running || finish.running;

  /// Whether the server may need an invite. Links lose theirs otherwise.
  bool get takesInvite;

  bool get canGoBack => _step != SyncSetupStep.server;

  bool get canCheck => _address.trim().isNotEmpty && _pin.trim().isNotEmpty;

  bool get canFinish => _password.isNotEmpty;

  /// Also takes a whole setup link.
  void setAddress(String value) => _edit(value, () => _address = value);

  /// See [setAddress].
  void setPin(String value) => _edit(value, () => _pin = value);

  /// See [setAddress].
  void setInvite(String value) => _edit(value, () => _invite = value);

  void setPassword(String value) {
    if (value == _password) return;
    _password = value;
    clearProblem();
  }

  void setDeviceName(String value) {
    _isNameEdited = true;
    _deviceName = value;
  }

  void toggleObscurePassword() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void showConfirm() {
    _step = SyncSetupStep.confirm;
    notifyListeners();
  }

  /// Goes to the server's details. They stay filled in.
  void back() {
    if (isBusy) return;
    _step = SyncSetupStep.server;
    _password = '';
    _problem = null;
    notifyListeners();
  }

  /// After the user changed a field.
  @protected
  void clearProblem() {
    _problem = null;
    notifyListeners();
  }

  /// Sends the vault's part to the checked server. Returns what the user has
  /// to correct, or null if it is done.
  @protected
  Future<Result<SyncSetupProblem?>> submit(SyncServer server);

  void _edit(String value, VoidCallback set) {
    set();
    _problem = null;
    _linkError = null;
    if (_parse(value) case final link?) _fill(link);
    notifyListeners();
  }

  ServerLink? _parse(String text) {
    final link = Uri.tryParse(text.trim());
    if (link == null || !link.isScheme('vossken')) return null;
    return switch (_serverLinkRepository.parse(link)) {
      Ok(:final value) => value,
      Error() => null,
    };
  }

  void _fill(ServerLink link) {
    _step = SyncSetupStep.server;
    _address = link.url;
    _pin = link.pin;
    _invite = takesInvite ? link.invite : '';
    _password = '';
    _problem = null;
    _linkError = null;
  }

  void _takeLink() {
    if (_serverLinkRepository.take() case final link?) _fill(link);
  }

  /// Another link was opened meanwhile. A running check goes on without it.
  void _onLink() {
    if (isBusy || _serverLinkRepository.pending == null) return;
    _takeLink();
    notifyListeners();
  }

  Future<void> _loadDeviceName() async {
    final result = await _syncRepository.defaultDeviceName();
    if (_disposed || _isNameEdited) return;
    if (result case Ok(:final value)) {
      _deviceName = value;
      notifyListeners();
    }
  }

  Future<Result<void>> _scan(ScanPrompt prompt) async {
    _linkError = null;
    switch (await _scanQrUseCase.scanServerLink(prompt)) {
      case Ok(value: final link?):
        _fill(link);
      case Ok():
        break;
      case Error(error: AppException(:final error)):
        _linkError = error;
      case Error(:final error):
        return Result.error(error);
    }
    if (!_disposed) notifyListeners();
    return const Result.ok(null);
  }

  Future<Result<void>> _pasteLink() async {
    _linkError = null;
    switch (await _clipboardRepository.paste()) {
      case Ok(:final value):
        final link = value == null ? null : _parse(value);
        if (link == null) {
          _linkError = AppError.invalidServerLink;
        } else {
          _fill(link);
        }
      case Error(:final error):
        return Result.error(error);
    }
    if (!_disposed) notifyListeners();
    return const Result.ok(null);
  }

  Future<Result<void>> _check() async {
    _problem = null;
    _linkError = null;
    final typed = _address.trim();
    final address = typed.contains('://') ? typed : 'https://$typed';
    final pin = _pin.trim();
    final invite = _invite.trim();
    if (!ServerLink.isAddress(address)) {
      _problem = SyncSetupProblem.invalidAddress;
    } else if (!ServerLink.isPin(pin)) {
      _problem = SyncSetupProblem.invalidPin;
    } else if (invite.isNotEmpty && !ServerLink.isInvite(invite)) {
      _problem = SyncSetupProblem.invalidInvite;
    } else {
      switch (await _syncRepository.checkServer(address, pin)) {
        case Ok(:final value):
          _address = address;
          _server = value;
          _step = SyncSetupStep.checked;
        case Error(:final error):
          _problem = _serverProblem(error);
          if (_problem == null) return Result.error(error);
      }
    }
    if (!_disposed) notifyListeners();
    return const Result.ok(null);
  }

  Future<Result<bool>> _finish() async {
    final server = _server;
    if (server == null || !canFinish) return const Result.ok(false);
    _problem = null;
    switch (await submit(server)) {
      case Ok(value: null):
        _password = _invite = '';
        return const Result.ok(true);
      case Ok(:final value?):
        _problem = value;
      case Error(:final error):
        _problem = _serverProblem(error);
        if (_problem == null) return Result.error(error);
    }
    if (_isAboutServer(_problem!)) {
      _step = SyncSetupStep.server;
      _password = '';
    }
    if (!_disposed) notifyListeners();
    return const Result.ok(false);
  }

  /// Whether it is corrected in the first step.
  static bool _isAboutServer(SyncSetupProblem problem) => switch (problem) {
    SyncSetupProblem.wrongPin ||
    SyncSetupProblem.refusedInvite ||
    SyncSetupProblem.missingInvite => true,
    _ => false,
  };

  /// Null if it has nothing to do with the server.
  static SyncSetupProblem? _serverProblem(Exception error) => switch (error) {
    VosskenException(error: VosskenError.network) =>
      SyncSetupProblem.unreachable,
    VosskenException(error: VosskenError.serverIdentityChanged) =>
      SyncSetupProblem.wrongPin,
    VosskenException(error: VosskenError.invalidArgument) =>
      SyncSetupProblem.invalidAddress,
    VosskenException(error: VosskenError.serverUnsupported) =>
      SyncSetupProblem.unsupportedServer,
    VosskenException(error: VosskenError.serverError) =>
      SyncSetupProblem.serverFailed,
    VosskenException(error: VosskenError.tooManyRequests) =>
      SyncSetupProblem.tooManyAttempts,
    _ => null,
  };

  @override
  void dispose() {
    _disposed = true;
    _password = _invite = '';
    _serverLinkRepository.removeListener(_onLink);
    scan.dispose();
    pasteLink.dispose();
    check.dispose();
    finish.dispose();
    super.dispose();
  }
}
