import 'dart:convert';

import 'package:vossken_credentials/vossken_credentials.dart';

import '../../../domain/errors.dart';
import '../../../domain/models/credentials/provider_status.dart';
import '../../../utils/result.dart';
import '../../services/file_service.dart';
import '../../services/vault_path_service.dart';
import 'credentials_repository.dart';

class CredentialsRepositoryLocal extends CredentialsRepository {
  CredentialsRepositoryLocal({
    required this._credentials,
    required this._fileService,
    required this._vaultPathService,
  });

  /// What the core library accepts for the file.
  static const _maxUsedBytes = 1024 * 1024;

  final VosskenCredentials _credentials;
  final FileService _fileService;
  final VaultPathService _vaultPathService;
  ProviderStatus _status = const ProviderStatus();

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
    if (status == _status) return;
    _status = status;
    notifyListeners();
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
}
