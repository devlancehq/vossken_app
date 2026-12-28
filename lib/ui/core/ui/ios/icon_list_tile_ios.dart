import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/item/search_result.dart';
import '../../themes/ios_theme.dart';
import '../field_match_line.dart';
import '../folder_path_line.dart';
import '../letters_or_icon.dart';
import 'checkbox_ios.dart';

/// [CupertinoListTile] with an icon, a title and a subtitle.
/// Shows a chevron when it can be tapped, unless [showChevron] is false.
class IconListTileIos extends StatelessWidget {
  /// Lines a section's dividers up with the title.
  static const double additionalDividerMargin = 50;

  /// What a check mark before the icon adds to it.
  static const double checkWidth = 36;

  const IconListTileIos({
    super.key,
    required this.icon,
    required this.title,
    this.titleLines = 1,
    required this.subtitle,
    this.subtitleLines = 4,
    this.match,
    this.folderPath,
    this.circled = false,
    this.letters,
    this.showChevron = true,
    this.trailing,
    this.checked,
    this.faded = false,
    this.isDestructive = false,
    this.onTap,
    this.onLongPress,
  });

  final IconData icon;
  final String title;
  final int titleLines;
  final String? subtitle;
  final int subtitleLines;

  /// The field that a search found, on a line of its own unless it is null.
  final FieldMatch? match;

  /// Shown on a line of its own unless it is null.
  final List<String>? folderPath;

  /// Puts the icon in a grey circle instead of tinting it.
  final bool circled;

  /// Shown in the circle instead of the icon.
  final String? letters;

  /// A tap that doesn't open another page needs no chevron.
  final bool showChevron;

  /// Shown instead of the chevron, for example a switch.
  final Widget? trailing;

  /// Shows a check mark that can be on or off, unless it is null.
  final bool? checked;

  /// For a row that can't be used here.
  final bool faded;

  /// Whether a tap leads to a delete.
  final bool isDestructive;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final textTheme = CupertinoTheme.of(context).textTheme;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final match = this.match;
    final folderPath = this.folderPath;
    final smallStyle = textTheme.footnote.copyWith(color: secondary);
    final subtitle = this.subtitle == null
        ? null
        : Text(
            this.subtitle!,
            maxLines: subtitleLines,
            style: textTheme.subheadline.copyWith(color: secondary),
          );
    final checked = this.checked;
    final red = isDestructive
        ? CupertinoColors.destructiveRed.resolveFrom(context)
        : null;
    final leading = circled
        ? Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: CupertinoColors.systemFill.resolveFrom(context),
              shape: BoxShape.circle,
            ),
            child: LettersOrIcon(
              letters: letters,
              style: CupertinoTheme.of(context).textTheme.footnote.copyWith(
                fontWeight: FontWeight.w600,
              ),
              icon: icon,
              iconSize: 20,
              color: CupertinoColors.label.resolveFrom(context),
            ),
          )
        : Icon(
            icon,
            size: 20,
            color: red ?? CupertinoTheme.of(context).primaryColor,
          );
    final tile = CupertinoListTile(
      leading: checked == null
          ? leading
          // The leading size is also the height, so this can't be part of it.
          : OverflowBox(
              maxWidth: 36 + checkWidth,
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                children: [
                  SizedBox(
                    width: checkWidth,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: IgnorePointer(
                        child: ExcludeSemantics(
                          // Only as wide as the mark, without its tap area.
                          child: SizedBox(
                            width: 22,
                            child: OverflowBox(
                              maxWidth: 44,
                              maxHeight: 44,
                              child: CheckboxIos(
                                value: checked,
                                onChanged: (_) {},
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 36, child: Center(child: leading)),
                ],
              ),
            ),
      leadingSize: 36,
      leadingToTitle: checked == null ? 12 : 12 + checkWidth,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
      title: Text(
        title,
        maxLines: titleLines,
        style: red == null ? null : TextStyle(color: red),
      ),
      subtitle: folderPath == null && match == null
          ? subtitle
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                ?subtitle,
                if (match != null)
                  FieldMatchLine(
                    match: match,
                    icon: CupertinoIcons.doc_text_search,
                    hiddenIcon: CupertinoIcons.lock,
                    style: smallStyle,
                  ),
                if (folderPath != null)
                  FolderPathLine(
                    path: folderPath,
                    folderIcon: CupertinoIcons.folder,
                    noFolderIcon: CupertinoIcons.folder_badge_minus,
                    style: smallStyle,
                  ),
              ],
            ),
      trailing:
          trailing ??
          (onTap != null && showChevron && checked == null
              ? const CupertinoListTileChevron()
              : null),
      onTap: onTap,
    );
    if (faded) return Opacity(opacity: 0.4, child: tile);
    if (checked != null) {
      return MergeSemantics(
        child: Semantics(
          checked: checked,
          enabled: onTap != null,
          child: tile,
        ),
      );
    }
    return onLongPress == null
        ? tile
        : GestureDetector(onLongPress: onLongPress, child: tile);
  }
}
