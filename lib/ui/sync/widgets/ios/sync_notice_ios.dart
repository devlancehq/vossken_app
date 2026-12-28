import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../domain/models/sync/sync_notice.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/ios/notice_card_ios.dart';
import '../../view_models/sync_password_viewmodel.dart';
import '../sync_text.dart';
import 'sync_password_dialog_ios.dart';

/// Says above a list what the user should know about sync.
class SyncNoticeIos extends StatelessWidget {
  const SyncNoticeIos(
    this.notice, {
    super.key,
    required this.newDevices,
    required this.onDismiss,
  });

  final SyncNotice notice;
  final int newDevices;

  /// For new devices. The other notices stay until they are solved.
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ({String label, VoidCallback onPressed}) open(
      String route,
      String label,
    ) => (label: label, onPressed: () => unawaited(context.push(route)));
    ({String label, VoidCallback onPressed}) password(
      SyncPasswordReason reason,
      String label,
    ) => (
      label: label,
      onPressed: () => unawaited(showSyncPasswordDialogIos(context, reason)),
    );
    return NoticeCardIos(
      icon: notice == SyncNotice.newDevices
          ? CupertinoIcons.device_phone_portrait
          : CupertinoIcons.exclamationmark_triangle,
      message: syncNoticeText(l10n, notice, newDevices: newDevices),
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
          (label: l10n.dismissAction, onPressed: onDismiss),
          open(Routes.syncDevices, l10n.syncNoticeReview),
        ],
      },
    );
  }
}
