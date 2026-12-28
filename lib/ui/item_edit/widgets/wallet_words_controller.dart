import 'package:flutter/widgets.dart';

import '../view_models/wallet_words_viewmodel.dart';

/// Edits all the words as one text with a space between them, and shows only
/// the word with the caret.
///
/// With a text field for each word, the keyboard would have to connect to
/// another field after every space, and letters typed meanwhile would be lost.
class WalletWordsController extends TextEditingController {
  WalletWordsController(this._words) {
    _show(0);
    _words.addListener(_onWordsChange);
  }

  static final _whitespace = RegExp(r'\s+');

  final WalletWordsViewModel _words;

  /// The value before the user's next change.
  TextEditingValue _last = TextEditingValue.empty;
  int _index = 0;
  bool _isUpdating = false;

  /// The word with the caret.
  int get index => _index;

  /// The text if the word at [index] were [word].
  String textWith(int index, String word) {
    final words = _last.text.split(' ');
    if (index < words.length) words[index] = word;
    return words.join(' ');
  }

  /// Moves the caret to the end of the word at [index].
  void goTo(int index) {
    _show(index);
    notifyListeners();
  }

  @override
  set value(TextEditingValue newValue) {
    super.value = _isUpdating ? newValue : _edited(newValue);
  }

  /// What a change by the user leads to. Plain typing is returned as it is, so
  /// that the keyboard never has to be corrected.
  TextEditingValue _edited(TextEditingValue value) {
    _isUpdating = true;
    try {
      final result = value.text == _last.text
          ? _selected(value)
          : _typed(value);
      _last = result;
      return result;
    } finally {
      _isUpdating = false;
    }
  }

  TextEditingValue _selected(TextEditingValue value) {
    final selection = value.selection;
    if (!selection.isValid) return value;
    if (!selection.isCollapsed &&
        selection.start == 0 &&
        selection.end == value.text.length) {
      // Selecting everything selects the word.
      final (start, end) = _range(value.text, _index);
      return value.copyWith(
        selection: TextSelection(baseOffset: start, extentOffset: end),
      );
    }
    _index = _indexAt(value.text, selection.extentOffset);
    final (start, end) = _range(value.text, _index);
    final base = selection.baseOffset.clamp(start, end);
    // Never selects more than one word.
    return base == selection.baseOffset
        ? value
        : value.copyWith(selection: selection.copyWith(baseOffset: base));
  }

  TextEditingValue _typed(TextEditingValue value) {
    final (start, end) = _range(_last.text, _index);
    final before = _last.text.substring(0, start);
    final word = _last.text.substring(start, end);
    final after = _last.text.substring(end);
    final text = value.text;

    if (text.length < before.length + after.length ||
        !text.startsWith(before) ||
        !text.endsWith(after)) {
      // The space next to the word was deleted. Going back from the start of a
      // word leads to the one before it.
      final goesBack =
          text.length < _last.text.length && !text.startsWith(before);
      return _valueAt(goesBack && _index > 0 ? _index - 1 : _index);
    }

    final typed = text.substring(start, text.length - after.length);
    if (!typed.contains(_whitespace)) {
      _words.setWord(_index, typed);
      return value;
    }
    final isFinished =
        word.isNotEmpty && typed.replaceAll(_whitespace, '') == word;
    final next = isFinished
        ? (_index + 1).clamp(0, _words.count - 1)
        : _words.setWord(_index, typed);
    final result = _valueAt(next);
    return result.text == text && result.selection == value.selection
        ? value
        : result;
  }

  void _onWordsChange() {
    if (_isUpdating) return;
    final index = _index.clamp(0, _words.count - 1);
    if (index != _index || _textFor(index) != text) _show(index);
  }

  void _show(int index) {
    _isUpdating = true;
    _last = _valueAt(index);
    value = _last;
    _isUpdating = false;
  }

  TextEditingValue _valueAt(int index) {
    _index = index;
    final text = _textFor(index);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: _range(text, index).$2),
    );
  }

  /// Every word up to the last one, or up to [index] if that is further.
  String _textFor(int index) {
    var last = _words.count - 1;
    while (last > index && _words.wordAt(last).isEmpty) {
      last--;
    }
    return [for (var i = 0; i <= last; i++) _words.wordAt(i)].join(' ');
  }

  static int _indexAt(String text, int offset) =>
      ' '.allMatches(text.substring(0, offset)).length;

  static (int start, int end) _range(String text, int index) {
    var start = 0;
    for (var i = 0; i < index; i++) {
      start = text.indexOf(' ', start) + 1;
    }
    final end = text.indexOf(' ', start);
    return (start, end < 0 ? text.length : end);
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final (start, end) = _range(text, _index);
    // Too small to see, but not zero: the caret needs text next to it.
    const hidden = TextStyle(fontSize: 0.001, color: Color(0x00000000));
    return TextSpan(
      style: style,
      children: [
        if (start > 0) TextSpan(text: text.substring(0, start), style: hidden),
        TextSpan(text: text.substring(start, end)),
        if (end < text.length)
          TextSpan(text: text.substring(end), style: hidden),
      ],
    );
  }

  @override
  void dispose() {
    _words.removeListener(_onWordsChange);
    super.dispose();
  }
}
