import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/item/field_draft.dart';
import '../../../../domain/models/item/field_kind.dart';
import '../../../../domain/models/password_strength/password_strength.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/item_icons.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';
import '../../../core/ui/desktop/labeled_field_desktop.dart';
import '../../../core/ui/desktop/password_field_desktop.dart';
import '../../../core/ui/password_strength_meter.dart';
import '../../../generator/widgets/desktop/generator_dialog_desktop.dart';
import '../field_form.dart';
import '../field_text.dart';
import 'key_field_desktop.dart';
import 'totp_field_desktop.dart';
import 'wallet_words_field_desktop.dart';

Future<FieldFormResult?> showFieldDialogDesktop(
  BuildContext context,
  FieldKind kind,
  FieldDraft? draft,
) {
  return showDialogDesktop<FieldFormResult>(
    context: context,
    barrierLabel: context.l10n.cancelAction,
    builder: (context) => FieldDialogDesktop(kind: kind, draft: draft),
  );
}

class FieldDialogDesktop extends StatelessWidget {
  const FieldDialogDesktop({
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
        final colors = ShadTheme.of(context).colorScheme;
        final l10n = context.l10n;
        final viewModel = form.viewModel;
        return ShadDialog(
          closeIcon: const SizedBox.shrink(),
          title: Row(
            spacing: 8,
            children: [
              if (viewModel.isNew)
                Semantics(
                  label: l10n.backAction,
                  child: ShadIconButton.ghost(
                    width: 24,
                    height: 24,
                    padding: EdgeInsets.zero,
                    foregroundColor: colors.mutedForeground,
                    icon: const Icon(LucideIcons.arrowLeft, size: 18),
                    onPressed: form.back,
                  ),
                ),
              Expanded(child: Text(form.title)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TextField(
                label: l10n.fieldNameLabel,
                controller: form.label,
                textInputAction: TextInputAction.next,
                onChanged: viewModel.setLabel,
                onEditingComplete: form.valueFocus.requestFocus,
              ),
              const SizedBox(height: 16),
              _ValueField(form: form),
              if (viewModel.strength != PasswordStrength.none)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: PasswordStrengthMeter(
                    strength: viewModel.strength,
                    style: DesktopTheme.strengthMeterStyle(context),
                  ),
                ),
              if (kind == FieldKind.password)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ShadButton.ghost(
                        height: MediaQuery.textScalerOf(context).scale(24),
                        padding: EdgeInsets.zero,
                        hoverBackgroundColor: const Color(0x00000000),
                        hoverForegroundColor: colors.primary,
                        leading: Icon(kind.icon.desktop, size: 16),
                        onPressed: () =>
                            form.generate(showGeneratorDialogDesktop),
                        child: Text(l10n.fieldGenerateAction),
                      ),
                    ),
                  ),
                ),
              if (!viewModel.isNew && kind.hasHiddenSwitch)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: ShadSwitch(
                    value: viewModel.hidden,
                    onChanged: viewModel.setHidden,
                    label: Text(l10n.fieldHideTitle),
                    sublabel: Text(l10n.fieldHideText),
                  ),
                ),
              const SizedBox(height: 16),
              _Actions(form: form),
            ],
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
    if (form.kind == FieldKind.key) return KeyFieldDesktop(form: form);
    if (form.viewModel.words case final words?) {
      return WalletWordsFieldDesktop(form: form, words: words);
    }
    if (form.viewModel.totp case final totp?) {
      return TotpFieldDesktop(form: form, totp: totp);
    }
    final l10n = context.l10n;
    final kind = form.kind;
    final viewModel = form.viewModel;
    final label = kind.titleDesktop(l10n);
    if (kind == FieldKind.date) {
      return LabeledFieldDesktop(
        label: label,
        child: _DateField(date: form.date, onChanged: form.setDate),
      );
    }
    if (kind.isAlwaysHidden) {
      return PasswordFieldDesktop(
        label: label,
        secretName: kind.inText(l10n),
        controller: form.value,
        focusNode: form.valueFocus,
        autofocus: true,
        keyboardType: kind.keyboard,
        inputFormatters: kind.formatters,
        obscured: viewModel.obscured,
        onToggleObscured: viewModel.toggleObscured,
        onChanged: viewModel.setValue,
        onSubmitted: (_) => form.submit(),
      );
    }
    final isNote = kind == FieldKind.note;
    return _TextField(
      label: label,
      controller: form.value,
      focusNode: form.valueFocus,
      autofocus: true,
      kind: kind,
      minLines: isNote ? 3 : 1,
      maxLines: isNote ? 6 : 1,
      onChanged: viewModel.setValue,
      onSubmitted: isNote ? null : (_) => form.submit(),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.date, required this.onChanged});

  final DateTime? date;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    // The days have a fixed size.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: ShadCalendar(
        selected: date,
        initialMonth: date,
        fromMonth: DateTime(1900),
        toMonth: DateTime(2200),
        captionLayout: ShadCalendarCaptionLayout.dropdown,
        allowDeselection: false,
        onChanged: (date) {
          if (date != null) onChanged(date);
        },
      ),
    );
  }
}

class _TextField extends StatelessWidget {
  const _TextField({
    required this.label,
    required this.controller,
    this.focusNode,
    this.autofocus = false,
    this.kind = FieldKind.text,
    this.minLines = 1,
    this.maxLines = 1,
    this.textInputAction,
    required this.onChanged,
    this.onEditingComplete,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool autofocus;
  final FieldKind kind;
  final int minLines;
  final int maxLines;
  final TextInputAction? textInputAction;
  final ValueChanged<String> onChanged;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return LabeledFieldDesktop(
      label: label,
      child: MergeSemantics(
        child: Semantics(
          label: label,
          child: ShadInput(
            controller: controller,
            focusNode: focusNode,
            autofocus: autofocus,
            enableSuggestions: kind.isProse,
            autocorrect: kind.isProse,
            keyboardType: kind.keyboard,
            textCapitalization: kind.capitalization,
            minLines: minLines,
            maxLines: maxLines,
            textInputAction: textInputAction,
            onChanged: onChanged,
            onEditingComplete: onEditingComplete,
            onSubmitted: onSubmitted,
          ),
        ),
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
    return OverflowBar(
      alignment: viewModel.isNew
          ? MainAxisAlignment.end
          : MainAxisAlignment.spaceBetween,
      overflowAlignment: OverflowBarAlignment.end,
      spacing: 8,
      overflowSpacing: 8,
      children: [
        if (!viewModel.isNew)
          ShadButton.outline(
            foregroundColor: ShadTheme.of(context).colorScheme.destructive,
            hoverForegroundColor: ShadTheme.of(
              context,
            ).colorScheme.destructive,
            leading: const Icon(LucideIcons.trash2, size: 16),
            onPressed: form.remove,
            child: Text(l10n.fieldRemoveAction),
          ),
        OverflowBar(
          spacing: 8,
          overflowSpacing: 8,
          overflowAlignment: OverflowBarAlignment.end,
          children: [
            ShadButton.outline(
              onPressed: form.cancel,
              child: Text(l10n.cancelAction),
            ),
            ShadButton(
              enabled: viewModel.canSubmit,
              trailing: const Icon(LucideIcons.cornerDownLeft, size: 12),
              onPressed: form.submit,
              child: Text(
                viewModel.isNew ? l10n.addFieldAction : l10n.doneAction,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
