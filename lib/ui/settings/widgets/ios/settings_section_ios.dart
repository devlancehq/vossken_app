import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';

/// Rows of the settings with an optional title above and an optional note below.
class SettingsSectionIos extends StatelessWidget {
  const SettingsSectionIos({
    super.key,
    this.title,
    required this.children,
    this.note,
  });

  final String? title;
  final String? note;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => CupertinoListSection.insetGrouped(
    // A title brings its own room.
    margin: EdgeInsets.fromLTRB(16, title == null ? 16 : 0, 16, 8),
    additionalDividerMargin: IconListTileIos.additionalDividerMargin,
    // Screen readers would otherwise read a whole section as one.
    header: title == null
        ? null
        : Semantics(
            container: true,
            header: true,
            child: SectionCaptionIos(title!.toUpperCase()),
          ),
    footer: note == null
        ? null
        : Semantics(container: true, child: SectionCaptionIos(note!)),
    children: [for (final child in children) MergeSemantics(child: child)],
  );
}
