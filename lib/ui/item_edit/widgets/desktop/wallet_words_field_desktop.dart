import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../view_models/wallet_words_viewmodel.dart';
import '../field_form.dart';
import '../field_text.dart';
import '../wallet_words_grid.dart';

/// The words of a crypto wallet to paste or type.
class WalletWordsFieldDesktop extends StatelessWidget {
  const WalletWordsFieldDesktop({
    super.key,
    required this.form,
    required this.words,
  });

  final FieldFormState form;
  final WalletWordsViewModel words;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final caption = DesktopTheme.captionStyle(context);
    final help = walletWordsHelp(
      l10n,
      words,
      correctHelp: l10n.walletWordsCorrectHelpDesktop,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 12,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: ShadButton.outline(
                  size: ShadButtonSize.sm,
                  leading: const Icon(LucideIcons.clipboardPaste, size: 16),
                  onPressed: form.pasteWords,
                  child: Text(
                    words.pastedCount == null
                        ? l10n.walletWordsPaste
                        : l10n.walletWordsPasteAgain,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  walletWordsPasteText(l10n, words),
                  style: caption.copyWith(
                    color: words.pasteError == null
                        ? null
                        : colors.destructive,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _LengthTabs(words: words),
        const SizedBox(height: 12),
        if (words.length == WalletWordsLength.other) ...[
          _CountRow(words: words),
          const SizedBox(height: 12),
        ],
        WalletWordsGrid(
          words: words,
          focusNode: form.valueFocus,
          autofocus: true,
          onSubmitted: form.submit,
          style: WalletWordsGridStyle(
            boxColor: colors.background,
            borderColor: colors.border,
            focusColor: colors.ring,
            warningColor: context.vossken.warning,
            textColor: colors.foreground,
            numberColor: colors.mutedForeground,
            menuDecoration: BoxDecoration(
              color: colors.popover,
              border: Border.all(color: colors.border),
              borderRadius: BorderRadius.circular(6),
              boxShadow: ShadShadows.md,
            ),
            boxHeight: 32,
            radius: 6,
            hasPaddedNumbers: true,
            opensMenuUp: false,
          ),
          buildField: (context, field) => ShadInput(
            controller: field.controller,
            focusNode: field.focusNode,
            // The same group as the boxes, so that they aren't outside.
            groupId: EditableText,
            autofocus: field.autofocus,
            style: field.style,
            padding: EdgeInsets.zero,
            decoration: ShadDecoration.none,
            enableSuggestions: false,
            autocorrect: false,
            keyboardType: form.kind.keyboard,
            textInputAction: TextInputAction.next,
            onEditingComplete: field.onSubmitted,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          help.text,
          style: caption.copyWith(
            color: help.isWarning ? context.vossken.warning : null,
          ),
        ),
      ],
    );
  }
}

class _LengthTabs extends StatelessWidget {
  const _LengthTabs({required this.words});

  final WalletWordsViewModel words;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const lengths = WalletWordsLength.values;
    return LayoutBuilder(
      builder: (context, constraints) => ShadTabs<WalletWordsLength>(
        value: words.length,
        gap: 0,
        onChanged: words.setLength,
        tabs: [
          for (final length in lengths)
            ShadTab(
              value: length,
              height: MediaQuery.textScalerOf(context).scale(32),
              // Large text gets smaller instead of cut off.
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth / lengths.length - 32,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(walletWordsLengthText(l10n, length)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CountRow extends StatelessWidget {
  const _CountRow({required this.words});

  final WalletWordsViewModel words;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    final style = theme.textTheme.small.copyWith(
      color: theme.colorScheme.foreground,
    );

    Widget button(IconData icon, String label, VoidCallback? onPressed) =>
        Semantics(
          label: label,
          child: ShadIconButton.outline(
            width: 32,
            height: 32,
            enabled: onPressed != null,
            icon: Icon(icon, size: 16),
            onPressed: onPressed,
          ),
        );

    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Text(
            l10n.walletWordsOtherCount,
            style: style,
          ),
        ),
        button(
          LucideIcons.minus,
          l10n.walletWordsFewer,
          words.canRemoveWord
              ? () => words.setOtherCount(words.count - 1)
              : null,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 24),
          child: Text(
            '${words.count}',
            textAlign: TextAlign.center,
            style: style,
          ),
        ),
        button(
          LucideIcons.plus,
          l10n.walletWordsMore,
          words.canAddWord ? () => words.setOtherCount(words.count + 1) : null,
        ),
      ],
    );
  }
}
