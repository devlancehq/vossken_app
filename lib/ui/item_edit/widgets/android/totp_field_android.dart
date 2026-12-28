import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/item/item_icon.dart';
import '../../../../l10n/l10n.dart';
import '../../../../utils/result.dart';
import '../../../core/field_values.dart';
import '../../../core/item_icons.dart';
import '../../../core/themes/fonts.dart';
import '../../../core/ui/android/countdown_ring_android.dart';
import '../../../core/ui/android/visibility_button_android.dart';
import '../../../core/ui/field_line.dart';
import '../../view_models/totp_setup_viewmodel.dart';
import '../field_form.dart';
import '../field_text.dart';

/// A setup key to scan, paste or type, with the code it makes now.
class TotpFieldAndroid extends StatelessWidget {
  const TotpFieldAndroid({super.key, required this.form, required this.totp});

  final FieldFormState form;
  final TotpSetupViewModel totp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final kind = form.kind;
    final viewModel = form.viewModel;
    final copyFailed = totp.copyCode.result is Error<void>;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: form.value,
          focusNode: form.valueFocus,
          autofocus: true,
          obscureText: viewModel.obscured,
          enableSuggestions: false,
          autocorrect: false,
          keyboardType: kind.keyboard,
          textInputAction: TextInputAction.done,
          onChanged: viewModel.setValue,
          // The default closes the keyboard even when the key is wrong.
          onEditingComplete: form.submit,
          decoration: InputDecoration(
            labelText: l10n.totpKey,
            helperText: l10n.totpKeyHelp,
            helperMaxLines: 3,
            errorText: totpErrorText(l10n, totp),
            errorMaxLines: 4,
            prefixIcon: Icon(ItemIcon.key.android),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                VisibilityButtonAndroid(
                  label: l10n.totpKeyInText,
                  obscured: viewModel.obscured,
                  onPressed: viewModel.toggleObscured,
                ),
                IconButton(
                  onPressed: () => unawaited(form.scan()),
                  tooltip: l10n.scanAction,
                  icon: const Icon(Icons.qr_code_scanner),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _CodeCard(totp: totp),
        if (viewModel.isNew || copyFailed)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Semantics(
              liveRegion: copyFailed,
              child: Text(
                copyFailed ? l10n.errorClipboard : l10n.totpCodeHelp,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: copyFailed ? colors.error : colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CodeCard extends StatelessWidget {
  const _CodeCard({required this.totp});

  final TotpSetupViewModel totp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final code = totp.code;
    return Material(
      color: colors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: 16,
          end: code == null ? 16 : 8,
        ),
        child: FieldLine(
          height: 72,
          gap: 16,
          icon: Icon(ItemIcon.totp.android, size: 24, color: colors.primary),
          text: Padding(
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    l10n.totpCode,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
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
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: code == null ? colors.onSurfaceVariant : null,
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
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: CountdownRingAndroid(
                  period: totp.period,
                  seconds: totp.codeChangesIn,
                ),
              ),
              VisibilityButtonAndroid(
                label: l10n.totpCodeInText,
                obscured: totp.codeObscured,
                onPressed: totp.toggleCodeObscured,
              ),
              IconButton(
                onPressed: () => unawaited(totp.copyCode.execute()),
                tooltip: totp.isCodeCopied
                    ? l10n.fieldCopied
                    : l10n.fieldCopyAction(l10n.totpCodeInText),
                icon: Icon(
                  totp.isCodeCopied ? Icons.check : Icons.content_copy,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
