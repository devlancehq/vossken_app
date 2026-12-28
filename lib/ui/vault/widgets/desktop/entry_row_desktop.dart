import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/item/search_result.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/ui/desktop/selectable_row_desktop.dart';
import '../../../core/ui/field_match_line.dart';
import '../../../core/ui/folder_path_line.dart';
import '../../../core/ui/letters_or_icon.dart';

/// Folder or item in a list.
class EntryRowDesktop extends StatelessWidget {
  const EntryRowDesktop({
    super.key,
    required this.icon,
    this.letters,
    required this.title,
    required this.subtitle,
    this.match,
    this.folderPath,
    this.selected = false,
    this.checked = false,
    this.trailing,
    required this.onPressed,
  });

  final IconData icon;

  /// Shown instead of the icon.
  final String? letters;
  final String title;
  final String? subtitle;

  /// The field that a search found, on a line of its own unless it is null.
  final FieldMatch? match;

  /// Shown on a line of its own unless it is null.
  final List<String>? folderPath;
  final bool selected;

  /// Shows a check mark in place of the icon.
  final bool checked;
  final Widget? trailing;

  /// Null if the row can't be used here.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final subtitle = this.subtitle;
    final match = this.match;
    final folderPath = this.folderPath;
    final marked = selected || checked;
    final lines = [subtitle, match, folderPath].nonNulls.length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: SelectableRowDesktop(
        // One line fits next to the icon.
        height: 58 + 20.0 * (lines - 1).clamp(0, 2),
        selected: marked,
        selectedColor: colors.primary.withValues(alpha: 0.1),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        onPressed: onPressed,
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: checked
                    ? colors.primary
                    : selected
                    ? colors.card
                    : colors.muted,
                shape: BoxShape.circle,
              ),
              child: LettersOrIcon(
                letters: checked ? null : letters,
                style: DesktopTheme.captionStyle(
                  context,
                ).copyWith(fontWeight: FontWeight.w500),
                icon: checked ? LucideIcons.check : icon,
                iconSize: 16,
                color: checked
                    ? colors.primaryForeground
                    : selected
                    ? colors.primary
                    : colors.foreground,
              ),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.small.copyWith(
                      color: colors.foreground,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DesktopTheme.captionStyle(context),
                    ),
                  if (match != null)
                    FieldMatchLine(
                      match: match,
                      icon: LucideIcons.textSearch,
                      hiddenIcon: LucideIcons.lock,
                      style: DesktopTheme.captionStyle(context),
                    ),
                  if (folderPath != null)
                    FolderPathLine(
                      path: folderPath,
                      folderIcon: LucideIcons.folder,
                      noFolderIcon: LucideIcons.folderX,
                      style: DesktopTheme.captionStyle(context),
                    ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
