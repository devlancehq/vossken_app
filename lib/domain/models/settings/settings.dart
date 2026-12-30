import 'package:freezed_annotation/freezed_annotation.dart';

import '../generator/password_options.dart';
import '../item/item_sort.dart';
import 'app_theme_mode.dart';
import 'auto_lock.dart';
import 'clipboard_expiry.dart';

part 'settings.freezed.dart';

/// Preferences kept in a plain file that can end up in device backups. Never
/// add secrets or anything about the vault's contents.
///
/// The defaults are also used when the file is missing or broken, so a
/// security setting has to default to its strictest value.
@freezed
abstract class Settings with _$Settings {
  const factory Settings({
    @Default(AppThemeMode.system) AppThemeMode themeMode,
    @Default(ItemSort.name) ItemSort itemSort,
    @Default(PasswordOptions()) PasswordOptions generator,

    /// Protects the whole app from screen capture. Screens that show a secret
    /// are always protected.
    @Default(true) bool blockScreenshots,
    @Default(AutoLock.fiveMinutes) AutoLock autoLock,

    /// Only used on iOS.
    @Default(ClipboardExpiry.thirtySeconds) ClipboardExpiry clipboardExpiry,

    /// Whether the system gets a list of the vault's websites and usernames, to
    /// suggest accounts. Only used on iOS and macOS. The AutoFill extension
    /// reads it too.
    @Default(false) bool suggestAccounts,

    /// When a backup was last exported here, in UTC.
    DateTime? lastBackup,
  }) = _Settings;
}
