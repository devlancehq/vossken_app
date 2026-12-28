import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/import_foreign/column_choice.dart';
import '../../../../domain/models/import_foreign/column_kind.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/item_icons.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../import_foreign_text.dart';

/// A column of a CSV file with a menu of what it can become.
class ColumnRowDesktop extends StatefulWidget {
  const ColumnRowDesktop({
    super.key,
    required this.name,
    required this.choice,
    required this.onPicked,
  });

  final String name;
  final ColumnChoice choice;
  final ValueChanged<ColumnKind> onPicked;

  @override
  State<ColumnRowDesktop> createState() => _ColumnRowDesktopState();
}

class _ColumnRowDesktopState extends State<ColumnRowDesktop> {
  static const _gap = 4.0;
  static const _margin = 8.0;

  final _controller = ShadContextMenuController();
  final _scrollController = ScrollController();
  double _maxHeight = double.infinity;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _toggle() {
    if (!_controller.isOpen) {
      final row = context.findRenderObject()! as RenderBox;
      final overlay =
          Overlay.of(context).context.findRenderObject()! as RenderBox;
      final top = row.localToGlobal(Offset.zero, ancestor: overlay).dy;
      final below = overlay.size.height - top - row.size.height;
      // The menu's own padding and border come on top of the list.
      setState(
        () => _maxHeight = math.max(
          0,
          math.max(top, below) - _gap - _margin - 10,
        ),
      );
    }
    _controller.toggle();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    final choice = widget.choice;
    return ShadContextMenu(
      controller: _controller,
      constraints: const BoxConstraints(minWidth: 230),
      // Opens above the row when there is no room below.
      anchor: const ShadAnchorAuto(
        offset: Offset(0, _gap),
        targetAnchor: Alignment.bottomRight,
        followerAnchor: Alignment.bottomLeft,
        fallback: ShadAnchorAuto(
          offset: Offset(0, -_gap),
          targetAnchor: Alignment.topRight,
          followerAnchor: Alignment.topLeft,
        ),
      ),
      items: [
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: _maxHeight),
          child: RawScrollbar(
            controller: _scrollController,
            thumbVisibility: true,
            thickness: 4,
            radius: const Radius.circular(2),
            thumbColor: theme.colorScheme.mutedForeground.withValues(
              alpha: .5,
            ),
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                scrollbars: false,
              ),
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final kind in ColumnKind.values)
                      Semantics(
                        selected: kind == choice.kind,
                        child: ShadContextMenuItem(
                          height: MediaQuery.textScalerOf(context).scale(32),
                          leading: Icon(
                            kind.icon?.desktop ?? LucideIcons.ban,
                            size: 16,
                            color: theme.colorScheme.mutedForeground,
                          ),
                          trailing: kind == choice.kind
                              ? const Icon(LucideIcons.check, size: 16)
                              : null,
                          onPressed: () => widget.onPicked(kind),
                          child: Text(kind.label(l10n)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
      child: GroupedRowDesktop(
        icon: choice.kind.icon?.desktop ?? LucideIcons.ban,
        title: widget.name,
        details: '→ ${choice.label(l10n)}',
        trailing: const Icon(LucideIcons.chevronsUpDown, size: 16),
        onPressed: _toggle,
      ),
    );
  }
}
