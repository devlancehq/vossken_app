import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../l10n/l10n.dart';
import '../../core/themes/fonts.dart';

@immutable
class WordGridStyle {
  const WordGridStyle({
    required this.boxColor,
    this.borderColor,
    required this.textColor,
    required this.numberColor,
    required this.boxHeight,
    this.radius = 8,
    this.gap = 8,
    this.hasPaddedNumbers = false,
  });

  final Color boxColor;
  final Color? borderColor;
  final Color textColor;
  final Color numberColor;

  /// Grows with large text.
  final double boxHeight;
  final double radius;
  final double gap;

  /// Whether the first number is 01 instead of 1.
  final bool hasPaddedNumbers;
}

/// Numbered words in up to three columns, in reading order.
class WordGrid extends StatelessWidget {
  const WordGrid({super.key, required this.words, required this.style});

  final List<String> words;
  final WordGridStyle style;

  static const _fontSize = 13.0;
  static const _numberSize = 11.0;

  /// Of the monospaced font, per pixel of font size.
  static const _characterWidth = 0.6;
  static const _padding = 8.0;
  static const _numberGap = 6.0;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final numberWidth = scaler.scale(_numberSize) * _characterWidth * 2;
    // The longest words have eight letters.
    final minWidth =
        numberWidth +
        scaler.scale(_fontSize) * _characterWidth * 8 +
        _numberGap +
        2 * _padding;
    final height = math.max(
      style.boxHeight,
      scaler.scale(_fontSize) * 1.4 + 2 * _padding,
    );
    final gap = style.gap;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = ((constraints.maxWidth + gap) / (minWidth + gap))
            .floor()
            .clamp(1, 3);
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (index, word) in words.indexed)
              SizedBox(
                // Rounding must not push the last one to the next line.
                width: width - 0.01,
                height: height,
                child: _box(context, index, word, numberWidth),
              ),
          ],
        );
      },
    );
  }

  Widget _box(
    BuildContext context,
    int index,
    String word,
    double numberWidth,
  ) => Semantics(
    label: context.l10n.walletWordLabel(index + 1),
    value: word,
    excludeSemantics: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: style.boxColor,
        borderRadius: BorderRadius.circular(style.radius),
        border: switch (style.borderColor) {
          final color? => Border.all(color: color),
          null => null,
        },
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _padding),
        child: Row(
          spacing: _numberGap,
          children: [
            SizedBox(
              width: numberWidth,
              child: Text(
                '${index + 1}'.padLeft(style.hasPaddedNumbers ? 2 : 1, '0'),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.visible,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontFamily: VosskenFonts.mono,
                  fontSize: _numberSize,
                  letterSpacing: 0,
                  color: style.numberColor,
                ),
              ),
            ),
            Expanded(
              child: Text(
                word,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.clip,
                style: TextStyle(
                  fontFamily: VosskenFonts.mono,
                  fontSize: _fontSize,
                  height: 1.4,
                  letterSpacing: 0,
                  color: style.textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
