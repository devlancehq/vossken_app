import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/item/item_field.dart';
import '../../../../domain/models/item/vault_item.dart';
import '../../../../l10n/l10n.dart';
import '../../../../utils/result.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/themes/fonts.dart';
import '../../../core/ui/desktop/action_button_desktop.dart';
import '../../../core/ui/desktop/app_link_desktop.dart';
import '../../../core/ui/desktop/back_button_desktop.dart';
import '../../../core/ui/desktop/countdown_desktop.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/passkey_desktop.dart';
import '../../../core/ui/desktop/read_only_field_desktop.dart';
import '../../../core/ui/desktop/shortcut_desktop.dart';
import '../../../core/ui/field_line.dart';
import '../../../core/ui/letters_or_icon.dart';
import '../../../core/ui/retry_view.dart';
import '../../view_models/item_details_viewmodel.dart';
import '../item_details_text.dart';
import '../item_details_view.dart';
import '../word_grid.dart';
import 'delete_dialog_desktop.dart';
import 'item_menu_desktop.dart';

/// The item's details in the vault's details pane.
class ItemDetailsPaneDesktop extends StatefulWidget {
  const ItemDetailsPaneDesktop({
    super.key,
    required this.viewModel,
    required this.changedAt,
    required this.showsBack,
    required this.onOpenItem,
    required this.onEdit,
    required this.onMove,
    required this.onClose,
  });

  final ItemDetailsViewModel viewModel;

  /// Null when unknown.
  final DateTime? changedAt;

  /// Whether the pane covers the list.
  final bool showsBack;
  final void Function(String id) onOpenItem;
  final VoidCallback onEdit;
  final VoidCallback onMove;
  final VoidCallback onClose;

  @override
  State<ItemDetailsPaneDesktop> createState() =>
      _ItemDetailsPaneDesktopState();
}

class _ItemDetailsPaneDesktopState extends State<ItemDetailsPaneDesktop> {
  final _focus = FocusScopeNode(debugLabel: 'Item details');

  ItemDetailsViewModel get _viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    // The shortcuts work as soon as the item is open.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ItemDetailsView(
      viewModel: _viewModel,
      confirmDelete: showDeleteDialogDesktop,
      openPasskey: openPasskeyDesktop,
      openAppLink: openAppLinkDesktop,
      onError: showErrorDesktop,
      showMessage: (context, {required title, required message}) async =>
          showMessageDesktop(context, message),
      onOpenItem: widget.onOpenItem,
      onClose: widget.onClose,
      onCopied: (context, field) => showMessageDesktop(
        context,
        context.l10n.fieldCopiedMessage(field.label),
      ),
      builder: (context, view) => CallbackShortcuts(
        bindings: {
          if (view.canChange)
            commandShortcut(LogicalKeyboardKey.keyE): widget.onEdit,
          commandShortcut(LogicalKeyboardKey.keyD): view.duplicate,
          const SingleActivator(LogicalKeyboardKey.backspace): () =>
              unawaited(view.delete()),
          const SingleActivator(LogicalKeyboardKey.delete): () =>
              unawaited(view.delete()),
        },
        child: FocusScope(
          node: _focus,
          child: switch (_viewModel.load.result) {
            Error(:final error) when _viewModel.item == null => RetryView(
              error: error,
              onRetry: _viewModel.load.execute,
            ),
            _ => _content(context, view),
          },
        ),
      ),
    );
  }

  Widget _content(BuildContext context, ItemDetailsViewState view) {
    final item = _viewModel.item;
    if (item == null) return const SizedBox.expand();
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(40, 24, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          if (widget.showsBack)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: BackButtonDesktop(onPressed: widget.onClose),
            ),
          _Toolbar(
            view: view,
            folderPath: _viewModel.folderPath,
            onEdit: widget.onEdit,
            onMove: widget.onMove,
          ),
          _Header(item: item, changedAt: widget.changedAt),
          if (item.fields.isEmpty)
            Text(
              item.unsupported ? l10n.itemUnsupportedText : l10n.itemEmpty,
              style: theme.textTheme.muted,
            )
          else
            _Fields(viewModel: _viewModel, view: view, fields: item.fields),
        ],
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.view,
    required this.folderPath,
    required this.onEdit,
    required this.onMove,
  });

  final ItemDetailsViewState view;
  final List<String> folderPath;
  final VoidCallback onEdit;
  final VoidCallback onMove;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final l10n = context.l10n;
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              constraints: const BoxConstraints(minHeight: 24),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: colors.muted,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Icon(
                    LucideIcons.folder,
                    size: 16,
                    color: colors.mutedForeground,
                  ),
                  Flexible(
                    child: Text(
                      folderPath.isEmpty
                          ? l10n.vaultTitle
                          : folderPath.join(' › '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DesktopTheme.captionStyle(
                        context,
                      ).copyWith(color: colors.mutedForeground),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (view.canChange)
          ShadButton.outline(
            height: MediaQuery.textScalerOf(context).scale(36),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            leading: const Icon(LucideIcons.pencil, size: 16),
            trailing: ShortcutHintDesktop(commandShortcutLabel('E')),
            onPressed: onEdit,
            child: Text(l10n.itemEditAction),
          ),
        ItemMenuDesktop(view: view, onMove: onMove),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.item, required this.changedAt});

  final VaultItem item;
  final DateTime? changedAt;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final details = [
      if (!item.unsupported) l10n.itemFieldCount(item.fields.length),
      if (changedAt case final time?) changedText(l10n, time, clock.now()),
    ].join(' · ');
    return Row(
      spacing: 16,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: colors.muted,
            borderRadius: BorderRadius.circular(8),
          ),
          child: LettersOrIcon(
            letters: itemLetters(item.name),
            style: theme.textTheme.small.copyWith(
              fontSize: 20,
              height: 27 / 20,
            ),
            icon: item.icon.desktop,
            iconSize: 32,
            color: colors.foreground,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Semantics(
                header: true,
                child: Text(
                  item.title(l10n),
                  style: theme.textTheme.h3.copyWith(
                    fontSize: 24,
                    height: 32 / 24,
                    color: colors.foreground,
                  ),
                ),
              ),
              if (details.isNotEmpty)
                Text(details, style: theme.textTheme.muted),
            ],
          ),
        ),
      ],
    );
  }
}

