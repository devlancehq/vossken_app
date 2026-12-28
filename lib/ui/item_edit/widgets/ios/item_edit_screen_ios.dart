import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/item_icons.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/countdown_ring.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/ios/app_link_ios.dart';
import '../../../core/ui/ios/countdown_ring_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/labeled_field_ios.dart';
import '../../../core/ui/ios/passkey_ios.dart';
import '../../../core/ui/ios/read_only_field_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../../core/ui/ios/sheet_header_ios.dart';
import '../../../core/ui/ios/small_button_ios.dart';
import '../../../core/ui/ios/text_field_ios.dart';
import '../../../core/ui/retry_view.dart';
import '../../view_models/item_edit_viewmodel.dart';
import '../field_text.dart';
import '../item_edit_form.dart';
import 'discard_dialog_ios.dart';
import 'field_kind_sheet_ios.dart';
import 'field_sheet_ios.dart';

class ItemEditScreenIos extends StatelessWidget {
  const ItemEditScreenIos({super.key, required this.viewModel});

  final ItemEditViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ItemEditForm(
      viewModel: viewModel,
      pickKind: (context) => showFieldKindSheetIos(
        context,
        systemWithoutPasskeys: viewModel.systemWithoutPasskeys,
      ),
      showField: showFieldSheetIos,
      openPasskey: openPasskeyIos,
      openAppLink: openAppLinkIos,
      confirmDiscard: showDiscardDialogIos,
      onError: showErrorIos,
      onClose: () => context.pop(),
      onSaved: (id) => viewModel.isNew
          ? context.pushReplacement(Routes.item(id))
          : context.pop(),
      builder: (context, form) {
        final l10n = context.l10n;
        final path = viewModel.folderPath;
        final hasFields = viewModel.fields.isNotEmpty;
        return CupertinoPageScaffold(
          backgroundColor: CupertinoColors.systemGroupedBackground,
          navigationBar: CupertinoNavigationBar(
            transitionBetweenRoutes: false,
            padding: EdgeInsetsDirectional.zero,
            leading: BarTextButtonIos(
              label: l10n.cancelAction,
              onPressed: form.cancel,
            ),
            middle: Text(
              viewModel.isNew ? l10n.newItemTitle : l10n.editItemTitle,
            ),
            trailing: viewModel.save.running
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: CupertinoActivityIndicator(),
                  )
                : BarTextButtonIos.main(
                    label: l10n.saveAction,
                    onPressed: viewModel.canSave ? form.save : null,
                  ),
          ),
          child: switch (viewModel.load.result) {
            Error(:final error) when !viewModel.isLoaded => SafeArea(
              child: RetryView(error: error, onRetry: viewModel.load.execute),
            ),
            _ when !viewModel.isLoaded => const SizedBox.expand(),
            _ => CustomScrollView(
              slivers: [
                SliverSafeArea(
                  bottom: false,
                  sliver: SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    // Not a lazy list, which would drop the name once it is
                    // scrolled away.
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          LabeledFieldIos(
                            label: l10n.newItemNameLabel,
                            child: TextFieldIos(
                              label: l10n.newItemNameLabel,
                              icon: CupertinoIcons.tag,
                              placeholder: l10n.newItemNameHint,
                              controller: form.name,
                              autofocus: viewModel.isNew,
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.done,
                              onChanged: viewModel.setName,
                            ),
                          ),
                          const SizedBox(height: 12),
                          CupertinoListSection.insetGrouped(
                            margin: EdgeInsets.zero,
                            topMargin: 0,
                            children: [
                              IconListTileIos(
                                icon: CupertinoIcons.folder,
                                title: l10n.newItemSavedIn,
                                subtitle: path.isEmpty
                                    ? l10n.vaultTitle
                                    : path.join(' › '),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 26, 4, 12),
                            child: OverflowBar(
                              alignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Semantics(
                                  header: true,
                                  child: SectionCaptionIos(
                                    l10n.itemFields.toUpperCase(),
                                  ),
                                ),
                                if (hasFields)
                                  SmallButtonIos.plain(
                                    icon: CupertinoIcons.add,
                                    label: l10n.addFieldAction,
                                    onPressed: form.addField,
                                  ),
                              ],
                            ),
                          ),
                          if (!hasFields) _NoFields(onAdd: form.addField),
                        ],
                      ),
                    ),
                  ),
                ),
                if (hasFields) ...[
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
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: SectionCaptionIos(
                        l10n.itemFieldsHelp,
                        color: IosTheme.supportingText.resolveFrom(context),
                      ),
                    ),
                  ),
                ],
                if (viewModel.readOnlyFields.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: CupertinoListSection.insetGrouped(
                        margin: EdgeInsets.zero,
                        topMargin: 0,
                        // Lines the dividers up with the text.
                        additionalDividerMargin: 38,
                        children: [
                          for (final field in viewModel.readOnlyFields)
                            ReadOnlyFieldTileIos(
                              key: ValueKey(field.id),
                              field: field,
                              onTap: () => form.openReadOnly(field),
                            ),
                        ],
                      ),
                    ),
                  ),
                const SliverSafeArea(
                  top: false,
                  sliver: SliverPadding(padding: EdgeInsets.only(bottom: 16)),
                ),
              ],
            ),
          },
        );
      },
    );
  }
}

