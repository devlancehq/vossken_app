import 'dart:convert';

import '../../../domain/errors.dart';
import '../../../domain/models/generator/password_options.dart';
import '../../../domain/models/item/item_sort.dart';
import '../../../domain/models/settings/app_theme_mode.dart';
import '../../../domain/models/settings/auto_lock.dart';
import '../../../domain/models/settings/clipboard_expiry.dart';
import '../../../domain/models/settings/settings.dart';
import '../../../utils/result.dart';
import '../../services/file_service.dart';
import '../../services/vault_path_service.dart';
import 'settings_repository.dart';

class SettingsRepositoryLocal extends SettingsRepository {
  SettingsRepositoryLocal({
    required this._fileService,
    required this._vaultPathService,
  });

  static const _format = 1;
  static const _maxBytes = 4096;

  final FileService _fileService;
  final VaultPathService _vaultPathService;
  Settings _settings = const Settings();
  Future<Result<void>> _lastWrite = Future.value(const Result.ok(null));

  @override
  Settings get settings => _settings;

  @override
  Future<void> load() async {
    Settings? loaded;
    if (await _vaultPathService.settingsFilePath() case Ok(
      value: final path,
    )) {
      final text = await _fileService.readString(path, maxBytes: _maxBytes);
      if (text case Ok(:final value?)) loaded = _parse(value);
    }
    _set(loaded ?? const Settings());
  }

  @override
  Future<Result<void>> setThemeMode(AppThemeMode mode) =>
      _update(_settings.copyWith(themeMode: mode));

  @override
  Future<Result<void>> setItemSort(ItemSort sort) =>
      _update(_settings.copyWith(itemSort: sort));

  @override
  Future<Result<void>> setGenerator(PasswordOptions generator) async {
    if (!generator.isValid) {
      return const Result.error(AppException(AppError.invalidDraft));
    }
    return _update(_settings.copyWith(generator: generator));
  }

  @override
  Future<Result<void>> setBlockScreenshots({required bool enabled}) =>
      _update(_settings.copyWith(blockScreenshots: enabled));

  @override
  Future<Result<void>> setAutoLock(AutoLock autoLock) =>
      _update(_settings.copyWith(autoLock: autoLock));

  @override
  Future<Result<void>> setClipboardExpiry(ClipboardExpiry expiry) =>
      _update(_settings.copyWith(clipboardExpiry: expiry));

  @override
  Future<Result<void>> setSuggestAccounts({required bool enabled}) =>
      _update(_settings.copyWith(suggestAccounts: enabled));

  @override
  Future<Result<void>> setLastBackup(DateTime time) =>
      _update(_settings.copyWith(lastBackup: time.toUtc()));

  @override
  Future<Result<void>> reset() {
    _set(const Settings());
    return _enqueue(_fileService.deleteFile);
  }

  void _set(Settings settings) {
    if (settings == _settings) return;
    _settings = settings;
    notifyListeners();
  }

  Future<Result<void>> _update(Settings settings) {
    _set(settings);
    final json = jsonEncode(_toJson(settings));
    return _enqueue((path) => _fileService.writeStringAtomic(path, json));
  }

  /// Runs file changes one after another, so the newest one wins.
  Future<Result<void>> _enqueue(Future<Result<void>> Function(String) write) =>
      _lastWrite = _lastWrite.then(
        (_) async => switch (await _vaultPathService.settingsFilePath()) {
          Ok(value: final path) => await write(path),
          Error(:final error) => Result.error(error),
        },
      );

  static Map<String, Object> _toJson(Settings settings) => {
    'format': _format,
    'theme': settings.themeMode.name,
    'itemSort': settings.itemSort.name,
    'generator': {
      'mode': settings.generator.mode.name,
      'length': settings.generator.length,
      'lower': settings.generator.lower,
      'upper': settings.generator.upper,
      'digits': settings.generator.digits,
      'symbols': settings.generator.symbols,
      'noLookAlikes': settings.generator.noLookAlikes,
      'words': settings.generator.words,
      'capitalize': settings.generator.capitalize,
      'addNumber': settings.generator.addNumber,
      'hyphens': settings.generator.hyphens,
    },
    'blockScreenshots': settings.blockScreenshots,
    'autoLock': settings.autoLock.name,
    'clipboardExpiry': settings.clipboardExpiry.name,
    // Only when it is on, so files from before this setting stay valid.
    if (settings.suggestAccounts) 'suggestAccounts': true,
    'lastBackup': ?settings.lastBackup?.toIso8601String(),
  };

  /// Null unless the file is exactly what [_toJson] writes.
  static Settings? _parse(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (json
        case {
          'format': _format,
          'theme': final String theme,
          'itemSort': final String itemSort,
          'generator': final Map<String, Object?> generator,
          'blockScreenshots': final bool blockScreenshots,
          'autoLock': final String autoLock,
          'clipboardExpiry': final String clipboardExpiry,
        }
        when json.length ==
            7 +
                (json.containsKey('lastBackup') ? 1 : 0) +
                (json.containsKey('suggestAccounts') ? 1 : 0)) {
      final suggestAccounts = json.containsKey('suggestAccounts');
      if (suggestAccounts && json['suggestAccounts'] != true) return null;
      final DateTime? lastBackup;
      switch (json['lastBackup']) {
        case null when !json.containsKey('lastBackup'):
          lastBackup = null;
        case final String text:
          lastBackup = DateTime.tryParse(text)?.toUtc();
          if (lastBackup == null) return null;
        default:
          return null;
      }
      final parsed = (
        AppThemeMode.values.asNameMap()[theme],
        ItemSort.values.asNameMap()[itemSort],
        _parseGenerator(generator),
        AutoLock.values.asNameMap()[autoLock],
        ClipboardExpiry.values.asNameMap()[clipboardExpiry],
      );
      if (parsed case (
        final themeMode?,
        final itemSort?,
        final generator?,
        final autoLock?,
        final clipboardExpiry?,
      )) {
        return Settings(
          themeMode: themeMode,
          itemSort: itemSort,
          generator: generator,
          blockScreenshots: blockScreenshots,
          autoLock: autoLock,
          clipboardExpiry: clipboardExpiry,
          suggestAccounts: suggestAccounts,
          lastBackup: lastBackup,
        );
      }
    }
    return null;
  }

  static PasswordOptions? _parseGenerator(Map<String, Object?> json) {
    if (json
        case {
          'mode': final String modeName,
          'length': final int length,
          'lower': final bool lower,
          'upper': final bool upper,
          'digits': final bool digits,
          'symbols': final bool symbols,
          'noLookAlikes': final bool noLookAlikes,
          'words': final int words,
          'capitalize': final bool capitalize,
          'addNumber': final bool addNumber,
          'hyphens': final bool hyphens,
        }
        when json.length == 11) {
      final mode = GeneratorMode.values.asNameMap()[modeName];
      if (mode == null) return null;
      final generator = PasswordOptions(
        mode: mode,
        length: length,
        lower: lower,
        upper: upper,
        digits: digits,
        symbols: symbols,
        noLookAlikes: noLookAlikes,
        words: words,
        capitalize: capitalize,
        addNumber: addNumber,
        hyphens: hyphens,
      );
      return generator.isValid ? generator : null;
    }
    return null;
  }
}
