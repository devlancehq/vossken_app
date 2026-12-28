import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/clipboard/clipboard_repository.dart';
import '../../../data/repositories/wallet_word_list/wallet_word_list_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// How many words a wallet has. Most use one of the first two.
enum WalletWordsLength { twelve, twentyFour, other }

enum WalletWordsPasteError { noWords, tooMany }

/// The words of a crypto wallet while they are pasted or typed.
class WalletWordsViewModel extends ChangeNotifier {
  WalletWordsViewModel({
    required this._clipboardRepository,
    required WalletWordListRepository wordListRepository,
    String initial = '',
  }) {
    paste = Command0(_paste);
    final words = _split(initial);
    if (words.isNotEmpty) _replaceAll(words);
    unawaited(_loadWordList(wordListRepository));
  }

  static const maxCount = 99;

  final ClipboardRepository _clipboardRepository;

  /// Replaces every word with those on the clipboard.
  late final Command0<void> paste;

  bool _disposed = false;

  /// Can be longer than [count], so that no word is lost when the user tries
  /// another length.
  final _words = <String>[];
  WalletWordsLength _length = WalletWordsLength.twelve;
  int _otherCount = 18;
  int? _pastedCount;
  int? _focused;
  WalletWordsPasteError? _pasteError;
  List<String> _list = const [];
  Set<String> _known = const {};

  WalletWordsLength get length => _length;

  int get count => switch (_length) {
    WalletWordsLength.twelve => 12,
    WalletWordsLength.twentyFour => 24,
    WalletWordsLength.other => _otherCount,
  };

  bool get canAddWord => count < maxCount;
  bool get canRemoveWord => count > 1;

  /// How many words were pasted last. Null if none were.
  int? get pastedCount => _pastedCount;

  /// Why the last paste changed nothing.
  WalletWordsPasteError? get pasteError => _pasteError;

  bool get isComplete =>
      _words.length >= count && _shown.every((word) => word.isNotEmpty);

  /// The words with a space between them.
  String get value => _shown.join(' ');

  Iterable<String> get _shown => _words.take(count);

  /// Empty if there is no word yet.
  String wordAt(int index) => index < _words.length ? _words[index] : '';

  /// Whether the word is probably misspelled: it isn't an English one, while
  /// the words around it are. Words in another language are never judged, nor
  /// are wallets with another length, which may use their own words.
  bool isUnknown(int index) {
    if (index == _focused || _length == WalletWordsLength.other) return false;
    final word = wordAt(index);
    if (word.isEmpty || _isKnown(word)) return false;
    final (:finished, :known) = _englishWords;
    return finished >= 4 && known * 4 >= finished * 3;
  }

  bool _isKnown(String word) => _known.contains(word.toLowerCase());

  /// How many words are finished, and how many of those are English.
  ({int finished, int known}) get _englishWords {
    var finished = 0;
    var known = 0;
    for (final (index, word) in _shown.indexed) {
      if (index == _focused || word.isEmpty) continue;
      finished++;
      if (_isKnown(word)) known++;
    }
    return (finished: finished, known: known);
  }

  /// Sets which word the user is typing. It isn't judged until they are done.
  void setFocused(int? index) {
    if (index == _focused) return;
    _focused = index;
    notifyListeners();
  }

  /// English words that start with [text]. Empty if it is one of them already
  /// and no other word starts with it, or if the words so far are in another
  /// language.
  List<String> suggestions(String text) {
    final start = text.trim().toLowerCase();
    if (_length == WalletWordsLength.other || start.length < 2) {
      return const [];
    }
    final (:finished, :known) = _englishWords;
    if (finished >= 2 && known * 2 < finished) return const [];
    final found = _list.where((w) => w.startsWith(start)).take(4).toList();
    return found.length == 1 && found.single == start ? const [] : found;
  }

  void setLength(WalletWordsLength value) {
    _length = value;
    notifyListeners();
  }

  /// Sets the number of words of a wallet with another length.
  void setOtherCount(int value) {
    _otherCount = value.clamp(1, maxCount);
    notifyListeners();
  }

  /// Sets what the user typed at [index]. Several words fill the next places
  /// too. Returns where typing goes on: after a space, that is the next word.
  int setWord(int index, String text) {
    _pasteError = null;
    final words = _split(text);
    final isFinished = text.trimRight() != text;
    if (words.length <= 1) {
      _put(index, words.firstOrNull ?? '');
      notifyListeners();
      return words.isNotEmpty && isFinished && index + 1 < count
          ? index + 1
          : index;
    }
    final isWhole = index == 0 && words.length >= 12;
    if ((isWhole ? 0 : index) + words.length > maxCount) {
      _pasteError = WalletWordsPasteError.tooMany;
      notifyListeners();
      return index;
    }
    if (isWhole) {
      _replaceAll(words);
      _pastedCount = words.length;
    } else {
      final end = index + words.length;
      if (end > count) {
        _length = WalletWordsLength.other;
        _otherCount = end;
      }
      for (final (offset, word) in words.indexed) {
        _put(index + offset, word);
      }
    }
    notifyListeners();
    final last = index + words.length - 1;
    return (isFinished ? last + 1 : last).clamp(0, count - 1);
  }

  void _put(int index, String word) {
    while (_words.length <= index) {
      _words.add('');
    }
    _words[index] = word;
  }

  void _replaceAll(List<String> words) {
    _words
      ..clear()
      ..addAll(words);
    _length = switch (words.length) {
      12 => WalletWordsLength.twelve,
      24 => WalletWordsLength.twentyFour,
      _ => WalletWordsLength.other,
    };
    if (_length == WalletWordsLength.other) _otherCount = words.length;
  }

  Future<Result<void>> _paste() async {
    final result = await _clipboardRepository.paste();
    if (_disposed) return const Result.ok(null);
    final words = switch (result) {
      Ok(:final value) => _split(value ?? ''),
      Error() => const <String>[],
    };
    _pasteError = switch (words.length) {
      0 => WalletWordsPasteError.noWords,
      > maxCount => WalletWordsPasteError.tooMany,
      _ => null,
    };
    if (_pasteError == null) {
      _replaceAll(words);
      _pastedCount = words.length;
    }
    notifyListeners();
    return const Result.ok(null);
  }

  Future<void> _loadWordList(WalletWordListRepository repository) async {
    // Without the list there are just no suggestions.
    if (await repository.english() case Ok(:final value) when !_disposed) {
      _list = value;
      _known = value.toSet();
      notifyListeners();
    }
  }

  /// The words in [text]. Leaves out the numbers of a numbered list.
  static List<String> _split(String text) {
    final parts = text.split(RegExp(r'[\s,;]+')).where((p) => p.isNotEmpty);
    if (parts.length < 2) return parts.toList();
    return [
      for (final part in parts)
        if (part.replaceFirst(RegExp(r'^\d+[.):]*'), '') case final word
            when word.isNotEmpty)
          word,
    ];
  }

  @override
  void dispose() {
    _disposed = true;
    paste.dispose();
    super.dispose();
  }
}
