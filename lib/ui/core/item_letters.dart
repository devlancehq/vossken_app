import 'package:flutter/widgets.dart';

/// The two capital letters that stand for an item: the first ones of its
/// first two words, or the first two of a single word. Digits count as
/// letters. Null when the name has none.
String? itemLetters(String name) {
  final words = [
    for (final word in name.split(RegExp(r'\s+')))
      if (word.characters.where(_isLetter) case final letters
          when letters.isNotEmpty)
        letters,
  ];
  return switch (words) {
    [] => null,
    [final word] => word.take(2).join().toUpperCase(),
    [final first, final second, ...] =>
      (first.first + second.first).toUpperCase(),
  };
}

final _letter = RegExp(r'^[\p{L}\p{N}]', unicode: true);

bool _isLetter(String character) => _letter.hasMatch(character);
