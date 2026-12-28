import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/colors.dart';
import '../../view_models/wallet_words_viewmodel.dart';
import '../field_form.dart';
import '../field_text.dart';
import '../wallet_words_grid.dart';

/// The words of a crypto wallet to paste or type.
class WalletWordsFieldAndroid extends StatelessWidget {
  const WalletWordsFieldAndroid({
    super.key,
    required this.form,
    required this.words,
  });

  final FieldFormState form;
  final WalletWordsViewModel words;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final hasPasteError = words.pasteError != null;
    final help = walletWordsHelp(
      l10n,
      words,
      correctHelp: l10n.walletWordsCorrectHelp,
    );
    final helpStyle = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.tonalIcon(
          style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
          onPressed: form.pasteWords,
          icon: const Icon(Icons.content_paste),
          label: Text(
            words.pastedCount == null
                ? l10n.walletWordsPaste
                : l10n.walletWordsPasteAgain,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Semantics(
            liveRegion: true,
            child: Text(
              walletWordsPasteText(l10n, words),
              style: helpStyle?.copyWith(
                color: hasPasteError ? colors.error : null,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final length in WalletWordsLength.values)
              ChoiceChip(
                label: Text(walletWordsLengthText(l10n, length)),
                selected: words.length == length,
                onSelected: (_) => words.setLength(length),
              ),
          ],
        ),
        if (words.length == WalletWordsLength.other)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.walletWordsOtherCount,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  onPressed: words.canRemoveWord
                      ? () => words.setOtherCount(words.count - 1)
                      : null,
                  tooltip: l10n.walletWordsFewer,
                  icon: const Icon(Icons.remove),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 32),
                  child: Text(
                    '${words.count}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: words.canAddWord
                      ? () => words.setOtherCount(words.count + 1)
                      : null,
                  tooltip: l10n.walletWordsMore,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: WalletWordsGrid(
              words: words,
              focusNode: form.valueFocus,
              onSubmitted: form.submit,
              style: WalletWordsGridStyle(
                boxColor: colors.surfaceContainerHighest,
                focusColor: colors.primary,
                warningColor: context.vossken.warning,
                textColor: colors.onSurface,
                numberColor: colors.onSurfaceVariant,
                menuDecoration: BoxDecoration(
                  color: colors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: kElevationToShadow[3],
                ),
                boxHeight: 40,
                radius: 8,
              ),
              buildField: (context, field) => TextField(
                controller: field.controller,
                focusNode: field.focusNode,
                autofocus: field.autofocus,
                style: field.style,
                enableSuggestions: false,
                autocorrect: false,
                enableIMEPersonalizedLearning: false,
                keyboardType: form.kind.keyboard,
                textInputAction: TextInputAction.next,
                onEditingComplete: field.onSubmitted,
                decoration: const InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            help.text,
            style: helpStyle?.copyWith(
              color: help.isWarning ? context.vossken.warning : null,
            ),
          ),
        ),
      ],
    );
  }
}
