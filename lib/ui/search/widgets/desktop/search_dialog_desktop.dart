import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/item/all_items_entry.dart';
import '../../../../l10n/l10n.dart';
import '../../../../utils/result.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/ui/desktop/shortcut_desktop.dart';
import '../../../core/ui/retry_view.dart';
import '../../../vault/widgets/desktop/entry_row_desktop.dart';
import '../../../vault/widgets/vault_text.dart';
import '../../view_models/search_viewmodel.dart';
import '../search_text.dart';

/// Searches the whole vault. Closes when a result is opened.
Future<void> showSearchDialogDesktop(
  BuildContext context, {
  required ValueChanged<String> onOpenFolder,
  required ValueChanged<AllItemsEntry> onOpenItem,
}) {
  return showShadDialog<void>(
    context: context,
    barrierColor: const Color(0x80000000),
    barrierLabel: context.l10n.cancelAction,
    builder: (context) => ChangeNotifierProvider(
      create: (context) => SearchViewModel(
        itemRepository: context.read(),
        folderRepository: context.read(),
        autoLockRepository: context.read(),
      ),
      builder: (context, _) => SearchDialogDesktop(
        viewModel: context.read(),
        onOpenFolder: onOpenFolder,
        onOpenItem: onOpenItem,
      ),
    ),
  );
}

class SearchDialogDesktop extends StatefulWidget {
  const SearchDialogDesktop({
    super.key,
    required this.viewModel,
    required this.onOpenFolder,
    required this.onOpenItem,
  });

  final SearchViewModel viewModel;
  final ValueChanged<String> onOpenFolder;
  final ValueChanged<AllItemsEntry> onOpenItem;

  @override
  State<SearchDialogDesktop> createState() => _SearchDialogDesktopState();
}

class _SearchDialogDesktopState extends State<SearchDialogDesktop> {
  /// The result that Enter opens, folders first.
  int _selected = 0;

  SearchViewModel get _viewModel => widget.viewModel;
  int get _count => _viewModel.folders.length + _viewModel.items.length;

  void _setQuery(String query) {
    _selected = 0;
    _viewModel.setQuery(query);
  }

  void _select(int index) {
    if (_viewModel.isBlank || index < 0 || index >= _count) return;
    setState(() => _selected = index);
  }

