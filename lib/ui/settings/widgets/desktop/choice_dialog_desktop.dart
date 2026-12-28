import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';

/// Lets the user pick one of [values]. Null when they keep [current].
Future<T?> showChoiceDialogDesktop<T extends Object>(
  BuildContext context, {
  required String title,
  required String note,
  required List<T> values,
  required T current,
  required String Function(T) label,
}) => showDialogDesktop<T>(
  context: context,
  barrierLabel: context.l10n.cancelAction,
  builder: (context) => ShadDialog(
    title: Text(title),
    description: Text(note),
    closeIcon: const SizedBox.shrink(),
    actions: [
      ShadButton.outline(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.cancelAction),
      ),
    ],
    child: ShadRadioGroup<T>(
      initialValue: current,
      spacing: 14,
      onChanged: (value) => Navigator.of(context).pop(value),
      items: [
        for (final value in values)
          ShadRadio<T>(value: value, label: Text(label(value))),
      ],
    ),
  ),
);
