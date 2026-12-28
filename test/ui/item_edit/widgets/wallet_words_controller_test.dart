import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/ui/item_edit/view_models/wallet_words_viewmodel.dart';
import 'package:vossken_app/ui/item_edit/widgets/wallet_words_controller.dart';

import '../../../../testing/fakes/repositories/clipboard_repository_fake.dart';
import '../../../../testing/fakes/repositories/wallet_word_list_repository_fake.dart';

void main() {
  late WalletWordsViewModel words;
  late WalletWordsController controller;

  void open([String initial = '']) {
    words = WalletWordsViewModel(
      clipboardRepository: ClipboardRepositoryFake(),
      wordListRepository: WalletWordListRepositoryFake(),
      initial: initial,
    );
    controller = WalletWordsController(words);
    addTearDown(words.dispose);
    addTearDown(controller.dispose);
  }

  /// Changes the text around the caret, as a keyboard does.
  TextEditingValue insert(String text) =>
      controller.value = controller.value.replaced(controller.selection, text);

  TextEditingValue delete(int from, int to) =>
      controller.value = TextEditingValue(
        text: controller.text.replaceRange(from, to, ''),
        selection: TextSelection.collapsed(offset: from),
      );

  test('never corrects the keyboard while typing', () {
    open();
    const phrase = 'orbit maple ábaco あいこくしん river ';
    for (final letter in phrase.split('')) {
      final typed = insert(letter);
      expect(controller.value, same(typed));
    }
    expect(words.value.trim(), phrase.trim());
    expect(controller.index, 5);
  });

  test('takes letters and spaces that arrive together', () {
    open();
    insert('orb');
    insert('it ma');
    insert('ple');
    expect(words.value, 'orbit maple');
    expect(controller.index, 1);
  });

  test('has no empty word after two spaces', () {
    open();
    insert('orbit ');
    insert(' ');
    insert('maple');
    expect(words.value, 'orbit maple');
  });

  test('keeps the words around the one that is edited', () {
    open('orbit maple river apple');
    controller.goTo(1);
    insert('s');
    expect(words.value, 'orbit maples river apple');

    // A space leads on, also from the middle of a word.
    controller.selection = const TextSelection.collapsed(offset: 8);
    insert(' ');
    expect(words.value, 'orbit maples river apple');
    expect(controller.index, 2);

    // Deleting from the start of a word leads back.
    controller.selection = const TextSelection.collapsed(offset: 13);
    delete(12, 13);
    expect(words.value, 'orbit maples river apple');
    expect(controller.index, 1);

    // Nothing joins the next word either.
    delete(12, 13);
    expect(words.value, 'orbit maples river apple');
    expect(controller.index, 1);
  });

  test('selects no more than one word', () {
    open('orbit maple river');
    String selected() => controller.selection.textInside(controller.text);
    controller
      ..goTo(1)
      ..selection = const TextSelection(baseOffset: 0, extentOffset: 17);
    expect(selected(), 'maple');
    expect(controller.index, 1);
    controller.selection = const TextSelection(
      baseOffset: 6,
      extentOffset: 17,
    );
    expect(selected(), 'river');
    expect(controller.index, 2);
  });

  test('leaves words empty that were passed over', () {
    open();
    controller.goTo(2);
    insert('river');
    expect(
      [for (var i = 0; i < 4; i++) words.wordAt(i)],
      [
        '',
        '',
        'river',
        '',
      ],
    );
    controller.goTo(0);
    insert('orbit');
    expect(words.wordAt(0), 'orbit');
    expect(words.wordAt(2), 'river');
  });

  test('stops at the last word', () {
    open('orbit maple');
    controller.goTo(1);
    words.setOtherCount(2);
    insert(' ');
    insert('s');
    expect(words.value, 'orbit maples');
  });

  test('follows a paste and another length', () {
    open();
    insert('orbit river');
    expect(controller.index, 1);
    controller.goTo(11);
    words
      ..setLength(WalletWordsLength.other)
      ..setOtherCount(3);
    expect(controller.index, 2);
    controller.goTo(0);
    insert(' ${List.filled(24, 'apple').join(' ')}');
    expect(words.count, 25);
    expect(controller.index, 24);
  });
}
