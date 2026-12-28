import 'package:cupertino_ui/cupertino_ui.dart';

import '../../themes/ios_theme.dart';
import '../icon_note.dart';

/// [IconNote] in the look of a page.
class PageNoteIos extends StatelessWidget {
  const PageNoteIos(this.text, {super.key, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => IconNote(
    icon: icon,
    text: text,
    style: CupertinoTheme.of(context).textTheme.footnote.copyWith(
      color: IosTheme.supportingText.resolveFrom(context),
    ),
  );
}
