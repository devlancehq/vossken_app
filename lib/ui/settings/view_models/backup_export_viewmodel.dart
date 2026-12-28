import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/backup/export_outcome.dart';
import '../../../domain/use_cases/backup/backup_export_use_case.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// Exports a backup after the master password was checked.
class BackupExportViewModel extends ChangeNotifier {
  BackupExportViewModel({
    required this._backupExportUseCase,
    required this._autoLockRepository,
  }) {
    export = Command0(_export);
  }

  final BackupExportUseCase _backupExportUseCase;
  final AutoLockRepository _autoLockRepository;

  /// Slow. Runs until the system's save dialog is closed. The value is null if
  /// the password is wrong.
  late final Command0<ExportOutcome?> export;

  String _password = '';
  bool _obscurePassword = true;
  bool _isPasswordWrong = false;

  bool get obscurePassword => _obscurePassword;

  /// Until the password changes.
  bool get isPasswordWrong => _isPasswordWrong;

  bool get canExport => _password.isNotEmpty;

  void setPassword(String value) {
    _autoLockRepository.activity();
    if (value == _password) return;
    _password = value;
    _isPasswordWrong = false;
    notifyListeners();
  }

  void toggleObscurePassword() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  Future<Result<ExportOutcome?>> _export() async {
    _isPasswordWrong = false;
    switch (await _backupExportUseCase.export(utf8.encode(_password))) {
      case Ok(:final value):
        // Cancelled keeps the password for another try.
        if (value is ExportSaved) _password = '';
        return Result.ok(value);
      case Error(error: VosskenException(error: VosskenError.wrongPassword)):
        _isPasswordWrong = true;
        return const Result.ok(null);
      case Error(:final error):
        return Result.error(error);
    }
  }

  @override
  void dispose() {
    _password = '';
    export.dispose();
    super.dispose();
  }
}
