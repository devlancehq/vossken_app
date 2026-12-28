import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../domain/models/item/field_kind.dart';
import '../../../../domain/models/item/item_field.dart';
import '../../../../domain/models/item/vault_item.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/themes/fonts.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/field_line.dart';
import '../../../core/ui/ios/app_link_ios.dart';
import '../../../core/ui/ios/bar_button_ios.dart';
import '../../../core/ui/ios/countdown_ring_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/passkey_ios.dart';
import '../../../core/ui/ios/read_only_field_ios.dart';
import '../../../core/ui/letters_or_icon.dart';
import '../../../core/ui/retry_view.dart';
import '../../view_models/item_details_viewmodel.dart';
import '../item_details_text.dart';
import '../item_details_view.dart';
import '../word_grid.dart';
import 'delete_dialog_ios.dart';

class ItemDetailsScreenIos extends StatelessWidget {
  const ItemDetailsScreenIos({
    super.key,
    required this.viewModel,
    required this.onMove,
    this.openedFrom,
  });

  final ItemDetailsViewModel viewModel;
  final VoidCallback onMove;

  /// Title of the page before this one, if it isn't the item's folder.
  final String? openedFrom;

  @override
  Widget build(BuildContext context) {
    return ItemDetailsView(
      viewModel: viewModel,
      confirmDelete: showDeleteDialogIos,
      openPasskey: openPasskeyIos,
      openAppLink: openAppLinkIos,
      onError: showErrorIos,
      showMessage: showMessageIos,
      onOpenItem: (id) => context.pushReplacement(
        Routes.item(id),
        extra: openedFrom,
      ),
      onClose: () => context.pop(),
      builder: (context, view) {
        final l10n = context.l10n;
        final item = viewModel.item;
        return CupertinoPageScaffold(
          backgroundColor: CupertinoColors.systemGroupedBackground,
          navigationBar: CupertinoNavigationBar(
            transitionBetweenRoutes: false,
            padding: const EdgeInsetsDirectional.only(end: 8),
            leading: CupertinoNavigationBarBackButton(
              previousPageTitle:
                  openedFrom ??
                  (viewModel.folderPath.isEmpty
                      ? l10n.vaultTitle
                      : viewModel.folderPath.last),
              onPressed: () => context.pop(),
            ),
            trailing: item == null
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (view.canChange)
                        BarButtonIos(
                          icon: CupertinoIcons.pencil,
                          label: l10n.itemEditAction,
                          onPressed: () => unawaited(
                            context.push(Routes.editItem(viewModel.itemId)),
                          ),
                        ),
                      _Menu(view: view, onMove: onMove),
                    ],
                  ),
          ),
          child: switch (viewModel.load.result) {
            Error(:final error) when item == null => SafeArea(
              child: RetryView(error: error, onRetry: viewModel.load.execute),
            ),
            _ when item == null => const SizedBox.expand(),
            _ => _Details(viewModel: viewModel, view: view, item: item),
          },
        );
      },
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.view, required this.onMove});

  final ItemDetailsViewState view;
  final VoidCallback onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CupertinoMenuAnchor(
      useRootOverlay: true,
      consumeOutsideTaps: true,
      menuChildren: [
        if (view.canChange) ...[
          CupertinoMenuItem(
            trailing: const Icon(CupertinoIcons.folder),
            onPressed: onMove,
            child: Text(l10n.itemMoveAction),
          ),
          CupertinoMenuItem(
            trailing: const Icon(CupertinoIcons.plus_square_on_square),
            onPressed: view.duplicate,
            child: Text(l10n.itemDuplicateAction),
          ),
        ],
        CupertinoMenuItem(
          isDestructiveAction: true,
          trailing: const Icon(CupertinoIcons.trash),
          onPressed: view.delete,
          child: Text(l10n.itemDeleteAction),
        ),
      ],
      builder: (context, controller, _) => BarButtonIos(
        icon: CupertinoIcons.ellipsis,
        label: l10n.itemMoreAction,
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({
    required this.viewModel,
    required this.view,
    required this.item,
  });

  final ItemDetailsViewModel viewModel;
  final ItemDetailsViewState view;
  final VaultItem item;

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final l10n = context.l10n;
    final card = CupertinoColors.secondarySystemGroupedBackground.resolveFrom(
      context,
    );
    final fields = item.fields;
    return ListView(
      padding: MediaQuery.paddingOf(
        context,
      ).add(const EdgeInsets.fromLTRB(16, 8, 16, 16)),
      children: [
        _Header(item: item, folderPath: viewModel.folderPath, color: card),
        const SizedBox(height: 12),
        if (fields.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              item.unsupported ? l10n.itemUnsupportedText : l10n.itemEmpty,
              textAlign: TextAlign.center,
              style: theme.textTheme.subheadline.copyWith(
                color: IosTheme.supportingText.resolveFrom(context),
              ),
            ),
          )
        else
          Container(
            // For the highlight of a pressed row.
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                for (final (index, field) in fields.indexed) ...[
                  if (index > 0)
                    Container(
                      margin: const EdgeInsetsDirectional.only(start: 52),
                      height: 1 / MediaQuery.devicePixelRatioOf(context),
                      color: CupertinoColors.separator.resolveFrom(context),
                    ),
                  if (field.kind?.isReadOnly ?? false)
                    ReadOnlyFieldTileIos(
                      key: ValueKey(field.id),
                      field: field,
                      copied: viewModel.isCopied(field),
                      onTap: () => view.openReadOnly(field),
                    )
                  else
                    _FieldTile(
                      key: ValueKey(field.id),
                      viewModel: viewModel,
                      view: view,
                      field: field,
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.item,
    required this.folderPath,
    required this.color,
  });

  final VaultItem item;
  final List<String> folderPath;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final l10n = context.l10n;
    final fill = CupertinoColors.systemFill.resolveFrom(context);
    final label = CupertinoColors.label.resolveFrom(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          spacing: 12,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
              child: LettersOrIcon(
                letters: itemLetters(item.name),
                style: theme.textTheme.title2.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                icon: item.icon.ios,
                iconSize: 36,
                color: label,
              ),
            ),
            Semantics(
              header: true,
              child: Text(
                item.title(l10n),
                textAlign: TextAlign.center,
                style: theme.textTheme.title2.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              constraints: const BoxConstraints(minHeight: 32),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Icon(
                    CupertinoIcons.folder,
                    size: 18,
                    color: theme.primaryColor,
                  ),
                  Flexible(
                    child: Text(
                      folderPath.isEmpty
                          ? l10n.vaultTitle
                          : folderPath.join(' › '),
                      style: theme.textTheme.subheadline.copyWith(
                        color: theme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldTile extends StatelessWidget {
  const _FieldTile({
    super.key,
    required this.viewModel,
    required this.view,
    required this.field,
  });

  final ItemDetailsViewModel viewModel;
  final ItemDetailsViewState view;
  final ItemField field;

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final l10n = context.l10n;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final words = viewModel.wordsOf(field);
    final isMasked =
        viewModel.valueOf(field) == null && !viewModel.isPlaceholder(field);
    final secondsLeft = viewModel.codeChangesIn(field);
    final actions = [
      for (final action in view.actionsOf(field))
        if (action != FieldAction.copy || !isLongText(field)) action,
    ];

    return Container(
      padding: EdgeInsetsDirectional.only(
        start: 16,
        end: actions.isEmpty ? 16 : 8,
      ),
      child: Column(
        children: [
          FieldLine(
            height: 66,
            gap: 12,
            icon: Icon(field.icon.ios, size: 24, color: theme.primaryColor),
            text: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.5),
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    Text(
                      field.title(l10n),
                      style: theme.textTheme.footnote.copyWith(
                        color: secondary,
                      ),
                    ),
                    if (words == null)
                      Text(
                        viewModel.textOf(l10n, field),
                        semanticsLabel: isMasked
                            ? l10n.fieldHiddenValue
                            : null,
                        style: theme.textTheme.textStyle.copyWith(
                          height: 22 / 17,
                          color: viewModel.isPlaceholder(field)
                              ? secondary
                              : null,
                          fontFamily:
                              viewModel.isRevealed(field) &&
                                  field.kind != FieldKind.totp
                              ? VosskenFonts.mono
                              : null,
                          fontFeatures: VosskenFonts.separateCharacters,
                        ),
                      )
                    else
                      Text(
                        l10n.hidesIn(viewModel.hidesIn(field) ?? 0),
                        style: theme.textTheme.subheadline.copyWith(
                          // As tall as the hidden value.
                          height: 22 / 15,
                          color: context.vosskenIos.warning,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            trailing: [
              if (secondsLeft != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: CountdownRingIos(
                    period: field.totp!.period,
                    seconds: secondsLeft,
                  ),
                ),
              for (final action in actions)
                Semantics(
                  // Keeps the row out of the button for screen readers.
                  container: true,
                  child: CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size.square(44),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      view.run(action, field);
                    },
                    child: Icon(
                      switch (action) {
                        FieldAction.show => CupertinoIcons.eye,
                        FieldAction.hide => CupertinoIcons.eye_slash,
                        FieldAction.open =>
                          CupertinoIcons.arrow_up_right_square,
                        FieldAction.saveFile =>
                          CupertinoIcons.square_arrow_down,
                        FieldAction.copy when viewModel.isCopied(field) =>
                          CupertinoIcons.checkmark_alt,
                        FieldAction.copy => CupertinoIcons.doc_on_doc,
                      },
                      size: 24,
                      semanticLabel: field.actionLabel(
                        l10n,
                        action,
                        copied: viewModel.isCopied(field),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (words != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                top: 4,
                end: 8,
                bottom: 16,
              ),
              child: WordGrid(
                words: words,
                style: WordGridStyle(
                  boxColor: CupertinoColors.tertiarySystemFill.resolveFrom(
                    context,
                  ),
                  textColor: CupertinoColors.label.resolveFrom(context),
                  numberColor: secondary,
                  boxHeight: 40,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
