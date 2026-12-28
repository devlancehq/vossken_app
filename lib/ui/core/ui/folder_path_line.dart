import 'package:flutter/widgets.dart';

import '../../../l10n/l10n.dart';
import 'icon_line.dart';

/// Where an item is, as the last line of its row in a list.
class FolderPathLine extends StatelessWidget {
  const FolderPathLine({
    super.key,
    required this.path,
    required this.folderIcon,
    required this.noFolderIcon,
    required this.style,
  });

  /// Folder names from the top. Empty at the top level.
  final List<String> path;
  final IconData folderIcon;
  final IconData noFolderIcon;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => IconLine(
    icon: path.isEmpty ? noFolderIcon : folderIcon,
    text: path.isEmpty ? context.l10n.itemNoFolder : path.join(' › '),
    style: style,
  );
}
