import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../utils/result.dart';
import '../../../core/item_icons.dart';
import '../../../core/item_letters.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/ui/desktop/app_link_desktop.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../../../core/ui/desktop/passkey_desktop.dart';
import '../../../core/ui/desktop/read_only_field_desktop.dart';
import '../../../core/ui/desktop/selectable_row_desktop.dart';
import '../../../core/ui/desktop/shortcut_desktop.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/letters_or_icon.dart';
import '../../../core/ui/retry_view.dart';
import '../../view_models/item_edit_viewmodel.dart';
import '../field_text.dart';
import '../item_edit_form.dart';
import 'discard_dialog_desktop.dart';
import 'field_dialog_desktop.dart';
import 'field_kind_dialog_desktop.dart';

/// The item form in the vault's details pane.
class ItemEditPaneDesktop extends StatelessWidget {
  const ItemEditPaneDesktop({
    super.key,
    this.formKey,
    required this.viewModel,
    required this.onClose,
    required this.onSaved,
  });

  /// Lets the screen around the form close it.
  final GlobalKey<ItemEditFormState>? formKey;
  final ItemEditViewModel viewModel;
  final VoidCallback onClose;
  final void Function(String id) onSaved;

  @override
  Widget build(BuildContext context) {
    return ItemEditForm(
      key: formKey,
      viewModel: viewModel,
      pickKind: (context) => showFieldKindDialogDesktop(
        context,
        systemWithoutPasskeys: viewModel.systemWithoutPasskeys,
      ),
      showField: showFieldDialogDesktop,
      openPasskey: openPasskeyDesktop,
      openAppLink: openAppLinkDesktop,
      confirmDiscard: showDiscardDialogDesktop,
      onError: showErrorDesktop,
      onClose: onClose,
      onSaved: onSaved,
      builder: (context, form) => CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              unawaited(form.cancel()),
          commandShortcut(LogicalKeyboardKey.keyS): form.save,
        },
        // Keeps the shortcuts working when no input has the focus.
        child: FocusScope(
          autofocus: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(40, 24, 40, 20),
                child: _Toolbar(viewModel: viewModel, form: form),
              ),
              Expanded(
                child: switch (viewModel.load.result) {
                  Error(:final error) when !viewModel.isLoaded => RetryView(
                    error: error,
                    onRetry: viewModel.load.execute,
                  ),
                  _ when !viewModel.isLoaded => const SizedBox.expand(),
                  _ => _Content(viewModel: viewModel, form: form),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.viewModel, required this.form});

  final ItemEditViewModel viewModel;
  final ItemEditFormState form;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    final height = MediaQuery.textScalerOf(context).scale(36);
    const padding = EdgeInsets.symmetric(horizontal: 12);
    return OverflowBar(
      alignment: MainAxisAlignment.spaceBetween,
      overflowSpacing: 8,
      children: [
        Semantics(
          header: true,
          child: Text(
            viewModel.isNew ? l10n.newItemTitle : l10n.editItemTitle,
            style: theme.textTheme.large.copyWith(
              fontSize: 16,
              height: 24 / 16,
              color: theme.colorScheme.foreground,
            ),
          ),
        ),
        OverflowBar(
          spacing: 8,
          overflowSpacing: 8,
          overflowAlignment: OverflowBarAlignment.end,
          children: [
            ShadButton.outline(
              height: height,
              padding: padding,
              trailing: const ShortcutHintDesktop('esc'),
              onPressed: form.cancel,
              child: Text(l10n.cancelAction),
            ),
            ShadButton(
              height: height,
              padding: padding,
              enabled: viewModel.canSave,
              trailing: ShortcutHintDesktop.onPrimary(
                commandShortcutLabel('S'),
              ),
              onPressed: form.save,
              child: Text(l10n.saveAction),
            ),
          ],
        ),
      ],
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.viewModel, required this.form});

  final ItemEditViewModel viewModel;
  final ItemEditFormState form;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final caption = DesktopTheme.captionStyle(context);
    final path = viewModel.folderPath;
    final fields = viewModel.fields;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          // Not a lazy list, which would drop the name once it is
          // scrolled away.
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _NameCard(viewModel: viewModel, controller: form.name),
                const SizedBox(height: 20),
                Row(
                  spacing: 8,
                  children: [
                    Icon(
                      LucideIcons.folder,
                      size: 16,
                      color: colors.mutedForeground,
                    ),
                    Expanded(
                      child: Text(
                        l10n.newItemSavedInPath(
                          path.isEmpty ? l10n.vaultTitle : path.join(' › '),
                        ),
                        style: theme.textTheme.small.copyWith(
                          color: colors.foreground,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (fields.isEmpty)
                  _NoFields(onAdd: form.addField)
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            l10n.itemFields,
                            style: caption.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      ShadButton.outline(
                        height: MediaQuery.textScalerOf(context).scale(36),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        leading: const Icon(LucideIcons.plus, size: 16),
                        onPressed: form.addField,
                        child: Text(l10n.addFieldAction),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(l10n.itemFieldsHelpDesktop, style: caption),
                  const SizedBox(height: 20),
                ],
              ],
            ),
          ),
        ),
        if (fields.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            sliver: DecoratedSliver(
              decoration: BoxDecoration(
                border: Border.all(color: colors.border),
                borderRadius: BorderRadius.circular(8),
              ),
              sliver: SliverPadding(
                padding: const EdgeInsets.all(1),
                sliver: SliverReorderableList(
                  itemCount: fields.length,
                  onReorderItem: viewModel.moveField,
                  itemBuilder: (context, index) {
                    final field = fields[index];
                    return _FieldRow(
                      key: ValueKey(field.key),
                      index: index,
                      count: fields.length,
                      field: field,
                      onPressed: viewModel.canEdit(field)
                          ? () => form.editField(field)
                          : null,
                    );
                  },
                ),
              ),
            ),
          ),
        if (viewModel.readOnlyFields.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(40, 20, 40, 0),
            sliver: SliverToBoxAdapter(
              child: GroupedListDesktop(
                children: [
                  for (final field in viewModel.readOnlyFields)
                    ReadOnlyFieldRowDesktop(
                      key: ValueKey(field.id),
                      field: field,
                      onPressed: () => form.openReadOnly(field),
                    ),
                ],
              ),
            ),
          ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
      ],
    );
  }
}

