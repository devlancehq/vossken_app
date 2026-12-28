import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/item/field_draft.dart';
import '../../../../domain/models/item/field_kind.dart';
import '../../../../domain/models/password_strength/password_strength.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/item_icons.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/ios/labeled_field_ios.dart';
import '../../../core/ui/ios/modal_sheet_ios.dart';
import '../../../core/ui/ios/password_field_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../../core/ui/ios/sheet_header_ios.dart';
import '../../../core/ui/ios/small_button_ios.dart';
import '../../../core/ui/ios/text_field_ios.dart';
import '../../../core/ui/password_strength_meter.dart';
import '../../../generator/widgets/ios/generator_sheet_ios.dart';
import '../field_form.dart';
import '../field_text.dart';
import 'key_field_ios.dart';
import 'totp_field_ios.dart';
import 'wallet_words_field_ios.dart';

Future<FieldFormResult?> showFieldSheetIos(
  BuildContext context,
  FieldKind kind,
  FieldDraft? draft,
) {
  return showCupertinoModalPopup<FieldFormResult>(
    context: context,
    builder: (context) => FieldSheetIos(kind: kind, draft: draft),
  );
}

class FieldSheetIos extends StatelessWidget {
  const FieldSheetIos({super.key, required this.kind, required this.draft});

  final FieldKind kind;
  final FieldDraft? draft;

  @override
  Widget build(BuildContext context) {
    return FieldForm(
      kind: kind,
      draft: draft,
      startsToday: true,
      builder: (context, form) {
        final l10n = context.l10n;
        final viewModel = form.viewModel;
        return ModalSheetIos(
          header: SheetHeaderIos(
            leading: viewModel.isNew
                ? CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    onPressed: form.back,
                    child: Icon(
                      CupertinoIcons.back,
                      semanticLabel: l10n.backAction,
                    ),
                  )
                : BarTextButtonIos(
                    label: l10n.cancelAction,
                    onPressed: form.cancel,
                  ),
            title: form.title,
            trailing: BarTextButtonIos.main(
              label: viewModel.isNew
                  ? l10n.addFieldActionShort
                  : l10n.doneAction,
              onPressed: viewModel.canSubmit ? form.submit : null,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LabeledFieldIos(
                  label: l10n.fieldNameLabel,
                  child: TextFieldIos(
                    label: l10n.fieldNameLabel,
                    controller: form.label,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    onChanged: viewModel.setLabel,
                    onEditingComplete: form.valueFocus.requestFocus,
                  ),
                ),
                if (viewModel.totp != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                    child: SectionCaptionIos(
                      l10n.totpNameHelp,
                      color: IosTheme.supportingText.resolveFrom(context),
                    ),
                  ),
                const SizedBox(height: 16),
                if (kind == FieldKind.key)
                  KeyFieldIos(form: form)
                else if (viewModel.words case final words?)
                  WalletWordsFieldIos(form: form, words: words)
                else if (viewModel.totp case final totp?)
                  TotpFieldIos(form: form, totp: totp)
                else
                  LabeledFieldIos(
                    label: kind.title(l10n),
                    child: _ValueField(form: form),
                  ),
                if (viewModel.strength != PasswordStrength.none)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: PasswordStrengthMeter(
                      strength: viewModel.strength,
                      style: IosTheme.strengthMeterStyle(context),
                    ),
                  ),
                if (kind == FieldKind.password)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: SmallButtonIos(
                        icon: kind.icon.ios,
                        label: l10n.fieldGenerateAction,
                        onPressed: () => form.generate(showGeneratorSheetIos),
                      ),
                    ),
                  ),
                if (!viewModel.isNew) ...[
                  if (kind.hasHiddenSwitch) ...[
                    const SizedBox(height: 16),
                    _HideSwitch(form: form),
                  ],
                  const SizedBox(height: 16),
                  _RemoveButton(onPressed: form.remove),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ValueField extends StatelessWidget {
  const _ValueField({required this.form});

  final FieldFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = form.kind;
    final viewModel = form.viewModel;
    if (kind == FieldKind.date) {
      return SizedBox(
        height: 200,
        child: CupertinoDatePicker(
          mode: CupertinoDatePickerMode.date,
          initialDateTime: form.date,
          minimumYear: 1900,
          maximumYear: 2200,
          onDateTimeChanged: form.setDate,
        ),
      );
    }
    if (kind.isAlwaysHidden) {
      return PasswordFieldIos(
        label: kind.title(l10n),
        secretName: kind.inText(l10n),
        icon: kind.icon.ios,
        controller: form.value,
        focusNode: form.valueFocus,
        autofocus: true,
        keyboardType: kind.keyboard,
        inputFormatters: kind.formatters,
        obscured: viewModel.obscured,
        onToggleObscured: viewModel.toggleObscured,
        onChanged: viewModel.setValue,
        textInputAction: TextInputAction.done,
        onEditingComplete: form.submit,
      );
    }
    final isNote = kind == FieldKind.note;
    return TextFieldIos(
      label: kind.title(l10n),
      icon: kind.icon.ios,
      controller: form.value,
      focusNode: form.valueFocus,
      autofocus: true,
      isProse: kind.isProse,
      keyboardType: kind.keyboard,
      textCapitalization: kind.capitalization,
      minLines: isNote ? 3 : 1,
      maxLines: isNote ? 6 : 1,
      textInputAction: isNote ? TextInputAction.newline : TextInputAction.done,
      onChanged: viewModel.setValue,
      onEditingComplete: isNote ? null : form.submit,
    );
  }
}

class _HideSwitch extends StatelessWidget {
  const _HideSwitch({required this.form});

  final FieldFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = CupertinoTheme.of(context);
    return CupertinoListSection.insetGrouped(
      margin: EdgeInsets.zero,
      topMargin: 0,
      children: [
        MergeSemantics(
          child: CupertinoListTile(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
            leadingSize: 24,
            leadingToTitle: 12,
            leading: Icon(
              CupertinoIcons.eye_slash,
              size: 24,
              color: theme.primaryColor,
            ),
            title: Text(l10n.fieldHideTitle),
            subtitle: Text(
              l10n.fieldHideText,
              maxLines: 4,
              style: theme.textTheme.subheadline.copyWith(
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
              ),
            ),
            trailing: CupertinoSwitch(
              value: form.viewModel.hidden,
              onChanged: form.viewModel.setHidden,
            ),
          ),
        ),
      ],
    );
  }
}

class _RemoveButton extends StatelessWidget {
  const _RemoveButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final red = CupertinoColors.systemRed.resolveFrom(context);
    return CupertinoButton(
      color: CupertinoColors.tertiarySystemFill,
      foregroundColor: red,
      minimumSize: const Size(44, 50),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Icon(CupertinoIcons.trash, size: 22, color: red),
          Flexible(
            child: Text(
              context.l10n.fieldRemoveAction,
              style: TextStyle(fontWeight: FontWeight.w600, color: red),
            ),
          ),
        ],
      ),
    );
  }
}