class _NoFields extends StatelessWidget {
  const _NoFields({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(
          context,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: EmptyState(
          icon: Icon(
            CupertinoIcons.plus_rectangle_on_rectangle,
            size: 40,
            color: theme.primaryColor,
          ),
          title: l10n.itemNoFieldsTitle,
          titleStyle: theme.textTheme.navTitleTextStyle,
          text: l10n.itemNoFieldsText,
          textStyle: theme.textTheme.subheadline.copyWith(
            color: IosTheme.supportingText.resolveFrom(context),
          ),
          button: SmallButtonIos.tinted(
            icon: CupertinoIcons.add,
            label: l10n.addFieldAction,
            onPressed: onAdd,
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
    final theme = CupertinoTheme.of(context);
    final draft = field.draft;
    final value = draft.visibleText;
    final isLast = index == count - 1;
    const corner = Radius.circular(10);
    final background = CupertinoColors.secondarySystemGroupedBackground
        .resolveFrom(context);

    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: index == 0 ? corner : Radius.zero,
        bottom: isLast ? corner : Radius.zero,
      ),
      child: ColoredBox(
        color: background,
        child: Stack(
          children: [
            CupertinoListTile(
              backgroundColor: background,
              padding: const EdgeInsetsDirectional.only(start: 16),
              leadingSize: 24,
              leadingToTitle: 12,
              leading: Icon(
                draft.kind.icon.ios,
                size: 24,
                color: theme.primaryColor,
              ),
              title: Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    Text(
                      field.listLabel,
                      style: theme.textTheme.footnote.copyWith(
                        color: CupertinoColors.secondaryLabel.resolveFrom(
                          context,
                        ),
                      ),
                    ),
                    Text(
                      value ?? draft.mask,
                      semanticsLabel: value == null
                          ? context.l10n.fieldHiddenValue
                          : null,
                      maxLines: 2,
                      style: theme.textTheme.textStyle.copyWith(
                        height: 22 / 17,
                      ),
                    ),
                  ],
                ),
              ),
              additionalInfo: switch (draft.codePeriod) {
                null => null,
                final period => CountdownBuilder(
                  period: period,
                  builder: (context, seconds) =>
                      CountdownRingIos(period: period, seconds: seconds),
                ),
              },
              trailing: ReorderableDragStartListener(
                index: index,
                child: SizedBox(
                  width: 52,
                  height: 48,
                  child: Icon(
                    CupertinoIcons.line_horizontal_3,
                    size: 20,
                    color: CupertinoColors.tertiaryLabel.resolveFrom(context),
                  ),
                ),
              ),
              onTap: onTap,
            ),
            if (!isLast)
              PositionedDirectional(
                start: 52,
                end: 0,
                bottom: 0,
                child: Container(
                  height: 1 / MediaQuery.devicePixelRatioOf(context),
                  color: CupertinoColors.separator.resolveFrom(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
