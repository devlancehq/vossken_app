import 'package:material_ui/material_ui.dart';

import '../icon_note.dart';

/// [IconNote] in the look of a page.
class PageNoteAndroid extends StatelessWidget {
  const PageNoteAndroid(this.text, {super.key, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IconNote(
      icon: icon,
      text: text,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