  void _open(int index) {
    if (_viewModel.isBlank || index >= _count) return;
    final folders = _viewModel.folders;
    Navigator.of(context).pop();
    if (index < folders.length) {
      widget.onOpenFolder(folders[index].id);
    } else {
      widget.onOpenItem(_viewModel.items[index - folders.length].entry);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return DefaultTextStyle(
      style: theme.textTheme.small.copyWith(color: colors.foreground),
      child: SafeArea(
        minimum: const EdgeInsets.all(24),
        child: Align(
          alignment: const Alignment(0, -0.5),
          // Keeps the field in place while the results change.
          child: SizedBox(
            height: 475,
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 620),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: colors.card,
                  border: Border.all(color: colors.border),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: ShadShadows.lg,
                ),
                child: ListenableBuilder(
                  listenable: Listenable.merge([
                    _viewModel,
                    _viewModel.search,
                  ]),
                  builder: (context, _) => CallbackShortcuts(
                    bindings: {
                      const SingleActivator(
                        LogicalKeyboardKey.arrowDown,
                      ): () =>
                          _select(_selected + 1),
                      const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                          _select(_selected - 1),
                    },
                    child: _content(context),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final body = _body(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: ShadInput(
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            placeholder: Text(l10n.searchPlaceholder),
            decoration: const ShadDecoration(
              border: ShadBorder.none,
              focusedBorder: ShadBorder.none,
            ),
            style: theme.textTheme.small.copyWith(
              fontSize: 16,
              height: 24 / 16,
              fontWeight: FontWeight.w400,
              color: colors.foreground,
            ),
            placeholderStyle: theme.textTheme.muted.copyWith(
              fontSize: 16,
              height: 24 / 16,
            ),
            leading: Padding(
              padding: const EdgeInsetsDirectional.only(end: 4),
              child: Icon(
                LucideIcons.search,
                size: 20,
                color: colors.mutedForeground,
              ),
            ),
            trailing: const KeyDesktop('esc'),
            onChanged: _setQuery,
            onEditingComplete: () => _open(_selected),
          ),
        ),
        if (body != null) ...[
          Container(height: 1, color: colors.border),
          Flexible(child: body),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: colors.background,
            border: Border(top: BorderSide(color: colors.border)),
          ),
          child: Row(
            spacing: 6,
            children: [
              Icon(
                LucideIcons.eyeOff,
                size: 14,
                color: colors.mutedForeground,
              ),
              Expanded(
                child: Text(
                  l10n.searchHiddenNote,
                  style: DesktopTheme.captionStyle(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Null when there is nothing to show yet.
  Widget? _body(BuildContext context) {
    if (_viewModel.search.result case Error(:final error)) {
      return RetryView(error: error, onRetry: _viewModel.search.execute);
    }
    if (_viewModel.isBlank || _viewModel.searchedQuery.isEmpty) return null;
    if (!_viewModel.hasResults) return _NoResults(_viewModel.searchedQuery);

    final l10n = context.l10n;
    final folders = _viewModel.folders;
    final items = _viewModel.items;
    // A change in the vault can leave fewer results.
    final selected = _selected.clamp(0, _count - 1);
    return CustomScrollView(
      // Other results start at the top.
      key: ValueKey(_viewModel.searchedQuery),
      shrinkWrap: true,
      slivers: [
        if (folders.isNotEmpty)
          _section(
            title: '${l10n.vaultFolders} · ${folders.length}',
            itemCount: folders.length,
            itemBuilder: (context, index) {
              final folder = folders[index];
              return _VisibleWhenSelected(
                key: ValueKey(folder.id),
                selected: index == selected,
                child: EntryRowDesktop(
                  icon: LucideIcons.folder,
                  title: folder.name,
                  subtitle: foundFolderText(l10n, _viewModel, folder),
                  selected: index == selected,
                  trailing: index == selected ? const _EnterKey() : null,
                  onPressed: () => _open(index),
                ),
              );
            },
          ),
        if (items.isNotEmpty)
          _section(
            title: '${l10n.vaultItems} · ${items.length}',
            itemCount: items.length,
            itemBuilder: (context, itemIndex) {
              final index = folders.length + itemIndex;
              final (:entry, :match) = items[itemIndex];
              final item = entry.item;
              return _VisibleWhenSelected(
                key: ValueKey(item.id),
                selected: index == selected,
                child: EntryRowDesktop(
                  icon: item.icon.desktop,
                  letters: itemLetters(item.name),
                  title: item.title(l10n),
                  match: match,
                  subtitle: entry.folderPath.isEmpty
                      ? l10n.itemNoFolder
                      : entry.folderPath.join(' › '),
                  selected: index == selected,
                  trailing: index == selected ? const _EnterKey() : null,
                  onPressed: () => _open(index),
                ),
              );
            },
          ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 6)),
      ],
    );
  }

  Widget _section({
    required String title,
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
  }) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    sliver: SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 14, 10, 6),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: DesktopTheme.captionStyle(
                  context,
                ).copyWith(fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ),
        SliverList.builder(itemCount: itemCount, itemBuilder: itemBuilder),
      ],
    ),
  );
}

class _EnterKey extends StatelessWidget {
  const _EnterKey();

  @override
  Widget build(BuildContext context) => const KeyDesktop.icon(
    LucideIcons.cornerDownLeft,
  );
}

/// Scrolls to its child when it gets selected.
class _VisibleWhenSelected extends StatefulWidget {
  const _VisibleWhenSelected({
    super.key,
    required this.selected,
    required this.child,
  });

  final bool selected;
  final Widget child;

  @override
  State<_VisibleWhenSelected> createState() => _VisibleWhenSelectedState();
}

class _VisibleWhenSelectedState extends State<_VisibleWhenSelected> {
  @override
  void didUpdateWidget(_VisibleWhenSelected oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.selected || oldWidget.selected) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final policy in const [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        Scrollable.ensureVisible(context, alignmentPolicy: policy);
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _NoResults extends StatelessWidget {
  const _NoResults(this.query);

  final String query;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.muted,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              LucideIcons.searchX,
              size: 20,
              color: colors.foreground,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.searchNoResults(query),
            style: theme.textTheme.large.copyWith(
              fontSize: 16,
              height: 24 / 16,
              color: colors.foreground,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.searchNoResultsText,
            style: theme.textTheme.muted,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
