import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../view_models/wallet_words_viewmodel.dart';
import '../field_form.dart';
import '../field_text.dart';
import '../wallet_words_grid.dart';

/// The words of a crypto wallet to paste or type.
class WalletWordsFieldIos extends StatelessWidget {
  const WalletWordsFieldIos({
    super.key,
    required this.form,
    required this.words,
  });

  final FieldFormState form;
  final WalletWordsViewModel words;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = CupertinoTheme.of(context);
    final helpColor = IosTheme.supportingText.resolveFrom(context);
    final warning = context.vosskenIos.warning;
    final card = CupertinoColors.secondarySystemGroupedBackground.resolveFrom(
      context,
    );
    final help = walletWordsHelp(
      l10n,
      words,
      correctHelp: l10n.walletWordsCorrectHelp,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CupertinoButton.tinted(
          minimumSize: const Size(44, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          onPressed: form.pasteWords,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const Icon(CupertinoIcons.doc_on_clipboard, size: 22),
              Flexible(
                child: Text(
                  words.pastedCount == null
                      ? l10n.walletWordsPaste
                      : l10n.walletWordsPasteAgain,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          liveRegion: true,
          child: SectionCaptionIos(
            walletWordsPasteText(l10n, words),
            color: words.pasteError == null
                ? helpColor
                : CupertinoColors.systemRed.resolveFrom(context),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final length in WalletWordsLength.values)
              _Pill(
                label: walletWordsLengthText(l10n, length),
                isSelected: words.length == length,
                onPressed: () => words.setLength(length),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (words.length == WalletWordsLength.other) ...[
          _CountRow(words: words, color: card),
          const SizedBox(height: 16),
        ],
        DecoratedBox(
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: WalletWordsGrid(
              words: words,
              focusNode: form.valueFocus,
              onSubmitted: form.submit,
              style: WalletWordsGridStyle(
                boxColor: CupertinoColors.tertiarySystemFill.resolveFrom(
                  context,
                ),
                focusColor: theme.primaryColor,
                warningColor: warning,
                textColor: CupertinoColors.label.resolveFrom(context),
                numberColor: CupertinoColors.secondaryLabel.resolveFrom(
                  context,
                ),
                menuDecoration: BoxDecoration(
                  color: CupertinoColors.tertiarySystemBackground.resolveFrom(
                    context,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                boxHeight: 40,
                radius: 8,
              ),
              buildField: (context, field) => CupertinoTextField.borderless(
                controller: field.controller,
                focusNode: field.focusNode,
                autofocus: field.autofocus,
                style: field.style,
                padding: EdgeInsets.zero,
                enableSuggestions: false,
                autocorrect: false,
                keyboardType: form.kind.keyboard,
                textInputAction: TextInputAction.next,
                onEditingComplete: field.onSubmitted,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        SectionCaptionIos(
          help.text,
          color: help.isWarning ? warning : helpColor,
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final color = isSelected
        ? theme.primaryColor
        : CupertinoColors.label.resolveFrom(context);
    return Semantics(
      selected: isSelected,
      child: CupertinoButton(
        color: isSelected
            ? theme.primaryColor.withValues(alpha: 0.18)
            : CupertinoColors.tertiarySystemFill.resolveFrom(context),
        borderRadius: BorderRadius.circular(17),
        minimumSize: const Size(44, 34),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        onPressed: () {
          HapticFeedback.selectionClick();
          onPressed();
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            if (isSelected)
              Icon(CupertinoIcons.checkmark, size: 14, color: color),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.subheadline.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountRow extends StatelessWidget {
  const _CountRow({required this.words, required this.color});

  final WalletWordsViewModel words;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = CupertinoTheme.of(context).textTheme.textStyle;

    Widget button(IconData icon, String label, VoidCallback? onPressed) =>
        CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size(46, 36),
          onPressed: onPressed,
          child: Icon(icon, size: 18, semanticLabel: label),
        );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 8, 6),
        child: Row(
          spacing: 12,
          children: [
            Expanded(child: Text(l10n.walletWordsOtherCount, style: style)),
            Text('${words.count}', style: style),
            DecoratedBox(
              decoration: BoxDecoration(
                color: CupertinoColors.tertiarySystemFill.resolveFrom(context),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  button(
                    CupertinoIcons.minus,
                    l10n.walletWordsFewer,
                    words.canRemoveWord
                        ? () => words.setOtherCount(words.count - 1)
                        : null,
                  ),
                  button(
                    CupertinoIcons.add,
                    l10n.walletWordsMore,
                    words.canAddWord
                        ? () => words.setOtherCount(words.count + 1)
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
