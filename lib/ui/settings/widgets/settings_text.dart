import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../../../domain/models/backup/export_result.dart';
import '../../../domain/models/settings/app_theme_mode.dart';
import '../../../domain/models/settings/auto_lock.dart';
import '../../../domain/models/settings/clipboard_expiry.dart';
import '../../../domain/models/sync/sync_phase.dart';
import '../../../l10n/l10n.dart';
import '../../sync/widgets/sync_text.dart';
import '../view_models/settings_viewmodel.dart';

String _duration(AppLocalizations l10n, Duration? duration) =>
    switch (duration) {
      null => l10n.durationNever,
      Duration(inSeconds: < 60) => l10n.durationSeconds(duration.inSeconds),
      _ => l10n.durationMinutes(duration.inMinutes),
    };

String lastBackupText(AppLocalizations l10n, DateTime? lastBackup) =>
    lastBackup == null
    ? l10n.settingsBackupNever
    : l10n.settingsBackupLast(backupDate(lastBackup));

String backupDate(DateTime time) => DateFormat.yMMMd().format(time.toLocal());

/// Where sync stands, in the row that opens its page.
String syncSummary(AppLocalizations l10n, SettingsViewModel viewModel) {
  final host = viewModel.syncHost;
  if (host.isEmpty) return l10n.syncOff;
  final phase = viewModel.syncPhase;
  final hasProblem = viewModel.hasSyncProblem;
  final title = phase == SyncPhase.idle && !hasProblem
      ? l10n.syncOn
      : syncPhaseTitle(l10n, phase, hasProblem: hasProblem);
  return '$title · $host';
}

extension ExportResultText on ExportResult {
  /// Null if everything is in the backup.
  String? warning(AppLocalizations l10n) =>
      damagedIds.isEmpty ? null : l10n.backupExportDamaged(damagedIds.length);
}

/// In the largest unit that fits, as file managers show it.
String fileSize(int bytes) => switch (bytes) {
  < 1000 => '$bytes\u00A0B',
  < 1000000 => '${(bytes / 1000).round()}\u00A0KB',
  _ => '${(bytes / 1000000).toStringAsFixed(1)}\u00A0MB',
};

extension AppThemeModeText on AppThemeMode {
  String label(AppLocalizations l10n) => switch (this) {
    AppThemeMode.system => l10n.settingsThemeSystem,
    AppThemeMode.light => l10n.settingsThemeLight,
    AppThemeMode.dark => l10n.settingsThemeDark,
  };
}

extension AutoLockText on AutoLock {
  String label(AppLocalizations l10n) => _duration(l10n, timeout);

  /// When the vault locks.
  String details(AppLocalizations l10n) {
    final onPhone = switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.fuchsia => true,
      _ => false,
    };
    return switch (timeout?.inMinutes) {
      null =>
        onPhone
            ? l10n.settingsAutoLockNever
            : l10n.settingsAutoLockNeverDesktop,
      final minutes =>
        onPhone
            ? l10n.settingsAutoLockText(minutes)
            : l10n.settingsAutoLockTextDesktop(minutes),
    };
  }
}

extension ClipboardExpiryText on ClipboardExpiry {
  String label(AppLocalizations l10n) => _duration(l10n, duration);

  String details(AppLocalizations l10n) => duration == null
      ? l10n.settingsClipboardNever
      : l10n.settingsClipboardText(label(l10n));
}
