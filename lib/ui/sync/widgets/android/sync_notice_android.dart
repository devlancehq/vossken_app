import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/sync/sync_notice.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/notice_card.dart';
import '../../view_models/sync_password_viewmodel.dart';
import '../sync_text.dart';
import 'sync_password_dialog_android.dart';

/// Says above a list what the user should know about sync.
class SyncNoticeAndroid extends StatelessWidget {
  const SyncNoticeAndroid(
    this.notice, {
    super.key,
    required this.newDevices,
    required this.onDismiss,
  });

  final SyncNotice notice;
  final int newDevices;

  /// For new devices. The other notices stay until they are solved.
  final VoidCallback onDismiss;

  Future<void> _askPassword(
    BuildContext context,
    SyncPasswordReason reason,
  ) async {
    // The notice is gone by then.
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.syncResumed;
    if (await showSyncPasswordDialogAndroid(context, reason) != true) return;
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    Widget open(String route, String label) => TextButton(
      onPressed: () => unawaited(context.push(route)),
      child: Text(label),
    );
    Widget password(SyncPasswordReason reason, String label) => TextButton(
      onPressed: () => unawaited(_askPassword(context, reason)),
      child: Text(label),
    );
    return NoticeCard(
      icon: GroupedListIcon(
        notice == SyncNotice.newDevices
            ? Icons.devices_outlined
            : Icons.sync_problem,
      ),
      message: syncNoticeText(l10n, notice, newDevices: newDevices),
      textStyle: theme.textTheme.bodyMedium!,
      color: theme.colorScheme.surfaceContainerHigh,
      borderRadius: 16,
      actions: switch (notice) {
        SyncNotice.loginNeeded => [
          open(Routes.sync, l10n.syncNoticeOpen),
          password(SyncPasswordReason.loginNeeded, l10n.syncEnterPassword),
        ],
        SyncNotice.signedOut => [
          open(Routes.sync, l10n.syncNoticeOpen),
          password(SyncPasswordReason.signedOut, l10n.syncJoinAgain),
        ],
        SyncNotice.identityChanged => [
          open(Routes.sync, l10n.syncNoticeOpen),
        ],
        SyncNotice.newDevices => [
          TextButton(onPressed: onDismiss, child: Text(l10n.dismissAction)),
          open(Routes.syncDevices, l10n.syncNoticeReview),
        ],
      },
    );
  }
}
