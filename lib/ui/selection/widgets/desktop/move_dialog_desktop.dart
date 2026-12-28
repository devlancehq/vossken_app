import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/folder/folder.dart';
import '../../../../l10n/l10n.dart';
import '../../../../utils/result.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/ui/command_listener.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/retry_view.dart';
import '../../../vault/widgets/desktop/entry_row_desktop.dart';
import '../../../vault/widgets/vault_text.dart';
import '../../view_models/move_viewmodel.dart';
import '../selection_text.dart';

/// Lets the user pick a folder and moves [ids] there. Null if they cancel.
Future<MoveOutcome?> showMoveDialogDesktop(
  BuildContext context,
  List<String> ids,
) {
  return showShadDialog<MoveOutcome>(
    context: context,
    barrierColor: const Color(0x80000000),
    barrierLabel: context.l10n.cancelAction,
    builder: (context) => ChangeNotifierProvider(
      create: (context) => MoveViewModel(
        ids: ids,
        itemRepository: context.read(),
        folderRepository: context.read(),
        autoLockRepository: context.read(),
      ),
      builder: (context, _) => MoveDialogDesktop(viewModel: context.read()),
    ),
  );
}

class MoveDialogDesktop extends StatefulWidget {
  const MoveDialogDesktop({super.key, required this.viewModel});

  final MoveViewModel viewModel;

  @override
  State<MoveDialogDesktop> createState() => _MoveDialogDesktopState();
}

class _MoveDialogDesktopState extends State<MoveDialogDesktop> {
  static const _listHeight = 380.0;
  static const _minListHeight = 160.0;

  /// Everything around the list at the normal text size.
  static const _otherHeight = 310.0;

  final _query = TextEditingController();

  MoveViewModel get _viewModel => widget.viewModel;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _open(String? id) {
    _query.clear();
    _viewModel.open(id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    return CommandListener(
      command: _viewModel.move,
      onOk: (context, outcome) => Navigator.of(context).pop(outcome),
      onError: showErrorDesktop,
      child: DefaultTextStyle(
        style: theme.textTheme.small.copyWith(color: colors.foreground),
        child: SafeArea(
          minimum: const EdgeInsets.all(24),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: colors.card,
                border: Border.all(color: colors.border),
                borderRadius: BorderRadius.circular(8),
                boxShadow: ShadShadows.lg,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ListenableBuilder(
                    listenable: Listenable.merge([
                      _viewModel,
                      _viewModel.load,
                      _viewModel.move,
                    ]),
                    builder: (context, _) =>
                        _content(context, constraints.maxHeight),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, double maxHeight) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final searching = _viewModel.query.isNotEmpty;
    final scaler = MediaQuery.textScalerOf(context);
    final listHeight = math.max(
      _minListHeight,
      math.min(_listHeight, maxHeight - scaler.scale(_otherHeight)),
    );
    final error = switch (_viewModel.load.result) {
      Error(:final error) => error,
      _ => null,
    };
    final problem = searching ? null : _viewModel.problemText(l10n);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Semantics(
          header: true,
          child: Text(
            _viewModel.title(l10n),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.large.copyWith(color: colors.foreground),
          ),
        ),
        SizedBox(
          height: math.max(36, scaler.scale(28)),
          child: searching
              ? Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l10n.moveSearchResults,
                    style: theme.textTheme.muted,
                  ),
                )
              : _Path(viewModel: _viewModel, onOpen: _open),
        ),
        ShadInput(
          controller: _query,
          autofocus: true,
          autocorrect: false,
          enableSuggestions: false,
          placeholder: Text(l10n.moveSearchPlaceholder),
          leading: Icon(
            LucideIcons.search,
            size: 16,
            color: colors.mutedForeground,
          ),
          trailing: searching
              ? Semantics(
                  label: l10n.searchClearAction,
                  child: ShadIconButton.ghost(
                    width: 20,
                    height: 20,
                    padding: EdgeInsets.zero,
                    foregroundColor: colors.mutedForeground,
                    icon: const Icon(LucideIcons.x, size: 16),
                    onPressed: () {
                      _query.clear();
                      _viewModel.setQuery('');
                    },
                  ),
                )
              : null,
          onChanged: _viewModel.setQuery,
        ),
        Container(
          height: listHeight,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            border: Border.all(color: colors.border),
            borderRadius: BorderRadius.circular(6),
          ),
          child: error != null
              ? RetryView(error: error, onRetry: _viewModel.load.execute)
              : !_viewModel.loaded
              ? null
              : searching
              ? _results(context)
              : _folder(context),
        ),
        OverflowBar(
          alignment: MainAxisAlignment.end,
          overflowAlignment: OverflowBarAlignment.end,
          spacing: 8,
          overflowSpacing: 8,
          children: [
            if (problem != null)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: Text(problem, style: theme.textTheme.muted),
              ),
            ShadButton.outline(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancelAction),
            ),
            if (!searching)
              ShadButton(
                enabled: _viewModel.canMove,
                onPressed: () => unawaited(_viewModel.move.execute()),
                child: Text(l10n.moveHereAction),
              ),
          ],
        ),
      ],
    );
  }

  Widget _message(BuildContext context, String text) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: ShadTheme.of(context).textTheme.muted,
      ),
    ),
  );

  Widget _results(BuildContext context) {
    final l10n = context.l10n;
    final results = _viewModel.results;
    if (results.isEmpty) {
      return _message(context, l10n.searchNoResults(_viewModel.query));
    }
    return ListView.builder(
      key: ValueKey(_viewModel.query),
      padding: const EdgeInsets.all(4),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final folder = results[index];
        final path = _viewModel.parentPathOf(folder);
        return _FolderRow(
          key: ValueKey(folder.id),
          folder: folder,
          text: path.isEmpty ? l10n.vaultTitle : path.join(' › '),
          onPressed: () => _open(folder.id),
        );
      },
    );
  }

  Widget _folder(BuildContext context) {
    final l10n = context.l10n;
    final folders = _viewModel.folders;
    final items = _viewModel.items;
    if (folders.isEmpty && items.isEmpty) {
      return _message(context, l10n.folderEmptyTitle);
    }
    return ListView.builder(
      // Another folder starts at the top.
      key: ValueKey(_viewModel.folder?.id),
      padding: const EdgeInsets.all(4),
      itemCount: folders.length + items.length,
      itemBuilder: (context, index) {
        if (index < folders.length) {
          final folder = folders[index];
          final isSelected = _viewModel.isSelected(folder.id);
          return _FolderRow(
            key: ValueKey(folder.id),
            folder: folder,
            text: isSelected
                ? l10n.moveSelected
                : _viewModel.isCurrent(folder.id)
                ? l10n.moveCurrentLocation
                : contentsText(
                    l10n,
                    folders: _viewModel.subfolderCount(folder.id),
                    items: folder.items,
                  ),
            onPressed: isSelected ? null : () => _open(folder.id),
          );
        }
        final item = items[index - folders.length];
        return Opacity(
          key: ValueKey(item.id),
          opacity: 0.5,
          child: EntryRowDesktop(
            icon: item.icon.desktop,
            letters: itemLetters(item.name),
            title: item.title(l10n),
            subtitle: item.details(l10n),
            onPressed: null,
          ),
        );
      },
    );
  }
}

