import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/shortcut_desktop.dart';

/// Button with a menu of what can be added to the vault.
class NewMenuDesktop extends StatefulWidget {
  const NewMenuDesktop({
    super.key,
    this.quiet = false,
    required this.onNewItem,
    required this.onNewFolder,
  });

  /// Leaves the brand colour to another button on the screen.
  final bool quiet;

  /// Null while an item is being added.
  final VoidCallback? onNewItem;
  final VoidCallback onNewFolder;

  @override
  State<NewMenuDesktop> createState() => _NewMenuDesktopState();
}

class _NewMenuDesktopState extends State<NewMenuDesktop> {
  final _controller = ShadContextMenuController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final itemHeight = MediaQuery.textScalerOf(context).scale(32);
    return ShadContextMenu(
      controller: _controller,
      constraints: const BoxConstraints(minWidth: 230),
      anchor: const ShadAnchor(
        childAlignment: Alignment.topRight,
        overlayAlignment: Alignment.bottomRight,
        offset: Offset(0, 4),
      ),
      items: [
        ShadContextMenuItem(
          height: itemHeight,
          leading: const Icon(LucideIcons.filePlus, size: 16),
          trailing: ShortcutHintDesktop(commandShortcutLabel('N')),
          enabled: widget.onNewItem != null,
          onPressed: widget.onNewItem,
          child: Text(l10n.newItemTitle),
        ),
        ShadContextMenuItem(
          height: itemHeight,
          leading: const Icon(LucideIcons.folderPlus, size: 16),
          onPressed: widget.onNewFolder,
          child: Text(l10n.newFolderTitle),
        ),
      ],
      child: ShadButton.raw(
        variant: widget.quiet
            ? ShadButtonVariant.outline
            : ShadButtonVariant.primary,
        // The outline's border adds 1 pixel on each side.
        height:
            MediaQuery.textScalerOf(context).scale(36) -
            (widget.quiet ? 2 : 0),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        leading: const Icon(LucideIcons.plus, size: 16),
        onPressed: _controller.toggle,
        child: Text(l10n.newAction),
      ),
    );
  }
}
