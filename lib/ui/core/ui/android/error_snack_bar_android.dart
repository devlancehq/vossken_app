import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../error_text.dart';

void showErrorAndroid(BuildContext context, Exception error) =>
    showMessageAndroid(context, errorText(context.l10n, error));

void showMessageAndroid(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Shows [message] with a button for a few seconds. The returned callback
/// takes it away earlier.
VoidCallback showActionMessageAndroid(
  BuildContext context, {
  required String message,
  required String action,
  required VoidCallback onAction,
}) {
  final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
  var closed = false;
  final snackBar = messenger.showSnackBar(
    SnackBar(
      persist: false,
      duration: const Duration(seconds: 6),
      content: Semantics(liveRegion: true, child: Text(message)),
      action: SnackBarAction(label: action, onPressed: onAction),
    ),
  );
  unawaited(snackBar.closed.then((_) => closed = true));
  return () => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!closed && messenger.mounted) messenger.removeCurrentSnackBar();
  });
}
