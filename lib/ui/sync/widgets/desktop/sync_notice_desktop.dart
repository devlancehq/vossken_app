import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/sync/sync_notice.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/desktop/notice_desktop.dart';
import '../../view_models/sync_password_viewmodel.dart';
import '../sync_text.dart';
import 'sync_password_dialog_desktop.dart';

/// Says above a list what the user should know about sync.
class SyncNoticeDesktop extends StatelessWidget {
  const SyncNoticeDesktop(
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
    Widget button(String label, VoidCallback onPressed) => ShadButton.outline(
      size: ShadButtonSize.sm,
      onPressed: onPressed,
      child: Flexible(
        child: Text(label, overflow: TextOverflow.ellipsis),
      ),
    );
    Widget password(SyncPasswordReason reason, String label) => button(
      label,
      () => unawaited(showSyncPasswordDialogDesktop(context, reason)),
    );
    final open = button(l10n.syncNoticeOpen, () => context.go(Routes.sync));
    return NoticeDesktop(
      message: syncNoticeText(l10n, notice, newDevices: newDevices),
      onDismiss: notice == SyncNotice.newDevices ? onDismiss : null,
      actions: switch (notice) {
        SyncNotice.loginNeeded => [
          password(SyncPasswordReason.loginNeeded, l10n.syncEnterPassword),
          open,
        ],
        SyncNotice.signedOut => [
          password(SyncPasswordReason.signedOut, l10n.syncJoinAgain),
          open,
        ],
        SyncNotice.identityChanged => [open],
        SyncNotice.newDevices => [
          button(
            l10n.syncNoticeReview,
            () => context.go(Routes.syncDevices),
          ),
        ],
      },
    );
  }
}
