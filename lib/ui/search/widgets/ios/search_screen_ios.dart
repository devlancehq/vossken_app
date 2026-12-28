import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../../core/ui/ios/sliver_list_section_ios.dart';
import '../../../core/ui/retry_view.dart';
import '../../../vault/widgets/vault_text.dart';
import '../../view_models/search_viewmodel.dart';
import '../search_message.dart';
import '../search_text.dart';

class SearchScreenIos extends StatefulWidget {
  const SearchScreenIos({super.key, required this.viewModel});

  final SearchViewModel viewModel;

  @override
  State<SearchScreenIos> createState() => _SearchScreenIosState();
}

class _SearchScreenIosState extends State<SearchScreenIos> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = widget.viewModel;
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: CupertinoTheme.of(context).barBackgroundColor,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 0, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: CupertinoSearchTextField(
                        controller: _query,
                        autofocus: true,
                        autocorrect: false,
                        enableIMEPersonalizedLearning: false,
                        placeholder: l10n.searchPlaceholder,
                        onChanged: viewModel.setQuery,
                      ),
                    ),
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.cancelAction),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: ListenableBuilder(
                listenable: Listenable.merge([viewModel, viewModel.search]),
                builder: (context, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (viewModel.folder case final folder?)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: CupertinoSlidingSegmentedControl<bool>(
                          groupValue: viewModel.inFolder,
                          onValueChanged: (value) {
                            if (value != null) viewModel.setInFolder(value);
                          },
                          children: {
                            true: _Segment(l10n.searchInFolder(folder.name)),
                            false: _Segment(l10n.searchAllFolders),
                          },
                        ),
                      ),
                    Expanded(child: _body(context)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = widget.viewModel;
    final text = CupertinoTheme.of(context).textTheme;
    final textStyle = text.subheadline.copyWith(
      color: CupertinoColors.secondaryLabel.resolveFrom(context),
    );
    if (viewModel.search.result case Error(:final error)) {
      return SafeArea(
        child: RetryView(error: error, onRetry: viewModel.search.execute),
      );
    }
    if (viewModel.isBlank) {
      return SearchMessage(
        icon: CupertinoIcons.eye_slash,
        text: '${l10n.searchHint} ${l10n.searchHiddenNote}',
        textStyle: textStyle,
      );
    }
    if (viewModel.searchedQuery.isEmpty) return const SizedBox.shrink();
    if (!viewModel.hasResults) {
      return SearchMessage(
        icon: CupertinoIcons.search,
        title: l10n.searchNoResults(viewModel.searchedQuery),
        titleStyle: text.title3,
        text: '${l10n.searchNoResultsText} ${l10n.searchHiddenNote}',
        textStyle: textStyle,
      );
    }
    return _Results(viewModel: viewModel);
  }
}

class _Segment extends StatelessWidget {
  const _Segment(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
    ),
  );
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
              return IconListTileIos(
                key: ValueKey(folder.id),
                icon: CupertinoIcons.folder,
                title: folder.name,
                subtitle: foundFolderText(l10n, viewModel, folder),
                subtitleLines: 1,
                onTap: () => unawaited(
                  context.push(
                    Routes.folder(folder.id),
                    extra: l10n.searchAction,
                  ),
                ),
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
              return IconListTileIos(
                key: ValueKey(item.id),
                icon: item.icon.ios,
                letters: itemLetters(item.name),
                circled: true,
                title: item.title(l10n),
                match: match,
                subtitle: item.details(l10n),
                subtitleLines: 1,
                folderPath: entry.folderPath,
                onTap: () => unawaited(
                  context.push(
                    Routes.item(item.id),
                    extra: l10n.searchAction,
                  ),
                ),
              );
            },
          ),
        const SliverSafeArea(
          top: false,
          sliver: SliverPadding(padding: EdgeInsets.only(bottom: 16)),
        ),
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
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 28, 4, 14),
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
}
