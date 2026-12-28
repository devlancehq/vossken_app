import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/item/field_draft.dart';
import '../../../../domain/models/item/field_kind.dart';
import '../../../../domain/models/password_strength/password_strength.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/item_icons.dart';
import '../../../core/themes/android_theme.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/visibility_button_android.dart';
import '../../../core/ui/password_strength_meter.dart';
import '../../../generator/widgets/android/generator_sheet_android.dart';
import '../field_form.dart';
import '../field_text.dart';
import 'key_field_android.dart';
import 'totp_field_android.dart';
import 'wallet_words_field_android.dart';

Future<FieldFormResult?> showFieldSheetAndroid(
  BuildContext context,
  FieldKind kind,
  FieldDraft? draft,
) {
  return showModalBottomSheet<FieldFormResult>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => FieldSheetAndroid(kind: kind, draft: draft),
  );
}

class FieldSheetAndroid extends StatelessWidget {
  const FieldSheetAndroid({
    super.key,
    required this.kind,
    required this.draft,
  });

  final FieldKind kind;
  final FieldDraft? draft;

  @override
  Widget build(BuildContext context) {
    return FieldForm(
      kind: kind,
      draft: draft,
      builder: (context, form) {
        final theme = Theme.of(context);
        final l10n = context.l10n;
        final viewModel = form.viewModel;
        return SingleChildScrollView(
          // Keeps the form above the keyboard.
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: viewModel.isNew ? 8 : 24,
                    end: 24,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      spacing: 4,
                      children: [
                        if (viewModel.isNew)
                          IconButton(
                            onPressed: form.back,
                            tooltip: l10n.backAction,
                            icon: const Icon(Icons.arrow_back),
                          ),
                        Expanded(
                          child: Text(
                            form.title,
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: form.label,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        onChanged: viewModel.setLabel,
                        onEditingComplete: form.valueFocus.requestFocus,
                        decoration: InputDecoration(
                          labelText: l10n.fieldNameLabel,
                          helperText: viewModel.totp == null
                              ? null
                              : l10n.totpNameHelp,
                          helperMaxLines: 2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _ValueField(form: form),
                      if (viewModel.strength != PasswordStrength.none)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: PasswordStrengthMeter(
                            strength: viewModel.strength,
                            style: AndroidTheme.strengthMeterStyle(context),
                          ),
                        ),
                      if (kind == FieldKind.password)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  form.generate(showGeneratorSheetAndroid),
                              icon: const Icon(Icons.password),
                              label: Text(l10n.fieldGenerateAction),
                            ),
                          ),
                        ),
                      if (!viewModel.isNew && kind.hasHiddenSwitch)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: GroupedList(
                            children: [
                              SwitchListTile(
                                value: viewModel.hidden,
                                onChanged: viewModel.setHidden,
                                secondary: Icon(
                                  Icons.visibility_off_outlined,
                                  color: theme.colorScheme.primary,
                                ),
                                title: Text(l10n.fieldHideTitle),
                                subtitle: Text(l10n.fieldHideText),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: _Actions(form: form),
                ),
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

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: form.date ?? now,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
    );
    if (picked != null && form.mounted) form.setDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    if (form.kind == FieldKind.key) return KeyFieldAndroid(form: form);
    if (form.viewModel.words case final words?) {
      return WalletWordsFieldAndroid(form: form, words: words);
    }
    if (form.viewModel.totp case final totp?) {
      return TotpFieldAndroid(form: form, totp: totp);
    }
    final l10n = context.l10n;
    final kind = form.kind;
    final viewModel = form.viewModel;
    final isDate = kind == FieldKind.date;
    final isNote = kind == FieldKind.note;
    final isSecret = kind.isAlwaysHidden;

    return TextField(
      controller: form.value,
      focusNode: form.valueFocus,
      autofocus: !isDate,
      readOnly: isDate,
      onTap: isDate ? () => _pickDate(context) : null,
      obscureText: isSecret && viewModel.obscured,
      enableSuggestions: kind.isProse,
      autocorrect: kind.isProse,
      keyboardType: kind.keyboard,
      textCapitalization: kind.capitalization,
      inputFormatters: kind.formatters,
      minLines: isNote ? 3 : 1,
      maxLines: isNote ? 6 : 1,
      textInputAction: isNote ? TextInputAction.newline : TextInputAction.done,
      onChanged: viewModel.setValue,
      onSubmitted: isNote ? null : (_) => form.submit(),
      decoration: InputDecoration(
        labelText: kind.title(l10n),
        hintText: isDate ? l10n.fieldDateHint : null,
        floatingLabelBehavior: isDate ? FloatingLabelBehavior.always : null,
        prefixIcon: Icon(kind.icon.android),
        suffixIcon: isSecret
            ? VisibilityButtonAndroid(
                label: kind.inText(l10n),
                obscured: viewModel.obscured,
                onPressed: viewModel.toggleObscured,
              )
            : null,
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.form});

  final FieldFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    final buttons = OverflowBar(
      spacing: 8,
      overflowAlignment: OverflowBarAlignment.end,
      children: [
        TextButton(onPressed: form.cancel, child: Text(l10n.cancelAction)),
        FilledButton(
          onPressed: viewModel.canSubmit ? form.submit : null,
          child: Text(viewModel.isNew ? l10n.addFieldAction : l10n.doneAction),
        ),
      ],
    );
    if (viewModel.isNew) {
      return Align(alignment: AlignmentDirectional.centerEnd, child: buttons);
    }
    return OverflowBar(
      alignment: MainAxisAlignment.spaceBetween,
      overflowAlignment: OverflowBarAlignment.end,
      children: [
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: form.remove,
          icon: const Icon(Icons.delete_outlined),
          label: Text(l10n.fieldRemoveAction),
        ),
        buttons,
      ],
    );
  }
}
