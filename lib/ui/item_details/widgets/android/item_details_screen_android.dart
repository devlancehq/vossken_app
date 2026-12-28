import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/item/field_kind.dart';
import '../../../../domain/models/item/item_field.dart';
import '../../../../domain/models/item/vault_item.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/fonts.dart';
import '../../../core/ui/android/app_link_android.dart';
import '../../../core/ui/android/countdown_ring_android.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/passkey_android.dart';
import '../../../core/ui/android/read_only_field_android.dart';
import '../../../core/ui/field_line.dart';
import '../../../core/ui/letters_or_icon.dart';
import '../../../core/ui/retry_view.dart';
import '../../view_models/item_details_viewmodel.dart';
import '../item_details_text.dart';
import '../item_details_view.dart';
import '../word_grid.dart';
import 'delete_dialog_android.dart';

class ItemDetailsScreenAndroid extends StatelessWidget {
  const ItemDetailsScreenAndroid({
    super.key,
    required this.viewModel,
    required this.onMove,
  });

  final ItemDetailsViewModel viewModel;
  final VoidCallback onMove;

  @override
  Widget build(BuildContext context) {
    return ItemDetailsView(
      viewModel: viewModel,
      confirmDelete: showDeleteDialogAndroid,
      openPasskey: openPasskeyAndroid,
      openAppLink: openAppLinkAndroid,
      onError: showErrorAndroid,
      showMessage: (context, {required title, required message}) async =>
          showMessageAndroid(context, message),
      onOpenItem: (id) => context.pushReplacement(Routes.item(id)),
      onClose: () => context.pop(),
      builder: (context, view) {
        final l10n = context.l10n;
        final item = viewModel.item;
        return Scaffold(
          appBar: AppBar(
            actionsPadding: const EdgeInsetsDirectional.only(end: 4),
            actions: [
              if (view.canChange)
                IconButton(
                  onPressed: () => unawaited(
                    context.push(Routes.editItem(viewModel.itemId)),
                  ),
                  tooltip: l10n.itemEditAction,
                  icon: const Icon(Icons.edit_outlined),
                ),
              if (item != null) _Menu(view: view, onMove: onMove),
            ],
          ),
          body: switch (viewModel.load.result) {
            Error(:final error) when item == null => RetryView(
              error: error,
              onRetry: viewModel.load.execute,
            ),
            _ when item == null => null,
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
    final error = Theme.of(context).colorScheme.error;

    PopupMenuItem<VoidCallback> entry(
      IconData icon,
      String label,
      VoidCallback action, {
      Color? color,
    }) => PopupMenuItem(
      value: action,
      child: Row(
        spacing: 12,
        children: [
          Icon(icon, color: color),
          Flexible(
            child: Text(
              label,
              style: color == null ? null : TextStyle(color: color),
            ),
          ),
        ],
      ),
    );

    return PopupMenuButton<VoidCallback>(
      position: PopupMenuPosition.under,
      constraints: const BoxConstraints(minWidth: 200, maxWidth: 280),
      tooltip: l10n.itemMoreAction,
      onSelected: (action) => action(),
      itemBuilder: (context) => [
        if (view.canChange) ...[
          entry(Icons.drive_file_move_outlined, l10n.itemMoveAction, onMove),
          entry(Icons.content_copy, l10n.itemDuplicateAction, view.duplicate),
        ],
        entry(
          Icons.delete_outlined,
          l10n.itemDeleteAction,
          view.delete,
          color: error,
        ),
      ],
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
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        16,
        8,
        16,
        16,
      ).add(EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom)),
      children: [
        _Header(item: item, folderPath: viewModel.folderPath),
        const SizedBox(height: 12),
        if (item.fields.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              item.unsupported ? l10n.itemUnsupportedText : l10n.itemEmpty,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          GroupedList(
            children: [
              for (final field in item.fields)
                if (field.kind?.isReadOnly ?? false)
                  ReadOnlyFieldTileAndroid(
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
          ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.item, required this.folderPath});

  final VaultItem item;
  final List<String> folderPath;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          spacing: 12,
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: colors.primary,
              child: LettersOrIcon(
                letters: itemLetters(item.name),
                style: theme.textTheme.headlineSmall,
                icon: item.icon.android,
                iconSize: 36,
                color: colors.onPrimary,
              ),
            ),
            Semantics(
              header: true,
              child: Text(
                item.title(l10n),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
            ),
            Container(
              constraints: const BoxConstraints(minHeight: 32),
              padding: const EdgeInsetsDirectional.fromSTEB(8, 5, 12, 5),
              decoration: BoxDecoration(
                border: Border.all(color: colors.onSecondaryContainer),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  Icon(
                    Icons.folder_outlined,
                    size: 18,
                    color: colors.onSecondaryContainer,
                  ),
                  Flexible(
                    child: Text(
                      folderPath.isEmpty
                          ? l10n.vaultTitle
                          : folderPath.join(' › '),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onSecondaryContainer,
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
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
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          FieldLine(
            height: 72,
            gap: 16,
            icon: Icon(field.icon.android, size: 24, color: colors.primary),
            text: Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      field.title(l10n),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (words == null)
                      Text(
                        viewModel.textOf(l10n, field),
                        semanticsLabel: isMasked
                            ? l10n.fieldHiddenValue
                            : null,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: viewModel.isPlaceholder(field)
                              ? colors.onSurfaceVariant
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
                        style: theme.textTheme.bodyMedium?.copyWith(
                          // As tall as the hidden value.
                          height: 24 / 14,
                          color: context.vossken.warning,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            trailing: [
              if (secondsLeft != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: 8,
                    end: 8,
                  ),
                  child: CountdownRingAndroid(
                    period: field.totp!.period,
                    seconds: secondsLeft,
                  ),
                ),
              for (final action in actions)
                IconButton(
                  onPressed: () => view.run(action, field),
                  tooltip: field.actionLabel(
                    l10n,
                    action,
                    copied: viewModel.isCopied(field),
                  ),
                  color: colors.onSurfaceVariant,
                  icon: Icon(switch (action) {
                    FieldAction.show => Icons.visibility_outlined,
                    FieldAction.hide => Icons.visibility_off_outlined,
                    FieldAction.open => Icons.open_in_new,
                    FieldAction.saveFile => Icons.download_outlined,
                    FieldAction.copy when viewModel.isCopied(field) =>
                      Icons.check,
                    FieldAction.copy => Icons.content_copy,
                  }),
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
                  boxColor: colors.surfaceContainerHighest,
                  textColor: colors.onSurface,
                  numberColor: colors.onSurfaceVariant,
                  boxHeight: 40,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
