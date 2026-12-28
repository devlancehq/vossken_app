import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/folder/folder.dart';
import '../../../../l10n/l10n.dart';
import '../../../../utils/result.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/command_listener.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/bottom_bar_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../../core/ui/ios/sliver_list_section_ios.dart';
import '../../../core/ui/retry_view.dart';
import '../../../search/widgets/search_message.dart';
import '../../../vault/widgets/vault_text.dart';
import '../../view_models/move_viewmodel.dart';
import '../selection_text.dart';
import 'selection_bars_ios.dart';

class MoveScreenIos extends StatefulWidget {
  const MoveScreenIos({super.key, required this.viewModel});

  final MoveViewModel viewModel;

  @override
  State<MoveScreenIos> createState() => _MoveScreenIosState();
}

class _MoveScreenIosState extends State<MoveScreenIos> {
  final _query = TextEditingController();
  final _focus = FocusNode();

  MoveViewModel get _viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void dispose() {
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onFocus() => setState(() {});

  bool get _searching => _focus.hasFocus || _viewModel.query.isNotEmpty;

  void _endSearch() {
    _query.clear();
    _focus.unfocus();
    _viewModel.setQuery('');
  }

  void _openResult(Folder folder) {
    _endSearch();
    _viewModel.open(folder.id);
  }

  @override
  Widget build(BuildContext context) => CommandListener(
    command: _viewModel.move,
    onOk: (context, outcome) => Navigator.of(context).pop(outcome),
    onError: (context, error) => unawaited(showErrorIos(context, error)),
    child: ListenableBuilder(
      listenable: Listenable.merge([
        _viewModel,
        _viewModel.load,
        _viewModel.move,
      ]),
      builder: (context, _) => _page(context),
    ),
  );

  Widget _page(BuildContext context) {
    final l10n = context.l10n;
    final error = switch (_viewModel.load.result) {
      Error(:final error) => error,
      _ => null,
    };
    final showsContent = error == null && _viewModel.loaded;
    final parents = _viewModel.parents;
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        transitionBetweenRoutes: false,
        automaticallyImplyLeading: false,
        padding: EdgeInsetsDirectional.zero,
        leading: _viewModel.folder == null
            ? null
            : CupertinoNavigationBarBackButton(
                previousPageTitle: parents.isEmpty
                    ? l10n.vaultTitle
                    : parents.last.name,
                onPressed: () {
                  _endSearch();
                  _viewModel.openParent();
                },
              ),
        middle: Text(
          _viewModel.title(l10n),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        // Next to the search field there is another one.
        trailing: showsContent && _searching
            ? null
            : TextBarButtonIos(
                label: l10n.cancelAction,
                onPressed: () => Navigator.of(context).pop(),
              ),
      ),
      child: error != null
          ? SafeArea(
              child: RetryView(error: error, onRetry: _viewModel.load.execute),
            )
          : showsContent
          ? _content(context)
          : const SizedBox.expand(),
    );
  }

  Widget _content(BuildContext context) {
    final l10n = context.l10n;
    final searching = _searching;
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!searching) _Title(viewModel: _viewModel),
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              16,
              12,
              searching ? 0 : 16,
              4,
            ),
            child: Row(
              children: [
                Expanded(
                  child: CupertinoSearchTextField(
                    // Stays the same field when the title goes away.
                    key: const ValueKey('search'),
                    controller: _query,
                    focusNode: _focus,
                    autocorrect: false,
                    enableIMEPersonalizedLearning: false,
                    placeholder: l10n.moveSearchPlaceholder,
                    onChanged: _viewModel.setQuery,
                  ),
                ),
                if (searching)
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    onPressed: _endSearch,
                    child: Text(l10n.cancelAction),
                  ),
              ],
            ),
          ),
          Expanded(
            child: searching
                ? _results(context)
                : _Folder(viewModel: _viewModel),
          ),
          if (!searching) _MoveBar(viewModel: _viewModel),
        ],
      ),
    );
  }

  Widget _results(BuildContext context) {
    final l10n = context.l10n;
    if (_viewModel.query.isEmpty) return const SizedBox.expand();
    final results = _viewModel.results;
    if (results.isEmpty) {
      return SearchMessage(
        icon: CupertinoIcons.search,
        text: l10n.searchNoResults(_viewModel.query),
        textStyle: CupertinoTheme.of(context).textTheme.subheadline.copyWith(
          color: CupertinoColors.secondaryLabel.resolveFrom(context),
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
            return IconListTileIos(
              key: ValueKey(folder.id),
              icon: CupertinoIcons.folder,
              title: folder.name,
              subtitle: path.isEmpty ? l10n.vaultTitle : path.join(' › '),
              subtitleLines: 1,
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
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 14),
          child: Semantics(
            header: true,
            child: SectionCaptionIos(title.toUpperCase()),
          ),
        ),
      ),
      SliverListSectionIos(itemCount: itemCount, itemBuilder: itemBuilder),
    ],
  ),
);

class _Title extends StatelessWidget {
  const _Title({required this.viewModel});

  final MoveViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final text = CupertinoTheme.of(context).textTheme;
    final folder = viewModel.folder;
    final parentPath = folder == null
        ? const <String>[]
        : viewModel.parentPathOf(folder);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              folder?.name ?? context.l10n.vaultTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.navLargeTitleTextStyle,
            ),
          ),
          if (parentPath.isNotEmpty)
            Text(
              parentPath.join(' › '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.subheadline.copyWith(
                color: IosTheme.supportingText.resolveFrom(context),
              ),
            ),
        ],
      ),
    );
  }
}

/// What is in the open folder. Only the folders can be opened.
class _Folder extends StatelessWidget {
  const _Folder({required this.viewModel});

  final MoveViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final folder = viewModel.folder;
    final folders = viewModel.folders;
    final items = viewModel.items;
    if (folders.isEmpty && items.isEmpty) {
      return Center(
        child: Text(
          l10n.folderEmptyTitle,
          textAlign: TextAlign.center,
          style: CupertinoTheme.of(context).textTheme.subheadline.copyWith(
            color: CupertinoColors.secondaryLabel.resolveFrom(context),
          ),
        ),
      );
    }
    return CustomScrollView(
      // Another folder starts at the top.
      key: ValueKey(folder?.id),
      slivers: [
        if (folders.isNotEmpty)
          _section(
            title: l10n.vaultFolders,
            itemCount: folders.length,
            itemBuilder: (context, index) {
              final folder = folders[index];
              final isSelected = viewModel.isSelected(folder.id);
              return IconListTileIos(
                key: ValueKey(folder.id),
                icon: CupertinoIcons.folder,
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
                faded: isSelected,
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
              return IconListTileIos(
                key: ValueKey(item.id),
                icon: item.icon.ios,
                letters: itemLetters(item.name),
                circled: true,
                title: item.title(l10n),
                subtitle: item.details(l10n),
                subtitleLines: 1,
                faded: true,
              );
            },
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
    final l10n = context.l10n;
    final problem = viewModel.problemText(l10n);
    return BottomBarIos(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (problem != null)
            Text(
              problem,
              textAlign: TextAlign.center,
              style: CupertinoTheme.of(context).textTheme.footnote.copyWith(
                color: IosTheme.supportingText.resolveFrom(context),
              ),
            ),
          ActionButtonIos(
            label: l10n.moveHereAction,
            onPressed: viewModel.canMove
                ? () => unawaited(viewModel.move.execute())
                : null,
          ),
        ],
      ),
    );
  }
}
