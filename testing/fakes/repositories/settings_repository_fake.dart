import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/settings/settings_repository.dart';
import 'package:vossken_app/domain/models/generator/password_options.dart';
import 'package:vossken_app/domain/models/item/item_sort.dart';
import 'package:vossken_app/domain/models/settings/app_theme_mode.dart';
import 'package:vossken_app/domain/models/settings/auto_lock.dart';
import 'package:vossken_app/domain/models/settings/clipboard_expiry.dart';
import 'package:vossken_app/domain/models/settings/settings.dart';
import 'package:vossken_app/utils/result.dart';

class SettingsRepositoryFake extends Fake
    with ChangeNotifier
    implements SettingsRepository {
  SettingsRepositoryFake({List<String>? log}) : log = log ?? [];

  final List<String> log;

  @override
  Settings settings = const Settings();

  @override
  Future<void> load() async => log.add('loadSettings');

  @override
  Future<Result<void>> setGenerator(PasswordOptions generator) async {
    log.add('setGenerator');
    settings = settings.copyWith(generator: generator);
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> setItemSort(ItemSort sort) async {
    log.add('setItemSort');
    settings = settings.copyWith(itemSort: sort);
    notifyListeners();
    return const Result.ok(null);
  }

  /// Changes still apply, as in the app, but report a failure.
  Exception? failSave;

  Future<Result<void>> _update(Settings changed) async {
    settings = changed;
    notifyListeners();
    final error = failSave;
    return error == null ? const Result.ok(null) : Result.error(error);
  }

  @override
  Future<Result<void>> setThemeMode(AppThemeMode mode) =>
      _update(settings.copyWith(themeMode: mode));

  @override
  Future<Result<void>> setBlockScreenshots({required bool enabled}) =>
      _update(settings.copyWith(blockScreenshots: enabled));

  @override
  Future<Result<void>> setAutoLock(AutoLock autoLock) =>
      _update(settings.copyWith(autoLock: autoLock));

  @override
  Future<Result<void>> setClipboardExpiry(ClipboardExpiry expiry) =>
      _update(settings.copyWith(clipboardExpiry: expiry));

  @override
  Future<Result<void>> setSuggestAccounts({required bool enabled}) =>
      _update(settings.copyWith(suggestAccounts: enabled));

  @override
  Future<Result<void>> setLastBackup(DateTime time) =>
      _update(settings.copyWith(lastBackup: time.toUtc()));

  @override
  Future<Result<void>> reset() async {
    log.add('resetSettings');
    settings = const Settings();
    return const Result.ok(null);
  }
}
