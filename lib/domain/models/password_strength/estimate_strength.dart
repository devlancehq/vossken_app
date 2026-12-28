import 'dart:math';

import 'password_strength.dart';

/// Estimates how hard [password] is to guess.
///
/// Finds the cheapest way to build the password from words, common
/// passwords, keyboard and alphabet runs, years, repeats and single
/// characters. It is only an estimate: it has no dictionary, so it takes
/// anything that looks like a word for one.
PasswordStrength estimateStrength(String password) {
  if (password.isEmpty) return PasswordStrength.none;
  // The core counts a letter and its accent as one character.
  final length = password.runes.where((c) => c < 0x300 || c > 0x36f).length;
  if (length < PasswordStrength.minLength) return PasswordStrength.tooShort;

  return switch (_guessBits(password)) {
    < 40 => PasswordStrength.weak,
    < 52 => PasswordStrength.fair,
    < 64 => PasswordStrength.good,
    _ => PasswordStrength.strong,
  };
}

/// More than enough to be strong, and keeps typing fast.
const _maxAnalyzed = 128;

/// One word out of a list of 7,776, as in a random passphrase.
const _wordBits = 12.9;
const _wordLetterBits = 2.6;
const _maxListWord = 10;
const _maxWord = 30;

const _commonBits = 6.0;
const _common = [
  'password',
  'passwort',
  'passw',
  'letmein',
  'welcome',
  'admin',
  'login',
  'iloveyou',
  'monkey',
  'dragon',
  'master',
  'secret',
  'football',
  'baseball',
  'sunshine',
  'princess',
  'superman',
  'batman',
  'shadow',
  'trustno',
  'whatever',
  'starwars',
  'vossken',
  'vault',
];

const _runs = [
  'abcdefghijklmnopqrstuvwxyz',
  '01234567890',
  'qwertyuiop',
  'asdfghjkl',
  'zxcvbnm',
  'qwertzuiop',
  'yxcvbnm',
  'azertyuiop',
  'qsdfghjklm',
  'wxcvbn',
];
final _allRuns = [
  for (final run in _runs) ...[run, run.split('').reversed.join()],
];

const _lookAlikes = {
  '0': 'o',
  '1': 'i',
  '3': 'e',
  '4': 'a',
  '5': 's',
  '7': 't',
  '@': 'a',
  r'$': 's',
  '!': 'i',
};

final _year = RegExp(r'(19|20)\d\d');

/// A letter of an alphabet that spells words with vowels.
final _letter = RegExp(r'[a-zA-Z\u00c0-\u024f\u0370-\u052f]');
final _vowel = RegExp(r'[aeiou\u00c0-\u024f\u0370-\u052f]');
final _separator = RegExp(r'[^a-zA-Z0-9]');

double _log2(num value) => log(value) / ln2;

double _guessBits(String password) {
  final chars = [
    for (final rune in password.runes.take(_maxAnalyzed))
      String.fromCharCode(rune),
  ];
  // Some characters change their length in lower case, so go one by one.
  final lower = [for (final c in chars) c.toLowerCase()];
  final plain = [for (final c in lower) _lookAlikes[c] ?? c];
  final charBits = _log2(_alphabetSize(chars));

  final best = List.filled(chars.length + 1, double.infinity)..[0] = 0;
  void match(int start, int end, double bits) =>
      best[end] = min(best[end], best[start] + bits);

  for (var i = 0; i < chars.length; i++) {
    final isKnownSeparator =
        _separator.hasMatch(chars[i]) &&
        !_letter.hasMatch(chars[i]) &&
        chars.indexOf(chars[i]) < i;
    match(i, i + 1, isKnownSeparator ? 1 : charBits);

    for (final word in _common) {
      final end = i + word.length;
      if (_startsAt(plain, i, word)) {
        match(
          i,
          end,
          _commonBits + _spellingBits(chars, lower, plain, i, end),
        );
      }
    }

    for (final run in _allRuns) {
      final from = run.indexOf(lower[i]);
      if (from < 0) continue;
      var length = 1;
      while (i + length < lower.length &&
          from + length < run.length &&
          lower[i + length] == run[from + length]) {
        length++;
      }
      if (length >= 3) match(i, i + length, 4 + _log2(length));
    }

    if (i + 4 <= chars.length &&
        _year.hasMatch(chars.sublist(i, i + 4).join())) {
      match(i, i + 4, 7);
    }

    for (var j = 0; j < i; j++) {
      var length = 0;
      while (i + length < lower.length &&
          lower[j + length] == lower[i + length]) {
        length++;
      }
      if (length >= 3) match(i, i + length, 1 + _log2(i) + _log2(length));
    }

    if (_letter.hasMatch(chars[i])) {
      _matchWords(chars, lower, plain, i, match);
    }
  }
  return best.last;
}

