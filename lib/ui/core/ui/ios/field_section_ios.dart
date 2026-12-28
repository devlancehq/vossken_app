import 'package:cupertino_ui/cupertino_ui.dart';

import 'section_caption_ios.dart';

/// One field with its caption above and an optional error below.
class FieldSectionIos extends StatelessWidget {
  const FieldSectionIos({
    super.key,
    required this.label,
    required this.error,
    required this.child,
  });

  // A list section adds this around its own header.
  static const _captionPadding = EdgeInsets.symmetric(horizontal: 4);

  final String label;
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    final errorColor = CupertinoColors.systemRed.resolveFrom(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        ExcludeSemantics(
          child: Padding(
            padding: _captionPadding,
            child: SectionCaptionIos(
              label.toUpperCase(),
              color: error == null ? null : errorColor,
            ),
          ),
        ),
        CupertinoListSection.insetGrouped(
          margin: EdgeInsets.zero,
          topMargin: 0,
          children: [child],
        ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: _captionPadding,
              child: SectionCaptionIos(
                error,
                color: errorColor,
                icon: CupertinoIcons.exclamationmark_circle,
              ),
            ),
          ),
      ],
    );
  }
}
