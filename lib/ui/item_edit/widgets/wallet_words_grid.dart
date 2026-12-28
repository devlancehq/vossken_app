import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../l10n/l10n.dart';
import '../../core/themes/fonts.dart';
import '../view_models/wallet_words_viewmodel.dart';
import 'wallet_words_controller.dart';

/// How a [WalletWordsGrid] looks on a platform.
class WalletWordsGridStyle {
  const WalletWordsGridStyle({
    required this.boxColor,
    this.borderColor,
    required this.focusColor,
    required this.warningColor,
    required this.textColor,
    required this.numberColor,
    required this.menuDecoration,
    required this.boxHeight,
    required this.radius,
    this.hasPaddedNumbers = false,
    this.opensMenuUp = true,
  });

  final Color boxColor;
  final Color? borderColor;
  final Color focusColor;

  /// For a word that can't be right.
  final Color warningColor;
  final Color textColor;
  final Color numberColor;

  /// Around the suggestions.
  final BoxDecoration menuDecoration;
  final double boxHeight;
  final double radius;

  /// Writes 01 instead of 1.
  final bool hasPaddedNumbers;

  /// Shows the suggestions above the box, away from an on-screen keyboard.
  final bool opensMenuUp;
}

/// What the platform's text field for the words needs.
typedef WalletWordField = ({
  TextEditingController controller,
  FocusNode focusNode,
  bool autofocus,
  TextStyle style,
  VoidCallback onSubmitted,
});

/// An English word for the word at [index].
typedef _Suggestion = ({int index, String word});

/// A numbered box for each word, with suggestions while typing. [buildField]
/// draws the platform's text field without a border. There is only one, which
/// lies over the box of the word with the caret.
class WalletWordsGrid extends StatefulWidget {
  const WalletWordsGrid({
    super.key,
    required this.words,
    required this.style,
    required this.focusNode,
    this.autofocus = false,
    required this.onSubmitted,
    required this.buildField,
  });

  final WalletWordsViewModel words;
  final WalletWordsGridStyle style;
  final FocusNode focusNode;
  final bool autofocus;

  /// The user is done with the last word.
  final VoidCallback onSubmitted;
  final Widget Function(BuildContext context, WalletWordField field)
  buildField;

  @override
  State<WalletWordsGrid> createState() => _WalletWordsGridState();
}

class _WalletWordsGridState extends State<WalletWordsGrid> {
  static const _gap = 8.0;
  static const _fontSize = 13.0;
  static const _numberSize = 11.0;

  /// Between the number and the word.
  static const _numberGap = 6.0;
  static const _padding = EdgeInsetsDirectional.only(start: 8, end: 4);

  /// The width of a character compared to the font size.
  static const _characterWidth = 0.6;

  late final _controller = WalletWordsController(_words);

  /// The word that the suggestions are for.
  int? _suggestedFor;