class _NameCard extends StatefulWidget {
  const _NameCard({required this.viewModel, required this.controller});

  final ItemEditViewModel viewModel;
  final TextEditingController controller;

  @override
  State<_NameCard> createState() => _NameCardState();
}

class _NameCardState extends State<_NameCard> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final style = theme.textTheme.small.copyWith(
      fontSize: 16,
      height: 24 / 16,
      color: colors.foreground,
    );
    return TextFieldTapRegion(
      child: GestureDetector(
        onTap: _focus.requestFocus,
        child: ListenableBuilder(
          listenable: _focus,
          builder: (context, child) {
            final width = _focus.hasFocus ? 2.0 : 1.0;
            return Container(
              // The padding makes up for the thicker border.
              padding: EdgeInsets.symmetric(
                horizontal: 14 - width,
                vertical: 11 - width,
              ),
              decoration: BoxDecoration(
                color: colors.card,
                border: Border.all(
                  width: width,
                  color: _focus.hasFocus ? colors.ring : colors.border,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: child,
            );
          },
          child: Row(
            spacing: 14,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.muted,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: LettersOrIcon(
                  letters: itemLetters(widget.viewModel.name),
                  style: style,
                  icon: widget.viewModel.icon.desktop,
                  iconSize: 24,
                  color: colors.foreground,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Text(
                        l10n.newItemNameLabel,
                        style: DesktopTheme.captionStyle(context),
                      ),
                    ),
                    MergeSemantics(
                      child: Semantics(
                        label: l10n.newItemNameLabel,
                        child: ShadInput(
                          focusNode: _focus,
                          controller: widget.controller,
                          autofocus: widget.viewModel.isNew,
                          textCapitalization: TextCapitalization.sentences,
                          style: style,
                          placeholder: Text(l10n.newItemNameHint),
                          placeholderStyle: style.copyWith(
                            color: colors.mutedForeground,
                          ),
                          padding: EdgeInsets.zero,
                          decoration: ShadDecoration.none,
                          onChanged: widget.viewModel.setName,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoFields extends StatelessWidget {
  const _NoFields({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    return CustomPaint(
      painter: _DashedBorder(colors.border),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: EmptyState(
          spacing: 12,
          icon: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.muted,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              LucideIcons.filePlus,
              size: 24,
              color: colors.foreground,
            ),
          ),
          title: l10n.itemNoFieldsTitle,
          titleStyle: theme.textTheme.large.copyWith(
            color: colors.foreground,
          ),
          text: l10n.itemNoFieldsText,
          textStyle: theme.textTheme.muted,
          button: ShadButton.outline(
            leading: const Icon(LucideIcons.plus, size: 16),
            onPressed: onAdd,
            child: Text(l10n.addFieldAction),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const dash = 5.0;
    const gap = 4.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          const Radius.circular(8),
        ),
      );
    for (final metric in outline.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += dash + gap) {
        canvas.drawPath(metric.extractPath(start, start + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder oldDelegate) => color != oldDelegate.color;
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    super.key,
    required this.index,
    required this.count,
    required this.field,
    required this.onPressed,
  });

  final int index;
  final int count;
  final EditedField field;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final draft = field.draft;
    final value = draft.visibleText;
    final isLast = index == count - 1;
    const corner = Radius.circular(7);

    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: index == 0 ? corner : Radius.zero,
        bottom: isLast ? corner : Radius.zero,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: colors.card,
          border: isLast
              ? null
              : Border(bottom: BorderSide(color: colors.border)),
        ),
        child: Stack(
          children: [
            SelectableRowDesktop(
              height: 58,
              padding: const EdgeInsetsDirectional.only(start: 42, end: 14),
              onPressed: onPressed,
              child: Row(
                spacing: 12,
                children: [
                  Icon(
                    draft.kind.icon.desktop,
                    size: 20,
                    color: colors.mutedForeground,
                  ),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 1,
                      children: [
                        Text(
                          field.listLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DesktopTheme.captionStyle(context),
                        ),
                        Text(
                          value?.replaceAll('\n', ' ') ?? draft.mask,
                          semanticsLabel: value == null
                              ? context.l10n.fieldHiddenValue
                              : null,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.muted.copyWith(
                            color: colors.foreground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onPressed != null)
                    Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: colors.mutedForeground,
                    ),
                ],
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: 42,
              child: ReorderableDragStartListener(
                index: index,
                child: MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: ColoredBox(
                    color: const Color(0x00000000),
                    child: Icon(
                      LucideIcons.gripVertical,
                      size: 16,
                      color: colors.mutedForeground,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
