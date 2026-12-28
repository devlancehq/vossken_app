import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/retry_view.dart';
import '../../../vault/widgets/android/entry_list_android.dart';
import '../../../vault/widgets/vault_text.dart';
import '../../view_models/search_viewmodel.dart';
import '../search_message.dart';
import '../search_text.dart';

class SearchScreenAndroid extends StatefulWidget {
  const SearchScreenAndroid({super.key, required this.viewModel});

  final SearchViewModel viewModel;

  @override
  State<SearchScreenAndroid> createState() => _SearchScreenAndroidState();
}

class _SearchScreenAndroidState extends State<SearchScreenAndroid> {
  final _query = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _clear() {
    _query.clear();
    widget.viewModel.setQuery('');
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final viewModel = widget.viewModel;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 0,
        backgroundColor: colors.surfaceContainerHigh,
        scrolledUnderElevation: 0,
        actionsPadding: const EdgeInsetsDirectional.only(end: 4),
        title: TextField(
          controller: _query,
          focusNode: _focus,
          autofocus: true,
          autocorrect: false,
          enableSuggestions: false,
          enableIMEPersonalizedLearning: false,
          textInputAction: TextInputAction.search,
          style: theme.textTheme.bodyLarge,
          decoration: InputDecoration(
            isCollapsed: true,
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            hintText: l10n.searchPlaceholder,
            hintMaxLines: 1,
            hintStyle: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          onChanged: viewModel.setQuery,
        ),
        actions: [
          ValueListenableBuilder(
            valueListenable: _query,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    onPressed: _clear,
                    tooltip: l10n.searchClearAction,
                    icon: const Icon(Icons.close),
                  ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([viewModel, viewModel.search]),
        builder: (context, _) {
          final folder = viewModel.folder;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (folder != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.searchInFolder(folder.name)),
                        selected: viewModel.inFolder,
                        onSelected: (_) => viewModel.setInFolder(true),
                      ),
                      ChoiceChip(
                        label: Text(l10n.searchAllFolders),
                        selected: !viewModel.inFolder,
                        onSelected: (_) => viewModel.setInFolder(false),
                      ),
                    ],
                  ),
                ),
              Expanded(child: _body(context)),
            ],
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final viewModel = widget.viewModel;
    final textStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    if (viewModel.search.result case Error(:final error)) {
      return RetryView(error: error, onRetry: viewModel.search.execute);
    }
    if (viewModel.isBlank) {
      return SearchMessage(
        icon: Icons.visibility_off_outlined,
        text: '${l10n.searchHint} ${l10n.searchHiddenNote}',
        textStyle: textStyle,
      );
    }
    if (viewModel.searchedQuery.isEmpty) return const SizedBox.shrink();
    if (!viewModel.hasResults) {
      return SearchMessage(
        icon: Icons.search_off,
        title: l10n.searchNoResults(viewModel.searchedQuery),
        titleStyle: theme.textTheme.titleMedium,
        text: '${l10n.searchNoResultsText} ${l10n.searchHiddenNote}',
        textStyle: textStyle,
      );
    }
    return _Results(viewModel: viewModel);
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.viewModel});

  final SearchViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final folders = viewModel.folders;
    final items = viewModel.items;
    return CustomScrollView(
      // Other results start at the top.
      key: ValueKey((viewModel.searchedQuery, viewModel.inFolder)),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (folders.isNotEmpty)
          _section(
            title: '${l10n.vaultFolders} · ${folders.length}',
            itemCount: folders.length,
            itemBuilder: (context, index) {
              final folder = folders[index];
              return EntryRowAndroid(
                key: ValueKey(folder.id),
                icon: const GroupedListIcon(Icons.folder),
                title: folder.name,
                subtitle: foundFolderText(l10n, viewModel, folder),
                onTap: () => unawaited(context.push(Routes.folder(folder.id))),
              );
            },
          ),
        if (items.isNotEmpty)
          _section(
            title: '${l10n.vaultItems} · ${items.length}',
            itemCount: items.length,
            itemBuilder: (context, index) {
              final (:entry, :match) = items[index];
              final item = entry.item;
              return EntryRowAndroid(
                key: ValueKey(item.id),
                icon: GroupedListIcon(
                  item.icon.android,
                  letters: itemLetters(item.name),
                ),
                title: item.title(l10n),
                match: match,
                subtitle: item.details(l10n),
                folderPath: entry.folderPath,
                onTap: () => unawaited(context.push(Routes.item(item.id))),
              );
            },
          ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 16)),
      ],
    );
  }

  Widget _section({
    required String title,
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
  }) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    sliver: SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: GroupedListHeader(title)),
        SliverGroupedList(itemCount: itemCount, itemBuilder: itemBuilder),
      ],
    ),
  );
}
