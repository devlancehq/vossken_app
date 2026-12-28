import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show LucideIcons;
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/credentials/provider_status.dart';
import 'package:vossken_app/domain/models/item/field_kind.dart';
import 'package:vossken_app/domain/models/item/field_part_name.dart';
import 'package:vossken_app/domain/models/item/field_value.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/generator/widgets/generator_view.dart';
import 'package:vossken_app/ui/item_details/widgets/item_details_view.dart';
import 'package:vossken_app/ui/item_edit/widgets/item_edit_form.dart';
import 'package:vossken_app/ui/item_edit/widgets/wallet_words_grid.dart';
import 'package:vossken_app/ui/unlock/widgets/unlock_screen.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/item_samples.dart';

/// Runs the whole app and opens the form as a user does.
void main() {
  const platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });
  final onAndroid = TargetPlatformVariant.only(TargetPlatform.android);
  final onDesktop = TargetPlatformVariant.only(TargetPlatform.macOS);
  bool isIos() => defaultTargetPlatform == TargetPlatform.iOS;
  bool isDesktop() => defaultTargetPlatform == TargetPlatform.macOS;

  Future<AppFakes> pump(
    WidgetTester tester, {
    Size? size,
    double textScale = 1,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize =
          size ?? (isDesktop() ? const Size(1280, 760) : const Size(390, 800));
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final fakes = AppFakes()..unlock();
    fakes.session.onDisk = VaultState.unlocked;
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    return fakes;
  }

  bool exists(Finder finder) {
    try {
      return finder.evaluate().isNotEmpty;
    } on StateError {
      // The last of nothing.
      return false;
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // Typing may still be scrolling to the caret.
    await tester.pumpAndSettle();
    // The form only builds what is near the visible part.
    for (final step in [
      for (final y in const [150.0, -150.0]) ...List.filled(10, y),
    ]) {
      if (exists(finder)) break;
      await tester.drag(
        find.byType(CustomScrollView).last,
        Offset(0, step),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
    }
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    await tap(
      tester,
      isDesktop() ? find.text('New') : find.bySemanticsLabel('New'),
    );
    await tap(tester, find.text('New item'));
    expect(find.byType(ItemEditForm), findsOneWidget);
  }

  Finder nameField() => find.descendant(
    of: find.byType(ItemEditForm),
    matching: find.byType(EditableText),
  );

  /// The value of the field that is being added or edited.
  Finder valueField() => find.byType(EditableText).last;

  Future<void> pick(WidgetTester tester, String kind) async {
    await tap(tester, find.text('Add field').last);
    await tap(tester, find.text(kind).last);
  }

  Finder confirmField({bool isNew = true}) =>
      find.text(!isNew ? 'Done' : (isIos() ? 'Add' : 'Add field')).last;

  Future<void> add(WidgetTester tester, String kind, String value) async {
    await pick(tester, kind);
    await tester.enterText(valueField(), value);
    await tester.pumpAndSettle();
    await tap(tester, confirmField());
  }

  Future<void> cancel(WidgetTester tester) => tap(
    tester,
    defaultTargetPlatform == TargetPlatform.android
        ? find.byTooltip('Cancel')
        : find.text('Cancel'),
  );

  testWidgets('saves a new item', variant: platforms, (tester) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester);
    await open(tester);

    // Nothing to save without a name.
    await tester.tap(find.text('Save'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(fakes.items.added, isEmpty);

    await tester.enterText(nameField(), 'Mail');
    await add(tester, 'Email', 'a@b.c');
    await add(tester, 'PIN', '12a34');
    expect(find.text('a@b.c'), findsOneWidget);
    expect(find.text('1234'), findsNothing);

    await tap(tester, find.text('Save'));
    final saved = fakes.items.added.single;
    expect(saved.name, 'Mail');
    expect(saved.folderId, isNull);
    expect(saved.fields.map((f) => (f.kind, f.label, f.value)), [
      (FieldKind.email, 'Email', const FieldValue.text('a@b.c')),
      (FieldKind.pin, 'PIN', const FieldValue.text('1234')),
    ]);
    expect(find.byType(ItemEditForm), findsNothing);
    expect(
      find.descendant(
        of: find.byType(ItemDetailsView),
        matching: find.text('Mail'),
      ),
      findsOneWidget,
    );
    if (!isDesktop()) {
      await tester.tap(
        isIos() ? find.bySemanticsLabel('Back') : find.byTooltip('Back'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ItemDetailsView), findsNothing);
      expect(find.text('Mail'), findsOneWidget);
    }
    semantics.dispose();
  });

  testWidgets(
    'shows letters while the name is typed',
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (tester) async {
      await pump(tester);
      await open(tester);
      await tester.enterText(nameField(), 'Home Wi-Fi');
      await tester.pumpAndSettle();
      expect(find.text('HW'), findsOneWidget);
      await tester.enterText(nameField(), '');
      await tester.pumpAndSettle();
      expect(find.text('HW'), findsNothing);
      expect(find.byIcon(LucideIcons.tag), findsOneWidget);
    },
  );

  testWidgets('edits and removes a field', variant: platforms, (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    await open(tester);
    await add(tester, 'Text', 'one');

    await tap(tester, find.text('one'));
    expect(find.text('Edit text field'), findsOneWidget);
    await tester.enterText(valueField(), 'two');
    await tester.pumpAndSettle();
    await tap(tester, confirmField(isNew: false));
    expect(find.text('one'), findsNothing);

    await tap(tester, find.text('two'));
    await tap(tester, find.text('Remove field'));
    expect(find.text('two'), findsNothing);
    expect(find.text('Add your first field'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('takes a generated password', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester);
    await open(tester);
    await pick(tester, 'Password');
    String value() =>
        tester.widget<EditableText>(valueField()).controller.text;

    // Going back leaves the field as it is.
    await tester.enterText(valueField(), 'mine');
    await tap(tester, find.text('Generate password'));
    expect(find.byType(GeneratorView), findsOneWidget);
    await tester.tap(
      isDesktop()
          ? find.text('Cancel').last
          : isIos()
          ? find.bySemanticsLabel('Back').last
          : find.byTooltip('Back').last,
    );
    await tester.pumpAndSettle();
    expect(find.byType(GeneratorView), findsNothing);
    expect(value(), 'mine');

    await tap(tester, find.text('Generate password'));
    await tester.tap(find.text('Passphrase').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use passphrase'));
    await tester.pumpAndSettle();
    expect(value(), 'word31-word32-word33-word34-word35');
    expect(fakes.screen.holders, 0);
    await tap(tester, confirmField());
    expect(find.text('••••••••••••'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('adds a key with several lines', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester);
    await open(tester);
    await tester.enterText(nameField(), 'Server');
    await add(tester, 'Key', 'line 1\nline 2');
    expect(find.textContaining('line'), findsNothing);
    await tap(tester, find.text('Save'));
    expect(
      fakes.items.added.single.fields.single.value,
      const FieldValue.key(value: 'line 1\nline 2'),
    );
    semantics.dispose();
  });

  testWidgets('hides a key until it is shown', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    await open(tester);
    await pick(tester, 'Key');
    await tester.enterText(valueField(), 'abc');
    await tester.pumpAndSettle();
    String shown() =>
        tester.state<EditableTextState>(valueField()).renderEditable.plainText;
    expect(shown(), '•••');
    await tap(
      tester,
      defaultTargetPlatform == TargetPlatform.android
          ? find.byTooltip('Show key')
          : find.bySemanticsLabel('Show key'),
    );
    expect(shown(), 'abc');
    semantics.dispose();
  });

  testWidgets('takes a key from a file', variant: platforms, (tester) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester);
    const file = KeyValue(value: 'secret', fileName: 'id_ed25519');
    await open(tester);
    await pick(tester, 'Key');

    fakes.keyFiles.picked = const Result.error(
      AppException(AppError.fileEmpty),
    );
    await tap(tester, find.text('Use a file instead'));
    expect(find.text('This file is empty.'), findsOneWidget);

    fakes.keyFiles.picked = const Result.ok(file);
    await tap(tester, find.text('Use a file instead'));
    expect(find.text('This file is empty.'), findsNothing);
    expect(find.text('id_ed25519'), findsOneWidget);
    expect(find.textContaining('6 bytes'), findsOneWidget);

    // Back to a typed key, and to the file again.
    await tap(tester, switch (defaultTargetPlatform) {
      TargetPlatform.android => find.byTooltip('Remove file'),
      TargetPlatform.iOS => find.bySemanticsLabel('Remove file'),
      _ => find.text('Paste or type instead'),
    });
    expect(find.text('id_ed25519'), findsNothing);
    await tap(tester, find.text('Use a file instead'));
    await tap(tester, confirmField());
    expect(find.text('id_ed25519'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('pastes wallet words', variant: platforms, (tester) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester);
    await open(tester);
    await tester.enterText(nameField(), 'Savings');
    await pick(tester, 'Wallet words');

    await tap(tester, find.text('Paste words'));
    expect(
      find.text('There are no words to paste. Copy them first.'),
      findsOneWidget,
    );

    final words = List.filled(18, 'orbit').join(' ');
    fakes.clipboard.text = words;
    await tap(tester, find.text('Paste words'));
    expect(find.text('18 words pasted'), findsOneWidget);
    expect(find.text('Number of words'), findsOneWidget);
    for (var number = 1; number <= 18; number++) {
      final word = tester.getSemantics(find.bySemanticsLabel('Word $number'));
      expect(word.getSemanticsData().value, 'orbit');
    }

    await tap(tester, confirmField());
    expect(find.text('Wallet words · 18'), findsOneWidget);
    expect(find.textContaining('orbit'), findsNothing);
    await tap(tester, find.text('Save'));
    expect(
      fakes.items.added.single.fields.single.value,
      FieldValue.text(words),
    );
    semantics.dispose();
  });

  testWidgets('types wallet words', variant: platforms, (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    await open(tester);
    await pick(tester, 'Wallet words');
    final field = find.descendant(
      of: find.byType(WalletWordsGrid),
      matching: find.byType(EditableText),
    );
    Finder word(int number) => find.bySemanticsLabel('Word $number');
    String text(int number) =>
        tester.getSemantics(word(number)).getSemanticsData().value;
    bool hasFocus(int number) =>
        tester.widget<EditableText>(field).focusNode.hasFocus &&
        tester.getRect(field).overlaps(tester.getRect(word(number)));
    Future<void> type(String text) async {
      for (final letter in text.split('')) {
        final value = tester.widget<EditableText>(field).controller.value;
        tester.testTextInput.updateEditingValue(
          value.replaced(value.selection, letter),
        );
      }
      await tester.pumpAndSettle();
    }

    // A space leads to the next word.
    await tap(tester, word(1));
    await type('river ');
    expect(text(1), 'river');
    expect(hasFocus(2), isTrue);

    // A suggestion fills in the word.
    await type('orb');
    await tester.tap(find.text('orbit'));
    await tester.pumpAndSettle();
    expect(text(2), 'orbit');
    expect(hasFocus(3), isTrue);

    // A typing mistake is named once the words are clearly English.
    await type('rivre');
    expect(find.textContaining('Word 3 isn’t'), findsNothing);
    await type(' ');
    expect(find.textContaining('Word 3 isn’t'), findsNothing);
    await type('apple ');
    expect(find.textContaining('Word 3 isn’t'), findsOneWidget);

    // Every word can be corrected.
    await tap(tester, word(3));
    expect(hasFocus(3), isTrue);
    await type('x');
    expect(text(3), 'rivrex');
    expect(text(4), 'apple');
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(hasFocus(4), isTrue);
    }

    // The keyboard stays connected to the same field.
    expect(field, findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  Finder button(String label) =>
      defaultTargetPlatform == TargetPlatform.android
      ? find.byTooltip(label)
      : find.bySemanticsLabel(label);

  testWidgets('adds a 2FA code from a typed key', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester);
    await open(tester);
    await tester.enterText(nameField(), 'GitHub');
    await pick(tester, '2FA code');
    expect(tester.widget<EditableText>(valueField()).obscureText, isTrue);
    expect(find.text('Waiting for the setup key'), findsOneWidget);

    await tester.enterText(valueField(), 'JBSWY3DPEHPK3PXP');
    await tester.pumpAndSettle();
    await tap(tester, button('Show current code'));
    expect(find.text('481 093'), findsOneWidget);
    await tap(tester, button('Copy current code'));
    expect(fakes.clipboard.sensitive, '481093');

    await tap(tester, confirmField());
    expect(find.text('••• •••'), findsOneWidget);
    await tap(tester, find.text('Save'));
    expect(
      fakes.items.added.single.fields.single.value,
      const FieldValue.totp(secret: 'JBSWY3DPEHPK3PXP'),
    );
    semantics.dispose();
  });

  testWidgets('adds a 2FA code from a QR code', variant: platforms, (
    tester,
  ) async {
    const link = 'otpauth://totp/GitHub:alice?secret=JBSWY3DPEHPK3PXP';
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester);
    await open(tester);
    await pick(tester, '2FA code');

    Future<void> scan() async {
      if (isDesktop()) {
        await tap(tester, find.text('Scan QR code from screen or image…'));
        await tap(tester, find.text('Pick a window or screen…'));
      } else {
        await tap(tester, button('Scan QR code'));
      }
    }

    fakes.scanner
      ..scanned = const Result.ok('https://example.com')
      ..found = const Result.ok(['https://example.com']);
    await scan();
    expect(find.textContaining('This QR code isn’t for 2FA'), findsOneWidget);

    fakes.scanner
      ..scanned = const Result.ok(link)
      ..found = const Result.ok([link]);
    await scan();
    expect(find.textContaining('This QR code isn’t for 2FA'), findsNothing);
    expect(tester.widget<EditableText>(valueField()).controller.text, link);
    await tap(tester, confirmField());
    expect(find.text('••• •••'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('keeps a wrong setup key in the form', variant: platforms, (
    tester,
  ) async {
    await pump(tester);
    await open(tester);
    await pick(tester, '2FA code');
    await tester.enterText(valueField(), 'wrong');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('New 2FA code field'), findsOneWidget);
    expect(find.textContaining('This setup key doesn’t work'), findsOneWidget);
  });

  testWidgets('leads back to the kinds', variant: platforms, (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    await open(tester);
    await pick(tester, 'Phone');
    expect(find.text('New phone field'), findsOneWidget);
    await tap(
      tester,
      defaultTargetPlatform == TargetPlatform.android
          ? find.byTooltip('Back')
          : find.bySemanticsLabel('Back').last,
    );
    expect(find.text('New phone field'), findsNothing);
    expect(find.text('Username'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('explains where passkeys come from', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    await open(tester);
    await tap(tester, find.text('Add field').last);
    await tap(tester, find.text('Passkey'));
    expect(find.text('Choose Vossken'), findsOneWidget);
    await tap(
      tester,
      find.text(
        defaultTargetPlatform == TargetPlatform.android ? 'Got it' : 'Done',
      ),
    );
    expect(find.text('Choose Vossken'), findsNothing);
    expect(find.byType(ItemEditForm), findsOneWidget);
    semantics.dispose();
  });

  testWidgets(
    'says when the system is too old for passkeys',
    variant: platforms,
    (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final fakes = await pump(tester);
      fakes.credentials.nextStatus = const ProviderStatus(
        outdatedSystem: '10',
      );
      await open(tester);
      await tap(tester, find.text('Add field').last);
      await tap(tester, find.text('Passkey'));
      expect(find.text('Passkeys aren’t supported'), findsOneWidget);
      expect(find.text('Choose Vossken'), findsNothing);
      semantics.dispose();
    },
  );

  testWidgets('picks a date', variant: platforms, (tester) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester);
    await open(tester);
    await tester.enterText(nameField(), 'Passport');
    await pick(tester, 'Date');
    final isAndroid = defaultTargetPlatform == TargetPlatform.android;
    if (isAndroid) await tap(tester, valueField());
    if (!isIos()) await tap(tester, find.text('15').last);
    if (isAndroid) await tap(tester, find.text('OK'));
    await tap(tester, confirmField());
    await tap(tester, find.text('Save'));
    final now = DateTime.now();
    final day = isIos() ? now.day : 15;
    String pad(int value) => '$value'.padLeft(2, '0');
    expect(
      fakes.items.added.single.fields.single.value,
      FieldValue.text('${now.year}-${pad(now.month)}-${pad(day)}'),
    );
    semantics.dispose();
  });

  testWidgets('asks before changes are lost', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester);
    await open(tester);
    await tester.enterText(nameField(), 'Mail');
    await tester.pumpAndSettle();

    await cancel(tester);
    expect(find.text('Discard changes?'), findsOneWidget);
    await tap(tester, find.text('Keep editing'));
    expect(find.text('Mail'), findsOneWidget);

    await cancel(tester);
    await tap(tester, find.text('Discard'));
    expect(find.byType(ItemEditForm), findsNothing);
    expect(fakes.items.added, isEmpty);
    semantics.dispose();
  });

  testWidgets('closes at once without changes', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    await open(tester);
    await cancel(tester);
    expect(find.byType(ItemEditForm), findsNothing);
    semantics.dispose();
  });

  testWidgets('asks when the system goes back', variant: onAndroid, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    await open(tester);
    await tester.enterText(nameField(), 'Mail');
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('keeps the item when saving fails', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester);
    fakes.items.failNext['addItem'] = const VosskenException(
      VosskenError.internal,
      'Test',
    );
    await open(tester);
    await tester.enterText(nameField(), 'Mail');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Save'));
    expect(find.byType(ItemEditForm), findsOneWidget);
    expect(find.text('Mail'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    semantics.dispose();
  });

  testWidgets('moves fields', variant: platforms, (tester) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester);
    await open(tester);
    await tester.enterText(nameField(), 'Mail');
    await add(tester, 'Text', 'first');
    await add(tester, 'Text', 'second');
    final drag = await tester.startGesture(
      tester.getCenter(find.byType(ReorderableDragStartListener).first),
    );
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 8; i++) {
      await drag.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await drag.up();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Save'));
    expect(fakes.items.added.single.fields.map((f) => f.value), const [
      FieldValue.text('second'),
      FieldValue.text('first'),
    ]);
    semantics.dispose();
  });

  testWidgets('keeps the name while scrolled away', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, size: isDesktop() ? null : const Size(320, 568));
    if (isDesktop()) tester.view.physicalSize = const Size(640, 480);
    await open(tester);
    await tester.enterText(nameField(), 'Mail');
    for (var i = 0; i < 10; i++) {
      await add(tester, 'Text', 'value $i');
    }
    final list = find.byType(CustomScrollView).last;
    await tester.drag(list, const Offset(0, -2000));
    await tester.pumpAndSettle();
    await tester.drag(list, const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(find.text('Mail'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('leaves with the vault when it locks', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester);
    await open(tester);
    await pick(tester, 'Password');
    await fakes.session.lock();
    await tester.pumpAndSettle();
    expect(find.byType(UnlockScreen), findsOneWidget);
    expect(find.text('New password field'), findsNothing);
    expect(find.byType(ItemEditForm), findsNothing);
    semantics.dispose();
  });

  group('desktop', () {
    Future<void> press(
      WidgetTester tester,
      LogicalKeyboardKey key, {
      bool command = false,
    }) async {
      if (command) await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(key);
      if (command) await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
    }

    testWidgets('has shortcuts', variant: onDesktop, (tester) async {
      final fakes = await pump(tester);
      await press(tester, LogicalKeyboardKey.keyN, command: true);
      expect(find.byType(ItemEditForm), findsOneWidget);
      await press(tester, LogicalKeyboardKey.escape);
      expect(find.byType(ItemEditForm), findsNothing);

      // From another section too.
      await tap(tester, find.text('Settings').first);
      await press(tester, LogicalKeyboardKey.keyN, command: true);
      await tester.enterText(nameField(), 'Mail');
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.keyS, command: true);
      expect(fakes.items.added.single.name, 'Mail');
      expect(find.byType(ItemEditForm), findsNothing);
    });

    testWidgets('saves into the open folder', variant: onDesktop, (
      tester,
    ) async {
      final fakes = await pump(tester);
      final id = (await fakes.folders.add('Work', null) as Ok<String>).value;
      await tester.pumpAndSettle();
      await tap(tester, find.text('Work').first);
      await open(tester);
      expect(find.text('In Work'), findsOneWidget);
      await tester.enterText(nameField(), 'Mail');
      await tester.pumpAndSettle();
      await tap(tester, find.text('Save'));
      expect(fakes.items.added.single.folderId, id);
    });

    testWidgets('keeps the text when the window changes', variant: onDesktop, (
      tester,
    ) async {
      await pump(tester);
      await open(tester);
      await tester.enterText(nameField(), 'Mail');
      tester.view.physicalSize = const Size(640, 480);
      await tester.pumpAndSettle();
      expect(find.text('Mail'), findsOneWidget);
      expect(find.text('Your vault is empty'), findsNothing);
      tester.view.physicalSize = const Size(1280, 760);
      await tester.pumpAndSettle();
      expect(find.text('Mail'), findsOneWidget);
    });
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('fits small windows at text size $scale', variant: platforms, (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final fakes = await pump(
        tester,
        size: isDesktop() ? const Size(640, 480) : const Size(320, 568),
        textScale: scale,
      );
      await open(tester);
      await add(tester, 'Note', 'A long note that needs several lines');
      await add(tester, 'Password', 'correct horse');
      await add(tester, 'Key', 'a token');
      await pick(tester, 'Wallet words');
      fakes.clipboard.text = List.filled(15, 'orchard').join(' ');
      await tap(tester, find.text('Paste words'));
      await tap(tester, confirmField());
      await add(tester, '2FA code', 'JBSWY3DPEHPK3PXP');
      await tap(tester, find.text('2FA code'));
      await tester.enterText(valueField(), 'wrong');
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(
        find.textContaining('This setup key doesn’t work'),
        findsOneWidget,
      );
      await tap(tester, find.text('Remove field'));
      await tap(tester, find.text('A long note that needs several lines'));
      await tap(tester, confirmField(isNew: false));
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  }

  group('a saved item', () {
    Future<AppFakes> openEditor(WidgetTester tester) async {
      final fakes = await pump(tester);
      fakes.items
        ..seed([
          ItemSamples.item([
            ItemSamples.visible(FieldKind.email, 'Email', 'a@b.c'),
            ItemSamples.hidden(FieldKind.password, 'Password'),
            ItemSamples.totp(),
            ItemSamples.passkey(),
            ItemSamples.appLink(),
          ]),
        ])
        ..secrets['Password'] = 'secret';
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hetzner Cloud API'));
      await tester.pumpAndSettle();
      await tester.tap(
        switch (defaultTargetPlatform) {
          TargetPlatform.android => find.byTooltip('Edit'),
          TargetPlatform.iOS => find.bySemanticsLabel('Edit'),
          _ => find.text('Edit'),
        },
      );
      await tester.pumpAndSettle();
      expect(find.text('Edit item'), findsOneWidget);
      return fakes;
    }

    Finder inForm(Finder finder) =>
        find.descendant(of: find.byType(ItemEditForm), matching: finder);

    testWidgets('is changed and shown again', variant: platforms, (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final fakes = await openEditor(tester);
      expect(inForm(find.text('Hetzner Cloud API')), findsOneWidget);

      await tester.enterText(nameField(), 'Work Mail');
      await tap(tester, inForm(find.text('a@b.c')));
      await tester.enterText(valueField(), 'x@y.z');
      await tester.pumpAndSettle();
      await tap(tester, confirmField(isNew: false));
      await tap(tester, find.text('Save'));

      expect(find.byType(ItemEditForm), findsNothing);
      final details = find.byType(ItemDetailsView);
      for (final text in ['Work Mail', 'x@y.z']) {
        expect(
          find.descendant(of: details, matching: find.text(text)),
          findsOneWidget,
        );
      }
      expect(fakes.items.updated.single.fields.map((f) => f.value), [
        const FieldValue.text('x@y.z'),
        const FieldValue.keep(),
        const FieldValue.totp(
          keepParts: {
            FieldPartName.secret,
            FieldPartName.issuer,
            FieldPartName.account,
          },
        ),
      ]);
      semantics.dispose();
    });

    testWidgets('keeps a secret that was only looked at', variant: platforms, (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final fakes = await openEditor(tester);
      await tap(tester, inForm(find.text('Password')));
      expect(find.text('Edit password field'), findsOneWidget);
      expect(tester.widget<EditableText>(valueField()).obscureText, isTrue);
      expect(
        tester.widget<EditableText>(valueField()).controller.text,
        'secret',
      );
      expect(fakes.screen.isProtecting, isTrue);
      await tap(tester, confirmField(isNew: false));
      expect(fakes.screen.isProtecting, isFalse);

      // Nothing changed, so nothing is asked.
      await cancel(tester);
      expect(find.byType(ItemEditForm), findsNothing);
      expect(find.byType(ItemDetailsView), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('loses a passkey only when it is saved', variant: platforms, (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final fakes = await openEditor(tester);
      final row = inForm(find.text('alice-dev · github.com'));
      await tap(tester, row);
      await tap(tester, find.text('Delete passkey'));
      await tap(
        tester,
        find.text(
          defaultTargetPlatform == TargetPlatform.iOS
              ? 'Delete'
              : 'Delete passkey',
        ),
      );
      expect(row, findsNothing);
      expect(fakes.items.updated, isEmpty);

      await tap(tester, find.text('Save'));
      expect(find.byType(ItemEditForm), findsNothing);
      expect(fakes.items.updated.single.removeReadOnly, ['Passkey']);
      expect(find.text('alice-dev · github.com'), findsNothing);
      semantics.dispose();
    });

    testWidgets(
      'loses a linked app only when it is saved',
      variant: platforms,
      (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final fakes = await openEditor(tester);
        final row = inForm(find.text('com.github.android'));
        await tap(tester, row);
        expect(find.textContaining('Copy '), findsNothing);
        await tap(tester, find.text('Remove app link'));
        await tap(
          tester,
          find.text(
            defaultTargetPlatform == TargetPlatform.iOS
                ? 'Remove'
                : 'Remove app link',
          ),
        );
        expect(row, findsNothing);
        expect(fakes.items.updated, isEmpty);

        await tap(tester, find.text('Save'));
        expect(fakes.items.updated.single.removeReadOnly, ['Android app']);
        semantics.dispose();
      },
    );

    testWidgets('asks before changes are lost', variant: platforms, (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final fakes = await openEditor(tester);
      await tester.enterText(nameField(), 'Other');
      await cancel(tester);
      expect(find.text('Discard changes?'), findsOneWidget);
      await tap(tester, find.text('Keep editing'));
      expect(inForm(find.text('Other')), findsOneWidget);
      await cancel(tester);
      await tap(tester, find.text('Discard'));
      expect(find.byType(ItemEditForm), findsNothing);
      expect(find.byType(ItemDetailsView), findsOneWidget);
      expect(fakes.items.updated, isEmpty);
      semantics.dispose();
    });

    testWidgets(
      'closes a secret when a recording starts',
      variant: platforms,
      (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final fakes = await openEditor(tester);
        await tap(tester, inForm(find.text('Password')));
        // Also when something else is open on top of it.
        await tap(tester, find.text('Generate password'));
        expect(find.byType(GeneratorView), findsOneWidget);
        fakes.screen.isCaptured = true;
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(GeneratorView), findsNothing);
        expect(find.text('Edit password field'), findsNothing);
        expect(find.byType(ItemEditForm), findsOneWidget);
        expect(
          find.text('Stop recording or mirroring the screen to see this.'),
          findsOneWidget,
        );
        expect(fakes.screen.isProtecting, isFalse);
        await tester.pumpAndSettle(const Duration(seconds: 10));
        semantics.dispose();
      },
    );

    testWidgets('opens and saves with the keyboard', variant: onDesktop, (
      tester,
    ) async {
      final fakes = await openEditor(tester);
      Future<void> press(LogicalKeyboardKey key, {bool command = true}) async {
        if (command) {
          await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        }
        await tester.sendKeyEvent(key);
        if (command) await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();
      }

      await press(LogicalKeyboardKey.escape, command: false);
      expect(find.byType(ItemEditForm), findsNothing);
      await press(LogicalKeyboardKey.keyE);
      expect(find.byType(ItemEditForm), findsOneWidget);

      // The open form stays.
      await press(LogicalKeyboardKey.keyN);
      expect(find.text('Edit item'), findsOneWidget);

      await tester.enterText(nameField(), 'Other');
      await press(LogicalKeyboardKey.keyS);
      expect(find.byType(ItemEditForm), findsNothing);
      expect(fakes.items.updated.single.name, 'Other');
    });
  });
}
