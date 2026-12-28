import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../error_text.dart';

Future<void> showErrorIos(BuildContext context, Exception error) =>
    showMessageIos(
      context,
      title: context.l10n.errorTitle,
      message: errorText(context.l10n, error),
    );

Future<void> showMessageIos(
  BuildContext context, {
  required String title,
  required String message,
}) {
  return showCupertinoDialog<void>(
    context: context,
    builder: (context) => CupertinoAlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.okAction),
        ),
      ],
    ),
  );
}
