import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../domain/models/sync/sync_notice.dart';
import '../../../domain/models/sync/sync_phase.dart';
import '../../../l10n/l10n.dart';
import '../../core/error_text.dart';
import '../view_models/sync_viewmodel.dart';

/// How sync is doing, for the choice of an icon and a colour.
enum SyncMood { good, busy, bad }

/// The state of sync in a few words.
String syncPhaseTitle(
  AppLocalizations l10n,
  SyncPhase phase, {
  required bool hasProblem,
  bool hasSynced = false,
}) => switch (phase) {
  SyncPhase.unknown || SyncPhase.off => l10n.syncOff,
  SyncPhase.idle when hasProblem => l10n.syncFailed,
  SyncPhase.idle => hasSynced ? l10n.syncDone : l10n.syncOnTitle,
  SyncPhase.syncing => l10n.syncRunning,
  SyncPhase.loginNeeded => l10n.syncPaused,
  SyncPhase.identityChanged => l10n.syncIdentityChanged,
  SyncPhase.signedOut => l10n.syncSignedOut,
  SyncPhase.stopped => l10n.syncStopped,
};

extension SyncViewModelText on SyncViewModel {
  SyncMood get mood => switch (phase) {
    SyncPhase.syncing => SyncMood.busy,
    SyncPhase.idle when problem == null => SyncMood.good,
    _ => SyncMood.bad,
  };

  String title(AppLocalizations l10n) => syncPhaseTitle(
    l10n,
    phase,
    hasProblem: problem != null,
    hasSynced: lastSyncedAt != null,
  );

  String details(BuildContext context) {
    final l10n = context.l10n;
    return switch (phase) {
      SyncPhase.syncing =>
        status.pending > 0 ? l10n.syncPending(status.pending) : status.host,
      SyncPhase.idle when problem != null => errorText(l10n, problem!),
      SyncPhase.idle => switch (lastSyncedAt) {
        null => status.host,
        final time => l10n.syncDoneAt(timeText(context, time)),
      },
      SyncPhase.loginNeeded => l10n.syncLoginNeededText,
      SyncPhase.identityChanged => l10n.syncIdentityChangedText(status.host),
      SyncPhase.signedOut => l10n.syncSignedOutText,
      SyncPhase.stopped => l10n.syncStoppedText,
      SyncPhase.unknown || SyncPhase.off => '',
    };
  }

  String serverText(AppLocalizations l10n) =>
      phase == SyncPhase.identityChanged
      ? l10n.syncServerOwn
      : l10n.syncServerPinned;

  /// The row that opens the list of devices.
  String devicesText(AppLocalizations l10n) =>
      newDevices > 0 ? l10n.devicesRowNew(newDevices) : l10n.devicesRow;

  /// The row that opens the list of conflict copies.
  String conflictsText(AppLocalizations l10n) =>
      l10n.conflictsRow(conflictCount);

  /// What the user should know about the last runs.
  List<String> warnings(AppLocalizations l10n) => [
    if (hasServerMisbehaved) l10n.syncMisbehavedWarning,
    if (status.quarantined > 0)
      l10n.syncQuarantinedWarning(status.quarantined),
  ];

  /// In groups of four, so that it can be compared and typed.
  String get shownVaultId => (vaultId ?? '')
      .replaceAllMapped(RegExp('.{4}'), (match) => '${match[0]} ')
      .trimRight();
}

String syncNoticeText(
  AppLocalizations l10n,
  SyncNotice notice, {
  required int newDevices,
}) => switch (notice) {
  SyncNotice.loginNeeded => l10n.syncNoticeLogin,
  SyncNotice.signedOut => l10n.syncNoticeSignedOut,
  SyncNotice.identityChanged => l10n.syncNoticeIdentity,
  SyncNotice.newDevices => l10n.syncNoticeNewDevices(newDevices),
};

/// With the date, unless it is today.
String timeText(BuildContext context, DateTime time) {
  final now = DateTime.now();
  final local = time.toLocal();
  final clock = MediaQuery.alwaysUse24HourFormatOf(context)
      ? DateFormat.Hm()
      : DateFormat.jm();
  final isToday =
      (now.year, now.month, now.day) == (local.year, local.month, local.day);
  return isToday
      ? clock.format(local)
      : '${DateFormat.MMMd().format(local)}, ${clock.format(local)}';
}

List<String> serverSees(AppLocalizations l10n) => [
  l10n.syncSetupSeesIds,
  l10n.syncSetupSeesRecords,
  l10n.syncSetupSeesTimes,
  l10n.syncSetupSeesIp,
];

List<String> serverNeverSees(AppLocalizations l10n) => [
  l10n.syncSetupNeverNames,
  l10n.syncSetupNeverFields,
  l10n.syncSetupNeverKeys,
];
