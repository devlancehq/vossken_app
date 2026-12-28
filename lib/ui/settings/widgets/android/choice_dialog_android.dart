import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';

/// Lets the user pick one of [values]. Null when they keep [current].
Future<T?> showChoiceDialogAndroid<T extends Object>(
  BuildContext context, {
  required String title,
  required List<T> values,
  required T current,
  required String Function(T) label,
  String? note,
}) => showDialog<T>(
  context: context,
  builder: (context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(title),
      scrollable: true,
      contentPadding: const EdgeInsets.only(top: 16),
      content: RadioGroup<T>(
        groupValue: current,
        onChanged: (value) => Navigator.of(context).pop(value),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final value in values)
              RadioListTile<T>(
                value: value,
                title: Text(label(value)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            if (note != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Text(
                  note,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancelAction),
        ),
      ],
    );
  },
);
