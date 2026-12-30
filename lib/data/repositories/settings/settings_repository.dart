import 'package:flutter/foundation.dart';

import '../../../domain/models/generator/password_options.dart';
import '../../../domain/models/item/item_sort.dart';
import '../../../domain/models/settings/app_theme_mode.dart';
import '../../../domain/models/settings/auto_lock.dart';
import '../../../domain/models/settings/clipboard_expiry.dart';
import '../../../domain/models/settings/settings.dart';
import '../../../utils/result.dart';

/// Changes apply at once. If saving one fails, it lasts until the app closes.
abstract class SettingsRepository extends ChangeNotifier {
  Settings get settings;

  /// Reads the saved settings, or the defaults if they can't be read.
  Future<void> load();

  Future<Result<void>> setThemeMode(AppThemeMode mode);

  Future<Result<void>> setItemSort(ItemSort sort);

  /// Refuses options that aren't valid.
  Future<Result<void>> setGenerator(PasswordOptions generator);

  Future<Result<void>> setBlockScreenshots({required bool enabled});

  Future<Result<void>> setAutoLock(AutoLock autoLock);

  Future<Result<void>> setClipboardExpiry(ClipboardExpiry expiry);

  Future<Result<void>> setSuggestAccounts({required bool enabled});

  Future<Result<void>> setLastBackup(DateTime time);

  /// Back to the defaults. Deletes the saved settings.
  Future<Result<void>> reset();
}
