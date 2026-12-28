import '../../../domain/models/sync/sync_device.dart';
import '../../../l10n/l10n.dart';

/// What kind of device to draw.
enum DeviceLook { phone, computer, unknown }

extension SyncDeviceText on SyncDevice {
  DeviceLook get look => switch (platform) {
    'android' || 'ios' => DeviceLook.phone,
    'macos' || 'linux' || 'windows' => DeviceLook.computer,
    _ => DeviceLook.unknown,
  };

  String shownName(AppLocalizations l10n) => switch (name) {
    null || '' => l10n.deviceUnnamed,
    final name => name,
  };

  /// What the server knows about it, in days only.
  String details(AppLocalizations l10n, {DateTime? now}) {
    if (revoked) return l10n.deviceSignedOut;
    final utc = (now ?? DateTime.now()).toUtc();
    final today = DateTime.utc(utc.year, utc.month, utc.day);
    // The server's clock can be ahead.
    if (!thisDevice && !createdDay.isBefore(today)) {
      return l10n.deviceJoinedToday;
    }
    final days = today.difference(lastSeenDay).inDays;
    return l10n.deviceSynced(days < 0 ? 0 : days);
  }

  String signOutTitle(AppLocalizations l10n) => switch (name) {
    null || '' => l10n.deviceSignOutTitleUnnamed,
    final name => l10n.deviceSignOutTitle(name),
  };
}
