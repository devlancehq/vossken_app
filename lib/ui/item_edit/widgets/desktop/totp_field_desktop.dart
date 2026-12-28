import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/item/item_icon.dart';
import '../../../../l10n/l10n.dart';
import '../../../../utils/result.dart';
import '../../../core/field_values.dart';
import '../../../core/item_icons.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/themes/fonts.dart';
import '../../../core/ui/desktop/action_button_desktop.dart';
import '../../../core/ui/desktop/countdown_desktop.dart';
import '../../../core/ui/desktop/password_field_desktop.dart';
import '../../../core/ui/field_line.dart';
import '../../view_models/totp_setup_viewmodel.dart';
import '../field_form.dart';
import '../field_text.dart';

/// A setup key to scan, paste or type, with the code it makes now.
class TotpFieldDesktop extends StatelessWidget {
  const TotpFieldDesktop({super.key, required this.form, required this.totp});

  final FieldFormState form;
  final TotpSetupViewModel totp;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    final copyFailed = totp.copyCode.result is Error<void>;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PasswordFieldDesktop(
          label: l10n.totpKey,
          secretName: l10n.totpKeyInText,
          help: l10n.totpKeyHelpDesktop,
          error: totpErrorText(l10n, totp),
          controller: form.value,
          focusNode: form.valueFocus,
          autofocus: true,
          keyboardType: form.kind.keyboard,
          obscured: viewModel.obscured,
          onToggleObscured: viewModel.toggleObscured,
          onChanged: viewModel.setValue,
          onSubmitted: (_) => form.submit(),
        ),
        const SizedBox(height: 16),
        _ScanMenu(form: form),
        const SizedBox(height: 16),
        _CodeCard(totp: totp),
        if (viewModel.isNew || copyFailed)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              liveRegion: copyFailed,
              child: Text(
                copyFailed ? l10n.errorClipboard : l10n.totpCodeHelp,
                style: DesktopTheme.captionStyle(context).copyWith(
                  color: copyFailed
                      ? ShadTheme.of(context).colorScheme.destructive
                      : null,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ScanMenu extends StatefulWidget {
  const _ScanMenu({required this.form});

  final FieldFormState form;

  @override
  State<_ScanMenu> createState() => _ScanMenuState();
}

class _ScanMenuState extends State<_ScanMenu> {
  final _controller = ShadContextMenuController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textScaler = MediaQuery.textScalerOf(context);
    return ShadContextMenu(
      controller: _controller,
      constraints: const BoxConstraints(minWidth: 230),
      anchor: const ShadAnchor(
        childAlignment: Alignment.topCenter,
        overlayAlignment: Alignment.bottomCenter,
        offset: Offset(0, 4),
      ),
      items: [
        ShadContextMenuItem(
          height: textScaler.scale(32),
          leading: const Icon(LucideIcons.appWindow, size: 16),
          onPressed: () => unawaited(widget.form.scanScreen()),
          child: Text(l10n.scanScreenAction),
        ),
        ShadContextMenuItem(
          height: textScaler.scale(32),
          leading: const Icon(LucideIcons.image, size: 16),
          onPressed: () => unawaited(widget.form.scanImage()),
          child: Text(l10n.scanImageAction),
        ),
      ],
      child: ShadButton.outline(
        width: double.infinity,
        height: textScaler.scale(40),
        leading: const Icon(LucideIcons.scanQrCode, size: 16),
        onPressed: _controller.toggle,
        child: Flexible(
          child: Text(
            l10n.scanActionDesktop,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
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
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final code = totp.code;
    return Container(
      padding: EdgeInsetsDirectional.only(
        start: 16,
        end: code == null ? 16 : 8,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: FieldLine(
        height: 63,
        gap: 14,
        icon: Icon(
          ItemIcon.totp.desktop,
          size: 20,
          color: colors.mutedForeground,
        ),
        text: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.5),
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(l10n.totpCode, style: DesktopTheme.captionStyle(context)),
                Text(
                  code == null
                      ? l10n.totpCodeMissing
                      : totp.codeObscured
                      ? maskedCode
                      : formatCode(code),
                  semanticsLabel: code != null && totp.codeObscured
                      ? l10n.fieldHiddenValue
                      : null,
                  style: theme.textTheme.muted.copyWith(
                    color: code == null
                        ? colors.mutedForeground
                        : colors.foreground,
                    fontFamily: code == null ? null : VosskenFonts.mono,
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
              child: CountdownDesktop(
                period: totp.period,
                seconds: totp.codeChangesIn,
              ),
            ),
            ActionButtonDesktop(
              label: totp.codeObscured
                  ? l10n.showSecret(l10n.totpCodeInText)
                  : l10n.hideSecret(l10n.totpCodeInText),
              icon: totp.codeObscured ? LucideIcons.eye : LucideIcons.eyeOff,
              onPressed: totp.toggleCodeObscured,
            ),
            const SizedBox(width: 8),
            ActionButtonDesktop(
              label: totp.isCodeCopied
                  ? l10n.fieldCopied
                  : l10n.fieldCopyAction(l10n.totpCodeInText),
              icon: totp.isCodeCopied ? LucideIcons.check : LucideIcons.copy,
              onPressed: () => unawaited(totp.copyCode.execute()),
            ),
          ],
        ],
      ),
    );
  }
}