/// Matches everything that starts at [start] and looks like a word: letters
/// in one case, apart from a capital at the start, with enough vowels.
void _matchWords(
  List<String> chars,
  List<String> lower,
  List<String> plain,
  int start,
  void Function(int start, int end, double bits) match,
) {
  bool isUpper(int i) => chars[i] != lower[i];
  bool isLetter(int i) => _letter.hasMatch(chars[i]);

  final startsWord =
      start == 0 ||
      !isLetter(start - 1) ||
      (isUpper(start) && !isUpper(start - 1));
  final isAllUpper =
      isUpper(start) && start + 1 < chars.length && isUpper(start + 1);

  var vowels = 0;
  var letters = 0;
  final limit = min(chars.length, start + _maxWord);
  for (var i = start; i < limit; i++) {
    if (isLetter(i)) {
      if (i > start && isUpper(i) != isAllUpper) return;
      letters++;
    } else if (!_lookAlikes.containsKey(chars[i])) {
      return;
    }
    if (_vowel.hasMatch(plain[i])) vowels++;

    final end = i + 1;
    final length = end - start;
    // Mostly digits and symbols is no word.
    if (length < 3 || !isLetter(i) || letters * 5 < length * 3) continue;
    if (vowels * 5 < length) continue;

    final endsWord =
        end == chars.length || !isLetter(end) || (isUpper(end) && !isAllUpper);
    final isListWord = startsWord && endsWord && length <= _maxListWord;
    match(
      start,
      end,
      (isListWord ? _wordBits : max(_wordBits, _wordLetterBits * length)) +
          _spellingBits(chars, lower, plain, start, end),
    );
  }
}

/// What capitals and look-alike characters add to a word.
double _spellingBits(
  List<String> chars,
  List<String> lower,
  List<String> plain,
  int start,
  int end,
) {
  var capitals = 0;
  var lookAlikes = 0;
  for (var i = start; i < end; i++) {
    if (chars[i] != lower[i]) capitals++;
    if (lower[i] != plain[i]) lookAlikes++;
  }
  final isUsual =
      capitals == end - start ||
      (capitals == 1 && chars[start] != lower[start]);
  return (isUsual ? 0.5 : capitals) + lookAlikes.toDouble();
}

bool _startsAt(List<String> chars, int start, String word) {
  if (start + word.length > chars.length) return false;
  for (var i = 0; i < word.length; i++) {
    if (chars[start + i] != word[i]) return false;
  }
  return true;
}

int _alphabetSize(List<String> chars) {
  final text = chars.join();
  var size = 0;
  if (text.contains(RegExp('[a-z]'))) size += 26;
  if (text.contains(RegExp('[A-Z]'))) size += 26;
  if (text.contains(RegExp('[0-9]'))) size += 10;
  if (text.contains(RegExp(r'[\x20-\x2f\x3a-\x40\x5b-\x60\x7b-\x7e]'))) {
    size += 33;
  }
  if (text.contains(RegExp(r'[^\x20-\x7e]'))) size += 100;
  return size;
}
