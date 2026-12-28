import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/item/item_sort.dart';
import '../../../../l10n/l10n.dart';
import '../../view_models/all_items_viewmodel.dart';
import '../item_sort_text.dart';

/// A menu of the orders the list can have. Opens below the whole child, where
/// it has more room than below a button.
class SortMenuDesktop extends StatefulWidget {
  const SortMenuDesktop({
    super.key,
    required this.viewModel,
    required this.builder,
  });

  final AllItemsViewModel viewModel;
  final Widget Function(
    BuildContext context,
    ShadContextMenuController controller,
  )
  builder;

  @override
  State<SortMenuDesktop> createState() => _SortMenuDesktopState();
}

class _SortMenuDesktopState extends State<SortMenuDesktop> {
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
    return ShadContextMenu(
      controller: _controller,
      constraints: const BoxConstraints(minWidth: 230),
      anchor: const ShadAnchor(
        childAlignment: Alignment.topLeft,
        overlayAlignment: Alignment.bottomLeft,
        offset: Offset(0, 4),
      ),
      items: [
        for (final sort in ItemSort.values)
          Semantics(
            selected: sort == widget.viewModel.sort,
            child: ShadContextMenuItem(
              height: MediaQuery.textScalerOf(context).scale(32),
              leading: Icon(
                _icon(sort),
                size: 16,
                color: colors.mutedForeground,
              ),
              trailing: sort == widget.viewModel.sort
                  ? const Icon(LucideIcons.check, size: 16)
                  : null,
              onPressed: () => unawaited(widget.viewModel.setSort(sort)),
              child: Text(sort.label(l10n)),
            ),
          ),
      ],
      child: widget.builder(context, _controller),
    );
  }

  static IconData _icon(ItemSort sort) => switch (sort) {
    ItemSort.name => LucideIcons.arrowDownAZ,
    ItemSort.recentlyChanged => LucideIcons.history,
    ItemSort.recentlyAdded => LucideIcons.clock,
    ItemSort.folder => LucideIcons.folder,
  };
}
