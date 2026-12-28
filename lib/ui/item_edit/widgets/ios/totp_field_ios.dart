import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../../../../domain/models/item/item_icon.dart';
import '../../../../l10n/l10n.dart';
import '../../../../utils/result.dart';
import '../../../core/field_values.dart';
import '../../../core/item_icons.dart';
import '../../../core/themes/fonts.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/field_line.dart';
import '../../../core/ui/ios/countdown_ring_ios.dart';
import '../../../core/ui/ios/labeled_field_ios.dart';
import '../../../core/ui/ios/password_field_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../../core/ui/ios/visibility_button_ios.dart';
import '../../view_models/totp_setup_viewmodel.dart';
import '../field_form.dart';
import '../field_text.dart';

/// A setup key to scan, paste or type, with the code it makes now.
class TotpFieldIos extends StatelessWidget {
  const TotpFieldIos({super.key, required this.form, required this.totp});

  final FieldFormState form;
  final TotpSetupViewModel totp;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = form.kind;
    final viewModel = form.viewModel;
    final error = totpErrorText(l10n, totp);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabeledFieldIos(
          label: l10n.totpKey,
          child: PasswordFieldIos(
            label: l10n.totpKey,
            secretName: l10n.totpKeyInText,
            // Cupertino has no key.
            icon: ItemIcon.key.ios,
            controller: form.value,
            focusNode: form.valueFocus,
            autofocus: true,
            keyboardType: kind.keyboard,
            obscured: viewModel.obscured,
            onToggleObscured: viewModel.toggleObscured,
            onChanged: viewModel.setValue,
            textInputAction: TextInputAction.done,
            onEditingComplete: form.submit,
            action: CupertinoButton(
              padding: EdgeInsets.zero,
              minimumSize: const Size(PasswordFieldIos.actionWidth, 44),
              onPressed: () => unawaited(form.scan()),
              child: Icon(
                CupertinoIcons.qrcode_viewfinder,
                size: 24,
                semanticLabel: l10n.scanAction,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        _Help(error ?? l10n.totpKeyHelp, isError: error != null),
        const SizedBox(height: 16),
        _CodeCard(totp: totp),
        if (viewModel.isNew || totp.copyCode.result is Error<void>) ...[
          const SizedBox(height: 6),
          totp.copyCode.result is Error<void>
              ? _Help(l10n.errorClipboard, isError: true)
              : _Help(l10n.totpCodeHelp),
        ],
      ],
    );
  }
}

class _Help extends StatelessWidget {
  const _Help(this.text, {this.isError = false});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: isError,
      child: Padding(
        // Lined up with the label above the field.
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: SectionCaptionIos(
          text,
          color:
              (isError ? CupertinoColors.systemRed : IosTheme.supportingText)
                  .resolveFrom(context),
        ),
      ),
    );
  }
}

class _CodeCard extends StatelessWidget {
  const _CodeCard({required this.totp});

  final TotpSetupViewModel totp;

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final l10n = context.l10n;
    final code = totp.code;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(
          context,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: 16,
          end: code == null ? 16 : 8,
        ),
        child: FieldLine(
          height: 66,
          gap: 12,
          icon: Icon(ItemIcon.totp.ios, size: 24, color: theme.primaryColor),
          text: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.5),
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 1,
                children: [
                  Text(
                    l10n.totpCode,
                    style: theme.textTheme.footnote.copyWith(color: secondary),
                  ),
                  Text(
                    code == null
                        ? l10n.totpCodeMissing
                        : totp.codeObscured
                        ? maskedCode
                        : formatCode(code),
                    semanticsLabel: code != null && totp.codeObscured
                        ? l10n.fieldHiddenValue
                        : null,
                    style: theme.textTheme.textStyle.copyWith(
                      height: 22 / 17,
                      color: code == null ? secondary : null,
                      fontFeatures: VosskenFonts.separateCharacters,
                    ),
                  ),
                ],
              ),
            ),
          ),
          trailing: [
            if (code != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: CountdownRingIos(
                  period: totp.period,
                  seconds: totp.codeChangesIn,
                ),
              ),
              VisibilityButtonIos(
                label: l10n.totpCodeInText,
                obscured: totp.codeObscured,
                onPressed: totp.toggleCodeObscured,
              ),
              CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: const Size.square(44),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  unawaited(totp.copyCode.execute());
                },
                child: Icon(
                  totp.isCodeCopied
                      ? CupertinoIcons.checkmark_alt
                      : CupertinoIcons.doc_on_doc,
                  size: 24,
                  semanticLabel: totp.isCodeCopied
                      ? l10n.fieldCopied
                      : l10n.fieldCopyAction(l10n.totpCodeInText),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
