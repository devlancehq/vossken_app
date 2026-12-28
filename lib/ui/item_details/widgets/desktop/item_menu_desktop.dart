import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/shortcut_desktop.dart';
import '../item_details_view.dart';

/// Button with a menu of what can be done with the item.
class ItemMenuDesktop extends StatefulWidget {
  const ItemMenuDesktop({super.key, required this.view, required this.onMove});

  final ItemDetailsViewState view;
  final VoidCallback onMove;

  @override
  State<ItemMenuDesktop> createState() => _ItemMenuDesktopState();
}

class _ItemMenuDesktopState extends State<ItemMenuDesktop> {
  final _controller = ShadContextMenuController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final l10n = context.l10n;
    final view = widget.view;
    final itemHeight = MediaQuery.textScalerOf(context).scale(32);
    return ShadContextMenu(
      controller: _controller,
      constraints: const BoxConstraints(minWidth: 220),
      anchor: const ShadAnchor(
        childAlignment: Alignment.topRight,
        overlayAlignment: Alignment.bottomRight,
        offset: Offset(0, 4),
      ),
      items: [
        if (view.canChange) ...[
          ShadContextMenuItem(
            height: itemHeight,
            leading: Icon(
              LucideIcons.folderInput,
              size: 16,
              color: colors.mutedForeground,
            ),
            onPressed: widget.onMove,
            child: Text(l10n.itemMoveActionDesktop),
          ),
          ShadContextMenuItem(
            height: itemHeight,
            leading: Icon(
              LucideIcons.copy,
              size: 16,
              color: colors.mutedForeground,
            ),
            trailing: ShortcutHintDesktop(commandShortcutLabel('D')),
            onPressed: view.duplicate,
            child: Text(l10n.itemDuplicateAction),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: ShadSeparator.horizontal(margin: EdgeInsets.zero),
          ),
        ],
        ShadContextMenuItem(
          height: itemHeight,
          leading: Icon(
            LucideIcons.trash2,
            size: 16,
            color: colors.destructive,
          ),
          trailing: const ShortcutHintDesktop('⌫'),
          textStyle: ShadTheme.of(
            context,
          ).textTheme.small.copyWith(color: colors.destructive),
          onPressed: view.delete,
          child: Text(l10n.itemDeleteActionDesktop),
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
    );
  }
}
