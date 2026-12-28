import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/backup/backup_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/backup/backup_info.dart';
import '../../../domain/models/backup/import_result.dart';
import '../../../domain/models/backup/picked_backup.dart';
import '../../../domain/use_cases/vault/vault_setup_use_case.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

enum RestoreProblem {
  /// Not a backup, or one from a newer version.
  unusableFile,
  damagedFile,

  /// There is no telling whether the password or the Secret Key is wrong.
  wrongKeys,

  /// The Secret Key has a typo.
  invalidSecretKey,
}

/// Makes a backup file the vault of a device without one.
class RestoreVaultViewModel extends ChangeNotifier {
  RestoreVaultViewModel({
    required this._backupRepository,
    required this._vaultSetupUseCase,
    required this._autoLockRepository,
  }) {
    pick = Command0(_pick);
    restore = Command0(_restore);
  }

  final BackupRepository _backupRepository;
  final VaultSetupUseCase _vaultSetupUseCase;
  final AutoLockRepository _autoLockRepository;

  /// Runs until the system's file picker is closed.
  late final Command0<void> pick;

  /// Leaves the vault unlocked. Slow. The value is null if the user has to
  /// correct something, see [problem].
  late final Command0<ImportResult?> restore;

  bool _disposed = false;
  PickedBackup? _file;
  BackupInfo? _info;
  String _password = '';
  String _secretKey = '';
  bool _obscurePassword = true;
  RestoreProblem? _problem;

  /// Null until a usable backup is picked.
  BackupInfo? get info => _info;

  /// The name of the picked file, without its ending.
  String get fileName {
    final name = _file?.name ?? '';
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }

  bool get obscurePassword => _obscurePassword;

  RestoreProblem? get problem => _problem;

  bool get canRestore =>
      _info != null && _password.isNotEmpty && _secretKey.isNotEmpty;

  void setPassword(String value) {
    if (value == _password) return;
    _password = value;
    _problem = null;
    notifyListeners();
  }

  void setSecretKey(String value) {
    final trimmed = value.trim();
    if (trimmed == _secretKey) return;
    _secretKey = trimmed;
    _problem = null;
    notifyListeners();
  }

  void toggleObscurePassword() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  Future<Result<void>> _pick() async {
    switch (await _autoLockRepository.whileSystemSheet(
      _backupRepository.pick,
    )) {
      case Ok(value: final file?):
        final info = await _backupRepository.info(file.path);
        if (_disposed) {
          await _backupRepository.discardPicked();
          return const Result.ok(null);
        }
        _forgetFile();
        switch (info) {
          case Ok(:final value):
            _file = file;
            _info = value;
            notifyListeners();
          case Error(
            error: VosskenException(
              error: VosskenError.invalidArgument || VosskenError.tampered,
            ),
          ):
            _problem = RestoreProblem.unusableFile;
          case Error(:final error):
            return Result.error(error);
        }
      case Ok():
        break;
      case Error(error: AppException(error: AppError.fileTooLarge))
          when _info == null:
        // No backup is that large.
        _problem = RestoreProblem.unusableFile;
      case Error(:final error):
        return Result.error(error);
    }
    return const Result.ok(null);
  }

  Future<Result<ImportResult?>> _restore() async {
    final file = _file;
    if (file == null || !canRestore) return const Result.ok(null);
    _problem = null;
    final result = await _vaultSetupUseCase.restore(
      file.path,
      utf8.encode(_password),
      utf8.encode(_secretKey),
    );
    switch (result) {
      case Ok(:final value):
        _forgetFile();
        return Result.ok(value);
      case Error(error: VosskenException(error: VosskenError.wrongPassword)):
        _problem = RestoreProblem.wrongKeys;
      case Error(error: VosskenException(error: VosskenError.invalidArgument)):
        // The file was checked when it was picked.
        _problem = RestoreProblem.invalidSecretKey;
      case Error(error: VosskenException(error: VosskenError.tampered)):
        _forgetFile();
        _problem = RestoreProblem.damagedFile;
      case Error(error: AppException(error: AppError.leftoverKeysNotCleared)):
        // The restore didn't start, so the file is still there.
        return const Result.error(
          AppException(AppError.leftoverKeysNotCleared),
        );
      case Error(error: VosskenException(error: VosskenError.conflict)):
        _forgetFile();
        return const Result.error(AppException(AppError.vaultExists));
      case Error(:final error):
        _forgetFile();
        return Result.error(error);
    }
    return const Result.ok(null);
  }

  void _forgetFile() {
    _file = null;
    _info = null;
    _password = _secretKey = '';
    _problem = null;
  }

  @override
  void dispose() {
    _disposed = true;
    // A running restore cleans up when it ends.
    if (_file != null && !restore.running) {
      unawaited(_backupRepository.discardPicked());
    }
    _password = _secretKey = '';
    pick.dispose();
    restore.dispose();
    super.dispose();
  }
}
