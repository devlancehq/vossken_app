import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/folder/folder.dart';
import '../../../../l10n/l10n.dart';
import '../../../../utils/result.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/themes/android_theme.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/command_listener.dart';
import '../../../core/ui/retry_view.dart';
import '../../../search/widgets/search_message.dart';
import '../../../vault/widgets/android/entry_list_android.dart';
import '../../../vault/widgets/vault_text.dart';
import '../../view_models/move_viewmodel.dart';
import '../selection_text.dart';

class MoveScreenAndroid extends StatefulWidget {
  const MoveScreenAndroid({super.key, required this.viewModel});

  final MoveViewModel viewModel;

  @override
  State<MoveScreenAndroid> createState() => _MoveScreenAndroidState();
}

class _MoveScreenAndroidState extends State<MoveScreenAndroid> {
  final _query = TextEditingController();
  bool _searching = false;

  MoveViewModel get _viewModel => widget.viewModel;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _setSearching(bool searching) {
    _query.clear();
    _viewModel.setQuery('');
    setState(() => _searching = searching);
  }

  void _openResult(Folder folder) {
    _query.clear();
    setState(() => _searching = false);
    _viewModel.open(folder.id);
  }

  void _back() => _searching ? _setSearching(false) : _viewModel.openParent();

  @override
  Widget build(BuildContext context) => CommandListener(
    command: _viewModel.move,
    onOk: (context, outcome) => Navigator.of(context).pop(outcome),
    onError: showErrorAndroid,
    child: ListenableBuilder(
      listenable: Listenable.merge([
        _viewModel,
        _viewModel.load,
        _viewModel.move,
      ]),
      builder: (context, _) => PopScope(
        canPop: !_searching && _viewModel.folder == null,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _back();
        },
        child: _searching ? _search(context) : _picker(context),
      ),
    ),
  );

  Widget _picker(BuildContext context) {
    final l10n = context.l10n;
    final error = switch (_viewModel.load.result) {
      Error(:final error) => error,
      _ => null,
    };
    final showsContent = error == null && _viewModel.loaded;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: _viewModel.folder == null
            ? null
            : BackButton(onPressed: _viewModel.openParent),
        title: Text(_viewModel.title(l10n)),
        actionsPadding: const EdgeInsetsDirectional.only(end: 4),
        actions: [
          if (showsContent)
            IconButton(
              onPressed: () => _setSearching(true),
              tooltip: l10n.moveSearchPlaceholder,
              icon: const Icon(Icons.search),
            ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            tooltip: l10n.cancelAction,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      body: error != null
          ? RetryView(error: error, onRetry: _viewModel.load.execute)
          : showsContent
          ? _Folder(viewModel: _viewModel)
          : null,
      bottomNavigationBar: showsContent
          ? _MoveBar(viewModel: _viewModel)
          : null,
    );
  }

  Widget _search(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 0,
        backgroundColor: colors.surfaceContainerHigh,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        leading: BackButton(onPressed: _back),
        actionsPadding: const EdgeInsetsDirectional.only(end: 4),
        title: TextField(
          controller: _query,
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
            hintText: l10n.moveSearchPlaceholder,
            hintMaxLines: 1,
            hintStyle: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          onChanged: _viewModel.setQuery,
        ),
        actions: [
          if (_viewModel.query.isNotEmpty)
            IconButton(
              onPressed: () {
                _query.clear();
                _viewModel.setQuery('');
              },
              tooltip: l10n.searchClearAction,
              icon: const Icon(Icons.close),
            ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: _viewModel.query.isEmpty ? null : _results(context),
    );
  }

  Widget _results(BuildContext context) {
    final l10n = context.l10n;
    final results = _viewModel.results;
    if (results.isEmpty) {
      final theme = Theme.of(context);
      return SearchMessage(
        icon: Icons.search_off,
        text: l10n.searchNoResults(_viewModel.query),
        textStyle: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }
    return CustomScrollView(
      key: ValueKey(_viewModel.query),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        _section(
          title: '${l10n.vaultFolders} · ${results.length}',
          itemCount: results.length,
          itemBuilder: (context, index) {
            final folder = results[index];
            final path = _viewModel.parentPathOf(folder);
            return EntryRowAndroid(
              key: ValueKey(folder.id),
              icon: const GroupedListIcon(Icons.folder),
              title: folder.name,
              subtitle: path.isEmpty ? l10n.vaultTitle : path.join(' › '),
              onTap: () => _openResult(folder),
            );
          },
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 16)),
      ],
    );
  }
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

/// What is in the open folder. Only the folders can be opened.
class _Folder extends StatelessWidget {
  const _Folder({required this.viewModel});

  final MoveViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final folder = viewModel.folder;
    final folders = viewModel.folders;
    final items = viewModel.items;
    final parentPath = folder == null
        ? const <String>[]
        : viewModel.parentPathOf(folder);
    return CustomScrollView(
      // Another folder starts at the top.
      key: ValueKey(folder?.id),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    folder?.name ?? l10n.vaultTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                if (parentPath.isNotEmpty)
                  Text(
                    parentPath.join(' › '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (folders.isNotEmpty)
          _section(
            title: l10n.vaultFolders,
            itemCount: folders.length,
            itemBuilder: (context, index) {
              final folder = folders[index];
              final isSelected = viewModel.isSelected(folder.id);
              return EntryRowAndroid(
                key: ValueKey(folder.id),
                icon: const GroupedListIcon(Icons.folder),
                title: folder.name,
                subtitle: isSelected
                    ? l10n.moveSelected
                    : viewModel.isCurrent(folder.id)
                    ? l10n.moveCurrentLocation
                    : contentsText(
                        l10n,
                        folders: viewModel.subfolderCount(folder.id),
                        items: folder.items,
                      ),
                onTap: isSelected ? null : () => viewModel.open(folder.id),
              );
            },
          ),
        if (items.isNotEmpty)
          _section(
            title: folder == null ? l10n.vaultNotInFolder : l10n.vaultItems,
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return EntryRowAndroid(
                key: ValueKey(item.id),
                icon: GroupedListIcon(
                  item.icon.android,
                  letters: itemLetters(item.name),
                ),
                title: item.title(l10n),
                subtitle: item.details(l10n),
                onTap: null,
              );
            },
          ),
        if (folders.isEmpty && items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.folderEmptyTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 16)),
      ],
    );
  }
}

class _MoveBar extends StatelessWidget {
  const _MoveBar({required this.viewModel});

  final MoveViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final problem = viewModel.problemText(l10n);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            if (problem != null)
              Text(
                problem,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            FilledButton(
              style: AndroidTheme.largeButton(context),
              onPressed: viewModel.canMove ? viewModel.move.execute : null,
              child: Text(l10n.moveHereAction),
            ),
          ],
        ),
      ),
    );
  }
}
