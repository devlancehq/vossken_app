import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/folder/folder.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/shortcut_desktop.dart';
import '../folder_deleter.dart';
import 'folder_delete_dialog_desktop.dart';
import 'folder_name_dialog_desktop.dart';

/// Button with a menu of what can be done with the folder.
class FolderMenuDesktop extends StatefulWidget {
  const FolderMenuDesktop({
    super.key,
    required this.folder,
    required this.canChange,
    required this.onMove,
  });

  final Folder folder;

  /// False while an item is open for changes, which may be in the folder.
  final bool canChange;
  final VoidCallback onMove;

  @override
  State<FolderMenuDesktop> createState() => _FolderMenuDesktopState();
}

class _FolderMenuDesktopState extends State<FolderMenuDesktop> {
  final _controller = ShadContextMenuController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final folder = widget.folder;
    final itemHeight = MediaQuery.textScalerOf(context).scale(32);
    return FolderDeleter(
      confirm: showFolderDeleteDialogDesktop,
      onError: showErrorDesktop,
      builder: (context, delete) => ShadContextMenu(
        controller: _controller,
        constraints: const BoxConstraints(minWidth: 220),
        anchor: const ShadAnchor(
          childAlignment: Alignment.topRight,
          overlayAlignment: Alignment.bottomRight,
          offset: Offset(0, 4),
        ),
        items: [
          ShadContextMenuItem(
            height: itemHeight,
            leading: Icon(
              LucideIcons.pencil,
              size: 16,
              color: colors.mutedForeground,
            ),
            trailing: const ShortcutHintDesktop('F2'),
            onPressed: () => unawaited(
              showFolderNameDialogDesktop(context, folder: folder),
            ),
            child: Text(l10n.folderRenameActionDesktop),
          ),
          ShadContextMenuItem(
            height: itemHeight,
            enabled: widget.canChange,
            leading: Icon(
              LucideIcons.folderInput,
              size: 16,
              color: colors.mutedForeground,
            ),
            onPressed: widget.onMove,
            child: Text(l10n.itemMoveActionDesktop),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: ShadSeparator.horizontal(margin: EdgeInsets.zero),
          ),
          ShadContextMenuItem(
            height: itemHeight,
            enabled: widget.canChange,
            leading: Icon(
              LucideIcons.trash2,
              size: 16,
              color: colors.destructive,
            ),
            textStyle: theme.textTheme.small.copyWith(
              color: colors.destructive,
            ),
            onPressed: () => unawaited(delete(folder)),
            child: Text(l10n.folderDeleteActionDesktop),
          ),
        ],
        child: Semantics(
          label: l10n.itemMoreAction,
          child: ShadIconButton.ghost(
            width: 36,
            height: 36,
            foregroundColor: colors.mutedForeground,
            hoverForegroundColor: colors.foreground,
            icon: const Icon(LucideIcons.ellipsis, size: 16),
            onPressed: _controller.toggle,
          ),
        ),
      ),
    );
  }
}
