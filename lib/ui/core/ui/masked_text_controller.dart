import 'package:flutter/widgets.dart';

/// Shows dots instead of the text while [obscured].
///
/// For secrets that can have several lines, such as private keys. A field with
/// `obscureText` has a single line and removes the line breaks of what is
/// pasted.
class MaskedTextController extends TextEditingController {
  MaskedTextController({super.text, this._obscured = true});

  /// One dot for each code unit, so that the caret stays in the right place.
  static final _characters = RegExp('[^\n]');

  bool _obscured;

  bool get obscured => _obscured;

  set obscured(bool value) {
    if (value == _obscured) return;
    _obscured = value;
    notifyListeners();
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) => _obscured
      ? TextSpan(style: style, text: text.replaceAll(_characters, '•'))
      : super.buildTextSpan(
          context: context,
          style: style,
          withComposing: withComposing,
        );
}
