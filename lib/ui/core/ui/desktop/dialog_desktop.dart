import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Shows a dialog over a dimmed window. A tall one scrolls instead of touching
/// the window's edges.
Future<T?> showDialogDesktop<T>({
  required BuildContext context,
  required String barrierLabel,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) => showShadDialog<T>(
  context: context,
  barrierColor: const Color(0x80000000),
  barrierLabel: barrierLabel,
  barrierDismissible: barrierDismissible,
  builder: (context) =>
      Padding(padding: const EdgeInsets.all(24), child: builder(context)),
);