class _Fields extends StatelessWidget {
  const _Fields({
    required this.viewModel,
    required this.view,
    required this.fields,
  });

  final ItemDetailsViewModel viewModel;
  final ItemDetailsViewState view;
  final List<ItemField> fields;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: Column(
          children: [
            for (final (index, field) in fields.indexed)
              DecoratedBox(
                key: ValueKey(field.id),
                decoration: BoxDecoration(
                  border: index == 0
                      ? null
                      : Border(top: BorderSide(color: colors.border)),
                ),
                child: field.kind?.isReadOnly ?? false
                    ? ReadOnlyFieldRowDesktop(
                        field: field,
                        copied: viewModel.isCopied(field),
                        onPressed: () => view.openReadOnly(field),
                      )
                    : _FieldRow(
                        viewModel: viewModel,
                        view: view,
                        field: field,
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.viewModel,
    required this.view,
    required this.field,
  });

  final ItemDetailsViewModel viewModel;
  final ItemDetailsViewState view;
  final ItemField field;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final caption = DesktopTheme.captionStyle(context);
    final words = viewModel.wordsOf(field);
    final isPlaceholder = viewModel.isPlaceholder(field);
    final isMasked = viewModel.valueOf(field) == null && !isPlaceholder;
    final hidesIn = viewModel.hidesIn(field);
    final secondsLeft = viewModel.codeChangesIn(field);
    final actions = view.actionsOf(field);
    final isMono = isMasked || viewModel.isRevealed(field);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          FieldLine(
            height: 63,
            gap: 14,
            icon: Icon(
              field.icon.desktop,
              size: 20,
              color: colors.mutedForeground,
            ),
            text: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.5),
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: field.title(l10n),
                        children: [
                          if (hidesIn != null)
                            TextSpan(
                              text: ' · ${l10n.hidesInShort(hidesIn)}',
                            ),
                        ],
                      ),
                      style: caption,
                    ),
                    Text(
                      words == null
                          ? viewModel.textOf(l10n, field)
                          : l10n.walletWordsShown(words.length),
                      semanticsLabel: isMasked ? l10n.fieldHiddenValue : null,
                      style: theme.textTheme.muted.copyWith(
                        color: isPlaceholder
                            ? colors.mutedForeground
                            : colors.foreground,
                        fontFamily: isMono ? VosskenFonts.mono : null,
                        fontFeatures: VosskenFonts.separateCharacters,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            trailing: [
              if (secondsLeft != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: CountdownDesktop(
                    period: field.totp!.period,
                    seconds: secondsLeft,
                  ),
                ),
              for (final (index, action) in actions.indexed) ...[
                if (index > 0) const SizedBox(width: 14),
                ActionButtonDesktop(
                  label: field.actionLabel(
                    l10n,
                    action,
                    copied: viewModel.isCopied(field),
                  ),
                  icon: switch (action) {
                    FieldAction.show => LucideIcons.eye,
                    FieldAction.hide => LucideIcons.eyeOff,
                    FieldAction.open => LucideIcons.externalLink,
                    FieldAction.saveFile => LucideIcons.download,
                    FieldAction.copy when viewModel.isCopied(field) =>
                      LucideIcons.check,
                    FieldAction.copy => LucideIcons.copy,
                  },
                  onPressed: () => view.run(action, field),
                ),
              ],
            ],
          ),
          if (words != null)
            Padding(
              // Below the value.
              padding: const EdgeInsetsDirectional.only(
                start: 34,
                top: 4,
                bottom: 16,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 442),
                  child: WordGrid(
                    words: words,
                    style: WordGridStyle(
                      hasPaddedNumbers: true,
                      boxColor: colors.background,
                      borderColor: colors.border,
                      textColor: colors.foreground,
                      numberColor: colors.mutedForeground,
                      boxHeight: 32,
                      radius: 6,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
