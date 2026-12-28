import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../utils/result.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/ui/retry_view.dart';
import '../../../selection/widgets/desktop/selectable_entry_desktop.dart';
import '../../../selection/widgets/selection_actions.dart';
import '../../../vault/widgets/desktop/entry_row_desktop.dart';
import '../../../vault/widgets/vault_text.dart';
import '../../view_models/all_items_viewmodel.dart';
import '../item_sort_text.dart';
import 'sort_menu_desktop.dart';

/// All items in the list pane of the vault.
class AllItemsPaneDesktop extends StatelessWidget {
  const AllItemsPaneDesktop({
    super.key,
    required this.viewModel,
    required this.actions,
    required this.openItemId,
    required this.onOpenItem,
    required this.onNewItem,
  });

  final AllItemsViewModel viewModel;
  final SelectionActionsState actions;

  /// The item that is marked in the list.
  final String? openItemId;
  final void Function(String id) onOpenItem;

  /// Null while an item is open for changes.
  final VoidCallback? onNewItem;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      viewModel,
      viewModel.load,
      viewModel.selection,
    ]),
    builder: (context, _) {
      if (viewModel.load.result case Error(:final error)) {
        return RetryView(error: error, onRetry: viewModel.load.execute);
      }
      if (!viewModel.loaded) return const SizedBox.expand();
      return _content(context);
    },
  );

  Widget _content(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    final entries = viewModel.entries;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              SortMenuDesktop(
                viewModel: viewModel,
                builder: (context, menu) => Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: Semantics(
                        container: true,
                        header: true,
                        child: Text(
                          l10n.allItemsTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.h3.copyWith(
                            color: theme.colorScheme.foreground,
                          ),
                        ),
                      ),
                    ),
                    if (entries.isNotEmpty)
                      Semantics(
                        container: true,
                        label: l10n.sortAction,
                        child: ShadIconButton.ghost(
                          width: 36,
                          height: 36,
                          foregroundColor: theme.colorScheme.mutedForeground,
                          hoverForegroundColor: theme.colorScheme.foreground,
                          icon: const Icon(LucideIcons.arrowUpDown, size: 16),
                          onPressed: menu.toggle,
                        ),
                      ),
                    ShadButton.raw(
                      variant: onNewItem == null
                          ? ShadButtonVariant.outline
                          : ShadButtonVariant.primary,
                      // The outline's border adds 1 pixel on each side.
                      height:
                          MediaQuery.textScalerOf(context).scale(36) -
                          (onNewItem == null ? 2 : 0),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      leading: const Icon(LucideIcons.plus, size: 16),
                      enabled: onNewItem != null,
                      onPressed: () {
                        menu.hide();
                        onNewItem?.call();
                      },
                      child: Text(l10n.newItemTitle),
                    ),
                  ],
                ),
              ),
              Text(
                entries.isEmpty
                    ? l10n.vaultNoItems
                    : '${l10n.allItemsCount(entries.length)} · '
                          '${viewModel.sort.label(l10n)}',
                style: DesktopTheme.captionStyle(context),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            // Another order starts at the top.
            key: ValueKey(viewModel.sort),
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              final item = entry.item;
              return SelectableEntryDesktop(
                key: ValueKey(item.id),
                id: item.id,
                openId: openItemId,
                selection: viewModel.selection,
                actions: actions,
                enabled: onNewItem != null,
                onOpen: () => onOpenItem(item.id),
                builder: (context, {required checked, required onPressed}) =>
                    EntryRowDesktop(
                      icon: item.icon.desktop,
                      letters: itemLetters(item.name),
                      title: item.title(l10n),
                      subtitle: item.details(l10n),
                      folderPath: entry.folderPath,
                      selected:
                          item.id == openItemId &&
                          !viewModel.selection.isActive,
                      checked: checked,
                      onPressed: onPressed,
                    ),
              );
            },
          ),
        ),
      ],
    );
  }
}
