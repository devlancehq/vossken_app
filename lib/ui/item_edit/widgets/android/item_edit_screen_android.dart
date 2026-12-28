import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/item_icons.dart';
import '../../../core/ui/android/app_link_android.dart';
import '../../../core/ui/android/countdown_ring_android.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/passkey_android.dart';
import '../../../core/ui/android/read_only_field_android.dart';
import '../../../core/ui/countdown_ring.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/retry_view.dart';
import '../../view_models/item_edit_viewmodel.dart';
import '../field_text.dart';
import '../item_edit_form.dart';
import 'discard_dialog_android.dart';
import 'field_kind_sheet_android.dart';
import 'field_sheet_android.dart';

class ItemEditScreenAndroid extends StatelessWidget {
  const ItemEditScreenAndroid({super.key, required this.viewModel});

  final ItemEditViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ItemEditForm(
      viewModel: viewModel,
      pickKind: (context) => showFieldKindSheetAndroid(
        context,
        systemWithoutPasskeys: viewModel.systemWithoutPasskeys,
      ),
      showField: showFieldSheetAndroid,
      openPasskey: openPasskeyAndroid,
      openAppLink: openAppLinkAndroid,
      confirmDiscard: showDiscardDialogAndroid,
      onError: showErrorAndroid,
      onClose: () => context.pop(),
      onSaved: (id) => viewModel.isNew
          ? context.pushReplacement(Routes.item(id))
          : context.pop(),
      builder: (context, form) {
        final l10n = context.l10n;
        final hasFields = viewModel.fields.isNotEmpty;
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: form.cancel,
              tooltip: l10n.cancelAction,
              icon: const Icon(Icons.close),
            ),
            title: Text(
              viewModel.isNew ? l10n.newItemTitle : l10n.editItemTitle,
            ),
            actionsPadding: const EdgeInsetsDirectional.only(end: 4),
            actions: [
              TextButton(
                onPressed: viewModel.canSave ? form.save : null,
                child: viewModel.save.running
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.saveAction),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: switch (viewModel.load.result) {
              Error(:final error) when !viewModel.isLoaded => RetryView(
                error: error,
                onRetry: viewModel.load.execute,
              ),
              _ when !viewModel.isLoaded => const SizedBox.expand(),
              _ => CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    // Not a lazy list, which would drop the name once it is
                    // scrolled away.
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 16),
                          TextField(
                            controller: form.name,
                            autofocus: viewModel.isNew,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.done,
                            onChanged: viewModel.setName,
                            decoration: InputDecoration(
                              labelText: l10n.newItemNameLabel,
                              hintText: l10n.newItemNameHint,
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              prefixIcon: const Icon(Icons.label_outlined),
                            ),
                          ),
                          const SizedBox(height: 12),
                          GroupedList(
                            children: [_SavedIn(viewModel: viewModel)],
                          ),
                          _FieldsHeader(
                            onAdd: hasFields ? form.addField : null,
                          ),
                          if (!hasFields) _NoFields(onAdd: form.addField),
                        ],
                      ),
                    ),
                  ),
                  if (hasFields)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverReorderableList(
                        itemCount: viewModel.fields.length,
                        onReorderItem: viewModel.moveField,
                        itemBuilder: (context, index) {
                          final field = viewModel.fields[index];
                          return _FieldRow(
                            key: ValueKey(field.key),
                            index: index,
                            count: viewModel.fields.length,
                            field: field,
                            onTap: viewModel.canEdit(field)
                                ? () => form.editField(field)
                                : null,
                          );
                        },
                      ),
                    ),
                  if (viewModel.readOnlyFields.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      sliver: SliverToBoxAdapter(
                        child: GroupedList(
                          children: [
                            for (final field in viewModel.readOnlyFields)
                              ReadOnlyFieldTileAndroid(
                                key: ValueKey(field.id),
                                field: field,
                                onTap: () => form.openReadOnly(field),
                              ),
                          ],
                        ),
                      ),
                    ),
                  const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
                ],
              ),
            },
          ),
        );
      },
    );
  }
}

class _SavedIn extends StatelessWidget {
  const _SavedIn({required this.viewModel});

  final ItemEditViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final path = viewModel.folderPath;
    return ListTile(
      leading: Icon(
        Icons.folder_outlined,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Text(l10n.newItemSavedIn),
      subtitle: Text(path.isEmpty ? l10n.vaultTitle : path.join(' › ')),
    );
  }
}

class _FieldsHeader extends StatelessWidget {
  const _FieldsHeader({required this.onAdd});

  /// Null while there are no fields.
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final header = GroupedListHeader(l10n.itemFields);
    if (onAdd == null) return header;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: header),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: Text(l10n.addFieldAction),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Text(
            l10n.itemFieldsHelp,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _NoFields extends StatelessWidget {
  const _NoFields({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: EmptyState(
          icon: Icon(Icons.post_add, size: 40, color: colors.primary),
          title: l10n.itemNoFieldsTitle,
          titleStyle: theme.textTheme.titleMedium!,
          text: l10n.itemNoFieldsText,
          textStyle: theme.textTheme.bodyMedium!.copyWith(
            color: colors.onSurfaceVariant,
          ),
          button: FilledButton.tonalIcon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: Text(l10n.addFieldAction),
          ),
        ),
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    super.key,
    required this.index,
    required this.count,
    required this.field,
    required this.onTap,
  });

  final int index;
  final int count;
  final EditedField field;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final draft = field.draft;
    final value = draft.visibleText;
    const outer = Radius.circular(16);
    const inner = Radius.circular(4);

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.vertical(
          top: index == 0 ? outer : inner,
          bottom: index == count - 1 ? outer : inner,
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsetsDirectional.only(end: 16),
          horizontalTitleGap: 16,
          minVerticalPadding: 10,
          minTileHeight: 64,
          leading: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ReorderableDragStartListener(
                index: index,
                child: SizedBox(
                  width: 56,
                  height: 48,
                  child: Icon(
                    Icons.drag_indicator,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              Icon(draft.kind.icon.android, color: colors.primary),
            ],
          ),
          title: Text(
            field.listLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          subtitle: Text(
            value ?? draft.mask,
            semanticsLabel: value == null
                ? context.l10n.fieldHiddenValue
                : null,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurface,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              if (draft.codePeriod case final period?)
                CountdownBuilder(
                  period: period,
                  builder: (context, seconds) =>
                      CountdownRingAndroid(period: period, seconds: seconds),
                ),
              if (onTap != null) const Icon(Icons.chevron_right),
            ],
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
