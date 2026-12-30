import 'dart:async';
import 'dart:convert';

import 'package:vossken_credentials/vossken_credentials.dart';

import '../../../domain/errors.dart';
import '../../../domain/models/credentials/provider_status.dart';
import '../../../utils/result.dart';
import '../../services/file_service.dart';
import '../../services/vault_path_service.dart';
import '../../services/vault_session.dart';
import 'credentials_repository.dart';

class CredentialsRepositoryLocal extends CredentialsRepository {
  CredentialsRepositoryLocal({
    required this._session,
    required this._credentials,
    required this._fileService,
    required this._vaultPathService,
  }) {
    _session.addListener(_updateAccounts);
    _changes = _session.changes.listen((_) => _updateAccounts());
  }

  /// What the core library accepts for the file.
  static const _maxUsedBytes = 1024 * 1024;

  final VaultSession _session;
  final VosskenCredentials _credentials;
  final FileService _fileService;
  final VaultPathService _vaultPathService;
  late final StreamSubscription<void> _changes;
  ProviderStatus _status = const ProviderStatus();

  bool _suggestAccounts = false;

  /// The system's list isn't what it should be.
  bool _isListOutdated = false;
  Future<Result<void>>? _waitingShare;
  Future<void> _lastListChange = Future.value();

  @override
  ProviderStatus get status => _status;

  @override
  Future<void> refresh() async {
    final current = await _credentials.status();
    final status = ProviderStatus(
      supported: current.supported,
      passwordsEnabled: current.passwordsEnabled,
      passkeysEnabled: current.passkeysEnabled,
      passkeysSupported: current.passkeysSupported,
      outdatedSystem: current.outdatedSystem,
    );
    final wasOn = _status.passkeysEnabled;
    if (status != _status) {
      _status = status;
      notifyListeners();
    }
    // Before that the system didn't take a list.
    if (status.passkeysEnabled && (!wasOn || _isListOutdated)) {
      unawaited(_suggestAccounts ? _shareAccounts() : _forgetAccounts());
    }
  }

  @override
  Future<Result<void>> setSuggestAccounts({required bool enabled}) async {
    final before = _suggestAccounts;
    _suggestAccounts = enabled;
    final result = await (enabled ? _shareAccounts() : _forgetAccounts());
    if (result is Error<void>) _suggestAccounts = before;
    return result;
  }

  void _updateAccounts() {
    if (_suggestAccounts && _session.isUnlocked) unawaited(_shareAccounts());
  }

  /// Changes made while one waits for its turn need no share of their own.
  Future<Result<void>> _shareAccounts() =>
      _waitingShare ??= _changeList(() async {
        _waitingShare = null;
        // The list from before stays while the vault is locked.
        if (!_suggestAccounts || !_session.isUnlocked) {
          return const Result.ok(null);
        }
        final accounts = await _session.runUnlocked(
          (core, vault) => core.credIdentities(vault),
        );
        switch (accounts) {
          case Ok(:final value):
            await _credentials.shareAccounts(utf8.encode(jsonEncode(value)));
            return const Result.ok(null);
          case Error(:final error):
            return Result.error(error);
        }
      }, AppError.suggestionsNotTurnedOn);

  Future<Result<void>> _forgetAccounts() {
    // A share asked for from now on has to come after this.
    _waitingShare = null;
    return _changeList(() async {
      await _credentials.forgetAccounts();
      return const Result.ok(null);
    }, AppError.suggestionsNotTurnedOff);
  }

  /// Runs [change] after the ones before it, so the newest one wins.
  Future<Result<void>> _changeList(
    Future<Result<void>> Function() change,
    AppError failure,
  ) {
    final result = _lastListChange.then((_) async {
      Result<void> result;
      try {
        result = await change();
      } on CredentialsException {
        result = Result.error(AppException(failure));
      }
      _isListOutdated = result is Error<void>;
      return result;
    });
    _lastListChange = result;
    return result;
  }

  @override
  Future<Result<void>> openSystemSettings() async {
    try {
      return Result.ok(await _credentials.openSystemSettings());
    } on CredentialsException {
      return const Result.error(
        AppException(AppError.systemSettingsUnavailable),
      );
    }
  }

  @override
  Future<Result<DateTime?>> passkeyLastUsed(
    String itemId,
    String fieldId,
  ) async {
    final String path;
    switch (await _vaultPathService.passkeysUsedFilePath()) {
      case Ok(:final value):
        path = value;
      case Error(:final error):
        return Result.error(error);
    }
    switch (await _fileService.readString(path, maxBytes: _maxUsedBytes)) {
      case Ok(:final value):
        return Result.ok(_lastUsed(value, '$itemId/$fieldId'));
      case Error(:final error):
        return Result.error(error);
    }
  }

  /// Null as well if the file is damaged. The core library replaces it then.
  static DateTime? _lastUsed(String? text, String key) {
    if (text == null) return null;
    try {
      if (jsonDecode(text) case {
        'format': 1,
        'passkeys': final Map<String, Object?> passkeys,
      }) {
        if (passkeys[key] case final int time) {
          return DateTime.fromMillisecondsSinceEpoch(time, isUtc: true);
        }
      }
    } on FormatException {
      // As if there was no file.
    } on ArgumentError {
      // A time out of range.
    }
    return null;
  }

  @override
  Future<Result<void>> forget() async {
    var result = const Result<void>.ok(null);
    if (_suggestAccounts) result = await setSuggestAccounts(enabled: false);
    for (final path in [
      await _vaultPathService.passkeysUsedFilePath(),
      await _vaultPathService.assetLinksCacheFilePath(),
      await _vaultPathService.savedAppLinksFilePath(),
    ]) {
      final deleted = switch (path) {
        Ok(:final value) => await _fileService.deleteFile(value),
        Error(:final error) => Result<void>.error(error),
      };
      if (deleted is Error<void>) result = deleted;
    }
    return result;
  }

  @override
  void dispose() {
    _session.removeListener(_updateAccounts);
    unawaited(_changes.cancel());
    super.dispose();
  }
}
