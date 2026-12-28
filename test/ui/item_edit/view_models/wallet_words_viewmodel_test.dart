import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/ui/item_edit/view_models/wallet_words_viewmodel.dart';

import '../../../../testing/fakes/repositories/clipboard_repository_fake.dart';
import '../../../../testing/fakes/repositories/wallet_word_list_repository_fake.dart';

void main() {
  late ClipboardRepositoryFake clipboard;

  setUp(() => clipboard = ClipboardRepositoryFake());

  Future<WalletWordsViewModel> open([String initial = '']) async {
    final viewModel = WalletWordsViewModel(
      clipboardRepository: clipboard,
      wordListRepository: WalletWordListRepositoryFake(),
      initial: initial,
    );
    addTearDown(viewModel.dispose);
    await pumpEventQueue();
    return viewModel;
  }

  String wordsOf(int count) =>
      [for (var i = 0; i < count; i++) 'word${'abcdefghij'[i % 10]}']
          .join(' ');

  for (final (count, length) in [
    (12, WalletWordsLength.twelve),
    (24, WalletWordsLength.twentyFour),
    (18, WalletWordsLength.other),
    (25, WalletWordsLength.other),
  ]) {
    test('pastes $count words', () async {
      final viewModel = await open();
      clipboard.text = '\n ${wordsOf(count).replaceAll(' ', '\n')}  ';
      await viewModel.paste.execute();
      expect(viewModel.length, length);
      expect(viewModel.count, count);
      expect(viewModel.pastedCount, count);
      expect(viewModel.isComplete, isTrue);
      expect(viewModel.value, wordsOf(count));
    });
  }

  test('leaves out the numbers of a list', () async {
    final viewModel = await open();
    clipboard.text = '1. orbit 2) river\n3 apple 4.order';
    await viewModel.paste.execute();
    expect(viewModel.value, 'orbit river apple order');
  });

  test('keeps the words when nothing useful is pasted', () async {
    final viewModel = await open('orbit river');
    await viewModel.paste.execute();
    expect(viewModel.pasteError, WalletWordsPasteError.noWords);
    clipboard.text = wordsOf(100);
    await viewModel.paste.execute();
    expect(viewModel.pasteError, WalletWordsPasteError.tooMany);
    expect(viewModel.value, 'orbit river');
    viewModel.setWord(0, 'apple');
    expect(viewModel.pasteError, isNull);
  });

  test('is complete when every place has a word', () async {
    final viewModel = await open();
    viewModel
      ..setLength(WalletWordsLength.other)
      ..setOtherCount(2)
      ..setWord(1, 'river');
    expect(viewModel.isComplete, isFalse);
    viewModel.setWord(0, 'orbit');
    expect(viewModel.isComplete, isTrue);
    expect(viewModel.value, 'orbit river');
  });

  test('goes on after a space', () async {
    final viewModel = await open();
    expect(viewModel.setWord(0, 'orbit'), 0);
    expect(viewModel.setWord(0, 'orbit '), 1);
    expect(viewModel.setWord(1, ' '), 1);
    expect(viewModel.setWord(11, 'river '), 11);
    expect(viewModel.wordAt(0), 'orbit');
    expect(viewModel.wordAt(1), '');
  });

  test('spreads words pasted into a place', () async {
    final viewModel = await open();
    expect(viewModel.setWord(1, 'orbit river'), 2);
    expect(viewModel.setWord(1, 'orbit river '), 3);
    expect(viewModel.wordAt(2), 'river');
    expect(viewModel.count, 12);
    viewModel.setWord(11, 'apple order');
    expect(viewModel.count, 13);
    viewModel.setWord(0, wordsOf(24));
    expect(viewModel.length, WalletWordsLength.twentyFour);
    expect(viewModel.value, wordsOf(24));
  });

  test('loses no word when another length is tried', () async {
    final viewModel = await open(wordsOf(24));
    viewModel.setLength(WalletWordsLength.twelve);
    expect(viewModel.value, wordsOf(12));
    viewModel.setLength(WalletWordsLength.twentyFour);
    expect(viewModel.value, wordsOf(24));
  });

  test('limits the number of words', () async {
    final viewModel = await open()
      ..setLength(WalletWordsLength.other)
      ..setOtherCount(0);
    expect(viewModel.count, 1);
    expect(viewModel.canRemoveWord, isFalse);
    viewModel.setOtherCount(500);
    expect(viewModel.count, WalletWordsViewModel.maxCount);
    expect(viewModel.canAddWord, isFalse);
  });

  test('suggests words', () async {
    final viewModel = await open();
    expect(viewModel.suggestions('o'), isEmpty);
    expect(viewModel.suggestions('OR'), [
      'orange',
      'orbit',
      'orchard',
      'order',
    ]);
    expect(viewModel.suggestions('orb'), ['orbit']);
    expect(viewModel.suggestions('orbit'), isEmpty);
    viewModel.setLength(WalletWordsLength.other);
    expect(viewModel.suggestions('orb'), isEmpty);
  });

  test('marks a misspelled English word once it is typed', () async {
    final viewModel = await open('orange orbit river apple')
      ..setLength(WalletWordsLength.twelve)
      ..setFocused(0)
      ..setWord(0, 'orbti');
    expect(viewModel.isUnknown(0), isFalse);
    viewModel.setFocused(null);
    expect(viewModel.isUnknown(0), isTrue);
    expect(viewModel.isUnknown(1), isFalse);
    viewModel.setWord(0, 'Orbit');
    expect(viewModel.isUnknown(0), isFalse);
    viewModel
      ..setWord(0, 'orbti')
      ..setLength(WalletWordsLength.other);
    expect(viewModel.isUnknown(0), isFalse);
  });

  test('judges no word before the language is clear', () async {
    final viewModel = await open('orbti river apple')
      ..setLength(WalletWordsLength.twelve);
    expect(viewModel.isUnknown(0), isFalse);
    viewModel.setWord(3, 'order');
    expect(viewModel.isUnknown(0), isTrue);
  });

  test('leaves words in another language alone', () async {
    const spanish =
        'ábaco abdomen abeja abierto abogado abono '
        'aborto abrazo abrir abuelo abuso acabar';
    final viewModel = await open(spanish);
    expect(viewModel.length, WalletWordsLength.twelve);
    for (var i = 0; i < viewModel.count; i++) {
      expect(viewModel.isUnknown(i), isFalse);
    }
    viewModel.setFocused(11);
    expect(viewModel.suggestions('or'), isEmpty);
  });
}