class _FolderRow extends StatelessWidget {
  const _FolderRow({
    super.key,
    required this.folder,
    required this.text,
    required this.onPressed,
  });

  final Folder folder;
  final String text;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onPressed == null ? 0.5 : 1,
    child: EntryRowDesktop(
      icon: LucideIcons.folder,
      title: folder.name,
      subtitle: text,
      trailing: onPressed == null
          ? null
          : Icon(
              LucideIcons.chevronRight,
              size: 16,
              color: ShadTheme.of(context).colorScheme.mutedForeground,
            ),
      onPressed: onPressed,
    ),
  );
}

/// The way to the open folder. Each part opens its folder.
class _Path extends StatelessWidget {
  const _Path({required this.viewModel, required this.onOpen});

  final MoveViewModel viewModel;
  final ValueChanged<String?> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final folder = viewModel.folder;
    final parents = viewModel.parents;

    Widget segment(String name, String? id, {bool isOpen = false}) =>
        ShadButton.ghost(
          height: MediaQuery.textScalerOf(context).scale(28),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          gap: 6,
          foregroundColor: isOpen ? colors.foreground : colors.mutedForeground,
          textStyle: theme.textTheme.small.copyWith(
            fontWeight: isOpen ? FontWeight.w500 : FontWeight.w400,
          ),
          leading: id == null
              ? const Icon(LucideIcons.folderLock, size: 16)
              : null,
          onPressed: isOpen ? null : () => onOpen(id),
          child: Text(name),
        );
    final chevron = Icon(
      LucideIcons.chevronRight,
      size: 16,
      color: colors.mutedForeground,
    );

    return Row(
      spacing: 4,
      children: [
        Semantics(
          label: l10n.backAction,
          child: ShadIconButton.ghost(
            width: 36,
            height: 36,
            enabled: folder != null,
            foregroundColor: colors.mutedForeground,
            hoverForegroundColor: colors.foreground,
            icon: const Icon(LucideIcons.arrowLeft, size: 16),
            onPressed: () => onOpen(folder?.parentId),
          ),
        ),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              // The open folder stays in view.
              reverse: true,
              child: Row(
                children: [
                  segment(l10n.vaultTitle, null, isOpen: folder == null),
                  for (final parent in parents) ...[
                    chevron,
                    segment(parent.name, parent.id),
                  ],
                  if (folder != null) ...[
                    chevron,
                    segment(folder.name, folder.id, isOpen: true),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
