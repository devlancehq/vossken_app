import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../error_text.dart';

void showErrorDesktop(BuildContext context, Exception error) =>
    showMessageDesktop(context, errorText(context.l10n, error));

void showMessageDesktop(BuildContext context, String message) {
  ShadToaster.of(context).show(
    ShadToast(
      title: Semantics(
        liveRegion: true,
        child: Text(message),
      ),
    ),
  );
}

/// Shows [message] with a button for a few seconds. The returned callback
/// takes it away earlier.
VoidCallback showActionMessageDesktop(
  BuildContext context, {
  required String message,
  required String action,
  required VoidCallback onAction,
}) {
  final toaster = ShadToaster.of(context);
  void hide() {
    if (toaster.mounted) unawaited(toaster.hide());
  }

  toaster.show(
    ShadToast(
      title: Semantics(liveRegion: true, child: Text(message)),
      action: ShadButton.outline(
        size: ShadButtonSize.sm,
        onPressed: () {
          hide();
          onAction();
        },
        child: Text(action),
      ),
    ),
  );
  return () => WidgetsBinding.instance.addPostFrameCallback((_) => hide());
}
