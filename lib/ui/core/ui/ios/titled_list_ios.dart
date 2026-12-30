import 'package:cupertino_ui/cupertino_ui.dart';

import 'section_caption_ios.dart';

/// A list section with its title above and an optional note below.
class TitledListIos extends StatelessWidget {
  const TitledListIos({
    super.key,
    required this.title,
    this.dividerInset = 48,
    required this.children,
    this.note,
  });

  final String title;

  /// Lines the dividers up with the titles.
  final double dividerInset;
  final List<Widget> children;
  final String? note;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      Semantics(
        header: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: SectionCaptionIos(title.toUpperCase()),
        ),
      ),
      CupertinoListSection.insetGrouped(
        margin: EdgeInsets.zero,
        topMargin: 0,
        dividerMargin: 16,
        additionalDividerMargin: dividerInset,
        children: children,
      ),
      if (note case final note?)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: SectionCaptionIos(note),
        ),
    ],
  );
}
