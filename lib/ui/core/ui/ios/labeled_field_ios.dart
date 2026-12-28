import 'package:cupertino_ui/cupertino_ui.dart';

import 'section_caption_ios.dart';

/// A field on a white rounded row with its label above, as in a grouped list.
/// [child] tells screen readers the label itself.
class LabeledFieldIos extends StatelessWidget {
  const LabeledFieldIos({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
            child: SectionCaptionIos(label.toUpperCase()),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: CupertinoColors.secondarySystemGroupedBackground
                .resolveFrom(
                  context,
                ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: child,
        ),
      ],
    );
  }
}