  WalletWordsViewModel get _words => widget.words;
  FocusNode get _focusNode => widget.focusNode;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onCaretChange);
    _focusNode.addListener(_onCaretChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onCaretChange);
    _controller.dispose();
    super.dispose();
  }

  void _onCaretChange() {
    _words.setFocused(_focusNode.hasFocus ? _controller.index : null);
    setState(() {});
  }

  void _goTo(int index) {
    _controller.goTo(index);
    _focusNode.requestFocus();
  }

  void _onSubmitted(VoidCallback selectSuggestion) {
    final index = _controller.index;
    if (_suggestedFor == index) selectSuggestion();
    if (index + 1 < _words.count) {
      _goTo(index + 1);
    } else {
      widget.onSubmitted();
    }
  }

  /// Tab leads to the next word, and leaves only after the last one.
  KeyEventResult _onKeyEvent(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent || event.logicalKey != LogicalKeyboardKey.tab) {
      return KeyEventResult.ignored;
    }
    final index =
        _controller.index +
        (HardwareKeyboard.instance.isShiftPressed ? -1 : 1);
    if (index < 0 || index >= _words.count) return KeyEventResult.ignored;
    _goTo(index);
    return KeyEventResult.handled;
  }

  Iterable<_Suggestion> _suggestions(TextEditingValue _) {
    final index = _controller.index;
    _suggestedFor = index;
    return [
      for (final word in _words.suggestions(_words.wordAt(index)))
        (index: index, word: word),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final numberWidth = scaler.scale(_numberSize) * _characterWidth * 2;
    // The longest words have eight letters.
    final minWidth =
        numberWidth + scaler.scale(_fontSize) * _characterWidth * 8 + 18;
    final height = math.max(
      widget.style.boxHeight,
      scaler.scale(_fontSize) * 1.5 + 8,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = ((constraints.maxWidth + _gap) / (minWidth + _gap))
            .floor()
            .clamp(1, 3);
        final width = (constraints.maxWidth - _gap * (columns - 1)) / columns;
        final rows = (_words.count / columns).ceil();

        Widget place(int index, {Key? key, required Widget child}) =>
            PositionedDirectional(
              key: key,
              start: index % columns * (width + _gap),
              top: index ~/ columns * (height + _gap),
              width: width,
              height: height,
              child: child,
            );

        // Going to another word must not close the keyboard.
        return TextFieldTapRegion(
          child: SizedBox(
            height: rows * (height + _gap) - _gap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (var i = 0; i < _words.count; i++)
                  place(i, key: ValueKey(i), child: _box(i, numberWidth)),
                place(
                  _controller.index,
                  key: const ValueKey('field'),
                  child: _field(numberWidth),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  TextStyle _wordStyle(int index) => TextStyle(
    fontFamily: VosskenFonts.mono,
    fontSize: _fontSize,
    height: 1.4,
    letterSpacing: 0,
    color: _words.isUnknown(index)
        ? widget.style.warningColor
        : widget.style.textColor,
  );

  Widget _box(int index, double numberWidth) {
    final style = widget.style;
    final hasField = index == _controller.index;
    final isFocused = hasField && _focusNode.hasFocus;
    final radius = BorderRadius.circular(style.radius);
    final number = '${index + 1}';
    final borderColor = isFocused
        ? style.focusColor
        : _words.isUnknown(index)
        ? style.warningColor
        : style.borderColor;

    final box = Container(
      padding: _padding,
      decoration: BoxDecoration(color: style.boxColor, borderRadius: radius),
      // Above the box, so that nothing moves with its width.
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: borderColor == null
            ? null
            : Border.all(color: borderColor, width: isFocused ? 2 : 1),
      ),
      child: Row(
        spacing: _numberGap,
        children: [
          SizedBox(
            width: numberWidth,
            child: Text(
              style.hasPaddedNumbers ? number.padLeft(2, '0') : number,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontFamily: VosskenFonts.mono,
                fontSize: _numberSize,
                color: style.numberColor,
              ),
            ),
          ),
          // The field draws its own word.
          if (!hasField)
            Expanded(
              child: Text(
                _words.wordAt(index),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.clip,
                style: _wordStyle(index),
              ),
            ),
        ],
      ),
    );
    if (hasField) return ExcludeSemantics(child: box);
    return Semantics(
      container: true,
      textField: true,
      label: context.l10n.walletWordLabel(index + 1),
      value: _words.wordAt(index),
      onTap: () => _goTo(index),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _goTo(index),
        child: MouseRegion(cursor: SystemMouseCursors.text, child: box),
      ),
    );
  }

  Widget _field(double numberWidth) {
    final index = _controller.index;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKeyEvent,
      child: RawAutocomplete<_Suggestion>(
        textEditingController: _controller,
        focusNode: _focusNode,
        optionsViewOpenDirection: widget.style.opensMenuUp
            ? OptionsViewOpenDirection.up
            : OptionsViewOpenDirection.down,
        displayStringForOption: (option) =>
            _controller.textWith(option.index, option.word),
        optionsBuilder: _suggestions,
        onSelected: (option) {
          if (option.index + 1 < _words.count) _goTo(option.index + 1);
        },
        optionsViewBuilder: (context, onSelected, options) =>
            options.first.index == _controller.index
            ? _Suggestions(
                options: options.toList(),
                onSelected: onSelected,
                style: widget.style,
              )
            : const SizedBox.shrink(),
        fieldViewBuilder: (context, controller, focusNode, selectSuggestion) =>
            Semantics(
              container: true,
              textField: true,
              focused: focusNode.hasFocus,
              label: context.l10n.walletWordLabel(index + 1),
              value: _words.wordAt(index),
              onTap: focusNode.requestFocus,
              // The field would read out every word.
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: focusNode.requestFocus,
                child: Padding(
                  padding: _padding.add(
                    EdgeInsetsDirectional.only(
                      start: numberWidth + _numberGap,
                    ),
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: widget.buildField(context, (
                      controller: controller,
                      focusNode: focusNode,
                      autofocus: widget.autofocus,
                      style: _wordStyle(index),
                      onSubmitted: () => _onSubmitted(selectSuggestion),
                    )),
                  ),
                ),
              ),
            ),
      ),
    );
  }
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({
    required this.options,
    required this.onSelected,
    required this.style,
  });

  final List<_Suggestion> options;
  final ValueChanged<_Suggestion> onSelected;
  final WalletWordsGridStyle style;

  @override
  Widget build(BuildContext context) {
    final highlighted = AutocompleteHighlightedOption.of(context);
    return Align(
      alignment: style.opensMenuUp
          ? AlignmentDirectional.bottomStart
          : AlignmentDirectional.topStart,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: DecoratedBox(
          decoration: style.menuDecoration,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, option) in options.indexed)
                Semantics(
                  button: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelected(option),
                    child: Container(
                      constraints: BoxConstraints(minHeight: style.boxHeight),
                      alignment: AlignmentDirectional.centerStart,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: index == highlighted ? style.boxColor : null,
                        borderRadius: BorderRadius.circular(style.radius),
                      ),
                      child: Text(
                        option.word,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontFamily: VosskenFonts.mono,
                          fontSize: _WalletWordsGridState._fontSize,
                          color: style.textColor,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
