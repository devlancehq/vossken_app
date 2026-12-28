import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../view_models/selection.dart';
import '../selection_actions.dart';

/// A row that a click opens. With Command or Shift, a click selects it
/// instead, and a right click shows what can be done with the selection.
class SelectableEntryDesktop extends StatefulWidget {
  const SelectableEntryDesktop({
    super.key,
    required this.id,
    required this.openId,
    required this.selection,
    required this.actions,
    required this.enabled,
    required this.onOpen,
    required this.builder,
  });

  final String id;

  /// The item that is open next to the list.
  final String? openId;
  final Selection selection;
  final SelectionActionsState actions;

  /// False while an item is open for changes.
  final bool enabled;
  final VoidCallback onOpen;
  final Widget Function(
    BuildContext context, {
    required bool checked,
    required VoidCallback onPressed,
  })
  builder;

  @override
  State<SelectableEntryDesktop> createState() =>
      _SelectableEntryDesktopState();
}

class _SelectableEntryDesktopState extends State<SelectableEntryDesktop> {
  final _menu = ShadContextMenuController();
  Offset _menuPosition = Offset.zero;

  @override
  void dispose() {
    _menu.dispose();
    super.dispose();
  }

  void _press() {
    final SelectableEntryDesktop(:id, :openId, :selection, :enabled) = widget;
    final keyboard = HardwareKeyboard.instance;
    final command = defaultTargetPlatform == TargetPlatform.macOS
        ? keyboard.isMetaPressed
        : keyboard.isControlPressed;
    if (enabled && command) {
      selection.toggle(id, openId: openId);
    } else if (enabled && keyboard.isShiftPressed) {
      selection.extendTo(id, openId: openId);
    } else {
      selection.stop();
      widget.onOpen();
    }
  }

  /// The row's button takes the right click for itself, so a gesture detector
  /// around it would never get it.
  void _onPointerDown(PointerDownEvent event) {
    if (event.buttons & kSecondaryButton == 0) return;
    widget.selection.include(widget.id);
    setState(() => _menuPosition = event.position);
    _menu.show();
  }

  @override
  Widget build(BuildContext context) {
    final SelectableEntryDesktop(:id, :selection, :actions) = widget;
    final row = widget.builder(
      context,
      checked: selection.contains(id),
      onPressed: _press,
    );
    if (!widget.enabled) return row;
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final itemHeight = MediaQuery.textScalerOf(context).scale(32);
    return Listener(
      onPointerDown: _onPointerDown,
      child: ShadContextMenu(
        controller: _menu,
        anchor: ShadGlobalAnchor(_menuPosition),
        constraints: const BoxConstraints(minWidth: 220),
        items: [
          ShadContextMenuItem(
            height: itemHeight,
            enabled: selection.canMove,
            leading: Icon(
              LucideIcons.folderInput,
              size: 16,
              color: colors.mutedForeground,
            ),
            onPressed: () => unawaited(actions.moveSelected(selection)),
            child: Text(l10n.selectionMoveActionDesktop(selection.count)),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: ShadSeparator.horizontal(margin: EdgeInsets.zero),
          ),
          ShadContextMenuItem(
            height: itemHeight,
            leading: Icon(
              LucideIcons.trash2,
              size: 16,
              color: colors.destructive,
            ),
            textStyle: theme.textTheme.small.copyWith(
              color: colors.destructive,
            ),
            onPressed: () => unawaited(actions.deleteSelected(selection)),
            child: Text(l10n.selectionDeleteActionDesktop(selection.count)),
          ),
        ],
        child: row,
      ),
    );
  }
}
