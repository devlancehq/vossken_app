import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/item/field_kind.dart';
import 'package:vossken_app/domain/models/item/item_field.dart';
import 'package:vossken_app/domain/models/item/key_encoding.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/core/field_values.dart';
import 'package:vossken_app/ui/core/ui/field_line.dart';
import 'package:vossken_app/ui/item_details/widgets/item_details_view.dart';
import 'package:vossken_app/ui/item_details/widgets/word_grid.dart';
import 'package:vossken_app/ui/unlock/widgets/unlock_screen.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/item_samples.dart';

/// Runs the whole app and opens an item from the list.
void main() {
  const platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });
  final onDesktop = TargetPlatformVariant.only(TargetPlatform.macOS);
  bool isDesktop() => defaultTargetPlatform == TargetPlatform.macOS;
  bool isAndroid() => defaultTargetPlatform == TargetPlatform.android;

  const name = 'Hetzner Cloud API';
  final email = ItemSamples.visible(FieldKind.email, 'Email', 'a@b.nl');
  final password = ItemSamples.hidden(FieldKind.password, 'Password');
  const phrase =
      'legal winner thank year wave sausage worth useful legal winner thank '
      'yellow';

  /// Without waiting for animations, as a countdown never settles.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<AppFakes> pump(
    WidgetTester tester,
    List<ItemField> fields, {
    Size? size,
    double textScale = 1,
    bool unsupported = false,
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
    fakes.items
      ..secrets.addAll({
        'Password': 'hunter2',
        'Deploy key': 'PRIVATE',
        'Wallet words': phrase,
      })
      ..seed([
        ItemSamples.item(
          fields,
          name: unsupported ? '' : name,
          unsupported: unsupported,
        ),
        ItemSamples.item([email], id: 'other', name: 'Zoo'),
      ]);
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    final row = find.text(unsupported ? 'Unknown item' : name);
    await tester.ensureVisible(row);
    await tester.tap(row);
    await settle(tester);
    expect(find.byType(ItemDetailsView), findsOneWidget);
    return fakes;
  }

  Finder button(String label) =>
      isAndroid() ? find.byTooltip(label) : find.bySemanticsLabel(label);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // In the middle, so that no bar covers it.
    await Scrollable.maybeOf(tester.element(finder))?.position.ensureVisible(
      tester.renderObject(finder),
      alignment: 0.5,
    );
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> openMenu(WidgetTester tester) => tap(tester, button('More'));
  String deleteLabel() => isDesktop() ? 'Delete item…' : 'Delete item';

  testWidgets('shows, copies and hides a value', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester, [email, password]);
    expect(find.text('a@b.nl'), findsOneWidget);
    expect(find.text('hunter2'), findsNothing);
    final top = tester.getTopLeft(find.text('Password'));

    await tap(tester, button('Show Password'));
    expect(find.text('hunter2'), findsOneWidget);
    expect(fakes.screen.holders, 1);
    expect(tester.getTopLeft(find.text('Password')), top);

    await tap(tester, button('Copy Password'));
    expect(fakes.clipboard.sensitive, 'hunter2');
    expect(button('Copied'), findsWidgets);
    expect(
      find.text('Password copied'),
      isDesktop() ? findsOneWidget : findsNothing,
    );

    await tap(tester, button('Hide Password'));
    expect(find.text('hunter2'), findsNothing);
    expect(fakes.screen.holders, 0);
    await tester.pumpAndSettle(const Duration(seconds: 6));
    semantics.dispose();
  });

  testWidgets('keeps the field name in place', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester, [ItemSamples.key('My key')]);
    fakes.items.secrets['My key'] = 'one\ntwo\nthree\nfour';
    final line = find.byType(FieldLine);
    final short = tester.getRect(line);
    final name = tester.getRect(find.text('My key'));
    final dots = tester.getRect(find.text(maskedValue));
    // The short text is in the middle.
    expect(
      name.top - short.top,
      moreOrLessEquals(short.bottom - dots.bottom, epsilon: 0.1),
    );

    await tap(tester, button('Show My key'));
    final long = tester.getRect(line);
    expect(long.height, greaterThan(short.height));
    expect(
      tester.getRect(find.text('My key')).top - long.top,
      name.top - short.top,
    );
    semantics.dispose();
  });

  testWidgets('never joins the characters of a value', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester, [password]);
    fakes.items.secrets['Password'] = 'a--b!=c';
    await tap(tester, button('Show Password'));
    expect(
      tester.widget<Text>(find.text('a--b!=c')).style?.fontFeatures,
      contains(const FontFeature.disable('liga')),
    );
    semantics.dispose();
  });

  testWidgets('shows letters of the title', variant: platforms, (
    tester,
  ) async {
    await pump(tester, [email]);
    // Desktop shows the list and the details together.
    expect(find.text('HC'), findsNWidgets(isDesktop() ? 2 : 1));
    expect(
      find.descendant(
        of: find.byType(ItemDetailsView),
        matching: find.text('HC'),
      ),
      findsOneWidget,
    );
    if (!isDesktop()) {
      await tap(
        tester,
        isAndroid() ? find.byTooltip('Back') : find.bySemanticsLabel('Back'),
      );
      expect(find.text('HC'), findsOneWidget);
    }
    expect(find.text('ZO'), findsOneWidget);
  });

  testWidgets('keeps the icon and buttons at the top', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    ItemField link(String label, String value) =>
        ItemSamples.visible(FieldKind.url, label, value);
    await pump(tester, [
      link('Short', 'https://a.nl'),
      link('Long', 'https://a.nl/${'long-path/' * 40}'),
    ]);

    final short = tester.getRect(find.byType(FieldLine).first);
    final long = tester.getRect(find.byType(FieldLine).last);
    expect(long.height, greaterThan(short.height * 2));

    Finder icons(Finder line) =>
        find.descendant(of: line, matching: find.byType(Icon));
    final shortIcons = icons(find.byType(FieldLine).first);
    final longIcons = icons(find.byType(FieldLine).last);
    expect(shortIcons, findsNWidgets(3));
    for (var i = 0; i < 3; i++) {
      expect(
        tester.getCenter(shortIcons.at(i)).dy - short.top,
        moreOrLessEquals(short.height / 2, epsilon: 1),
      );
      expect(
        tester.getCenter(longIcons.at(i)).dy - long.top,
        moreOrLessEquals(short.height / 2, epsilon: 1),
      );
    }
    semantics.dispose();
  });

  testWidgets('shortens website addresses', variant: platforms, (
    tester,
  ) async {
    ItemField link(String label, String value) =>
        ItemSamples.visible(FieldKind.url, label, value);
    await pump(tester, [
      link('Host', 'https://a.nl/'),
      link('Page', 'https://b.nl/login/'),
      link('Empty', 'https://'),
      link('Other', 'http://c.nl/'),
    ]);
    expect(find.text('a.nl'), findsOneWidget);
    expect(find.text('b.nl/login/'), findsOneWidget);
    expect(find.text('http://c.nl/'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('counts down and hides wallet words', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, [ItemSamples.words(12)]);
    final label = find.textContaining('Wallet words · 12');
    final top = tester.getTopLeft(label);
    await tap(tester, button('Show Wallet words'));
    expect(find.byType(WordGrid), findsOneWidget);
    expect(tester.getTopLeft(label), top);
    expect(find.text('sausage'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(button('Copy Wallet words'), findsNothing);
    await tester.pump(const Duration(seconds: 61));
    expect(find.byType(WordGrid), findsNothing);
    semantics.dispose();
  });

  testWidgets('shows a 2FA code with its countdown', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, [ItemSamples.totp()]);
    expect(find.text('••• •••'), findsOneWidget);
    await tap(tester, button('Show 2FA code'));
    expect(find.text('481 093'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    semantics.dispose();
  });

  testWidgets('opens a link and saves a key', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester, [
      ItemSamples.visible(FieldKind.url, 'URL', 'github.com'),
      ItemSamples.key(
        'Deploy key',
        fileName: 'id_ed25519',
        encoding: KeyEncoding.text,
      ),
    ]);
    await tap(tester, button('Open URL'));
    expect(fakes.links.opened, [Uri.parse('https://github.com')]);
    expect(find.text('id_ed25519'), findsOneWidget);
    expect(button('Show Deploy key'), findsNothing);
    await tap(tester, button('Save Deploy key as a file'));
    expect(fakes.keyFiles.saved.single.value, 'PRIVATE');
    semantics.dispose();
  });

  testWidgets('tells why a value stays hidden', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester, [password]);
    fakes.screen.isCaptured = true;
    await tap(tester, button('Show Password'));
    expect(
      find.text('Stop recording or mirroring the screen to see this.'),
      findsOneWidget,
    );
    expect(find.text('hunter2'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 6));
    semantics.dispose();
  });

  testWidgets('deletes after asking', variant: platforms, (tester) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester, [email, password]);
    await openMenu(tester);
    await tap(tester, find.text(deleteLabel()));
    expect(find.text('Delete “$name”?'), findsOneWidget);
    expect(find.textContaining('its 2 fields'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(fakes.log, isNot(contains('deleteItem')));

    await openMenu(tester);
    await tap(tester, find.text(deleteLabel()));
    await tap(tester, find.text('Delete item'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemDetailsView), findsNothing);
    expect(find.text(name), findsNothing);
    expect(find.text('Zoo'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('warns about data that a passkey protects', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, [
      email,
      ItemSamples.passkey().copyWith(mayProtectData: true),
    ]);
    final warning = find.textContaining(
      'If github.com uses it to encrypt your data',
    );
    await openMenu(tester);
    await tap(tester, find.text(deleteLabel()));
    expect(warning, findsOneWidget);
    await tap(tester, find.text('Cancel'));

    await tap(tester, find.text('alice-dev · github.com'));
    await tap(tester, find.text('Delete passkey'));
    expect(warning, findsOneWidget);
    semantics.dispose();
  });

  testWidgets('has no such warning for older passkeys', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, [email, ItemSamples.passkey()]);
    await openMenu(tester);
    await tap(tester, find.text(deleteLabel()));
    expect(find.textContaining('its 2 fields'), findsOneWidget);
    expect(find.textContaining('encrypt your data'), findsNothing);
    await tap(tester, find.text('Cancel'));

    await tap(tester, find.text('alice-dev · github.com'));
    await tap(tester, find.text('Delete passkey'));
    expect(find.text('Delete this passkey?'), findsOneWidget);
    expect(find.textContaining('encrypt your data'), findsNothing);
    semantics.dispose();
  });

  testWidgets(
    'closes when the item is deleted elsewhere',
    variant: platforms,
    (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final fakes = await pump(tester, [email]);
      await openMenu(tester);
      await tap(tester, find.text(deleteLabel()));
      await fakes.items.delete('item', '1');
      await tester.pumpAndSettle();
      expect(find.textContaining('Delete “'), findsNothing);
      expect(find.byType(ItemDetailsView), findsNothing);
      expect(find.text('Zoo'), findsOneWidget);
      semantics.dispose();
    },
  );

  testWidgets('shows a passkey and deletes it', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester, [email, ItemSamples.passkey()]);
    final row = find.text('alice-dev · github.com');
    Future<void> openDelete() async {
      await tap(tester, row);
      expect(find.text('github.com'), findsOneWidget);
      expect(find.text('Nov 23, 2026'), findsOneWidget);
      await tap(tester, find.text('Delete passkey'));
      expect(find.text('Delete this passkey?'), findsOneWidget);
    }

    await openDelete();
    await tap(tester, find.text('Cancel'));
    expect(fakes.items.updated, isEmpty);
    expect(row, findsOneWidget);

    await openDelete();
    await tap(
      tester,
      find.text(
        defaultTargetPlatform == TargetPlatform.iOS
            ? 'Delete'
            : 'Delete passkey',
      ),
    );
    expect(fakes.items.updated.single.removeReadOnly, ['Passkey']);
    expect(row, findsNothing);
    expect(find.text('a@b.nl'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets(
    'shows a linked app, copies and removes it',
    variant: platforms,
    (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final fakes = await pump(tester, [email, ItemSamples.appLink()]);
      final row = find.text('com.github.android');
      await tap(tester, row);
      expect(find.text('Saved · checked at every fill'), findsOneWidget);
      await tap(tester, find.textContaining('Copy '));
      expect(find.text('Remove app link'), findsNothing);
      expect(fakes.log, contains('copy'));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      Future<void> openRemove() async {
        await tap(tester, row);
        await tap(tester, find.text('Remove app link'));
        expect(find.text('Remove this app link?'), findsOneWidget);
      }

      await openRemove();
      await tap(tester, find.text('Cancel'));
      expect(fakes.items.updated, isEmpty);
      await openRemove();
      await tap(
        tester,
        find.text(
          defaultTargetPlatform == TargetPlatform.iOS
              ? 'Remove'
              : 'Remove app link',
        ),
      );
      expect(fakes.items.updated.single.removeReadOnly, ['Android app']);
      expect(row, findsNothing);
      semantics.dispose();
    },
  );

  testWidgets(
    'tells when a linked app is not checked yet',
    variant: platforms,
    (
      tester,
    ) async {
      await pump(tester, [ItemSamples.appLink(confirmed: false)]);
      await tap(tester, find.text('com.github.android'));
      expect(find.textContaining('Not saved yet'), findsOneWidget);
    },
  );

  testWidgets('shows when a passkey was last used', (tester) async {
    final passkey = ItemSamples.passkey();
    final fakes = await pump(tester, [passkey]);
    fakes.credentials.lastUsed['item/${passkey.id}'] = DateTime(
      2026,
      12,
      24,
      12,
    );
    await tap(tester, find.text('alice-dev · github.com'));
    expect(
      find.text(
        defaultTargetPlatform == TargetPlatform.macOS
            ? 'Last used on this computer'
            : 'Last used on this phone',
      ),
      findsOneWidget,
    );
  }, variant: platforms);

  testWidgets('closes a passkey with its item', variant: platforms, (
    tester,
  ) async {
    final fakes = await pump(tester, [ItemSamples.passkey()]);
    await tap(tester, find.text('alice-dev · github.com'));
    expect(find.text('Delete passkey'), findsOneWidget);
    await fakes.items.delete('item', '1');
    await tester.pumpAndSettle();
    expect(find.text('Delete passkey'), findsNothing);
    expect(find.byType(ItemDetailsView), findsNothing);
    expect(find.text('Zoo'), findsOneWidget);
  });

  testWidgets('duplicates and opens the copy', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester, [email, ItemSamples.passkey()]);
    fakes.items.skippedPasskeys = 1;
    await openMenu(tester);
    await tap(tester, find.text('Duplicate'));
    expect(find.textContaining('Passkeys can’t be copied'), findsOneWidget);
    if (find.text('OK').evaluate().isNotEmpty) {
      await tap(tester, find.text('OK'));
    }
    expect(
      find.descendant(
        of: find.byType(ItemDetailsView),
        matching: find.text('$name copy'),
      ),
      findsOneWidget,
    );
    await tester.pumpAndSettle(const Duration(seconds: 6));
    semantics.dispose();
  });

  testWidgets(
    'only deletes an item from a newer version',
    variant: platforms,
    (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, [], unsupported: true);
      expect(find.textContaining('newer version of Vossken'), findsOneWidget);
      expect(button('Edit'), findsNothing);
      await openMenu(tester);
      expect(find.text('Duplicate'), findsNothing);
      expect(find.text(deleteLabel()), findsOneWidget);
      semantics.dispose();
    },
  );

  testWidgets('leaves when the vault is locked', variant: platforms, (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final fakes = await pump(tester, [password]);
    await tap(tester, button('Show Password'));
    fakes.session.state = VaultState.locked;
    await tester.pumpAndSettle();
    expect(find.byType(UnlockScreen), findsOneWidget);
    expect(fakes.screen.holders, 0);
    semantics.dispose();
  });

  testWidgets('offers another try when loading fails', variant: platforms, (
    tester,
  ) async {
    final fakes = await pump(tester, [email]);
    if (isDesktop()) {
      fakes.items.failNext['getItem'] = const AppException(
        AppError.storageUnavailable,
      );
      await tap(tester, find.text('Zoo'));
      expect(find.text('Try again'), findsOneWidget);
      await tap(tester, find.text('Try again'));
      expect(find.text('a@b.nl'), findsOneWidget);
    }
  });

  testWidgets('uses the shortcuts of the menu', variant: onDesktop, (
    tester,
  ) async {
    final fakes = await pump(tester, [email]);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await settle(tester);
    expect(find.text('Delete “$name”?'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.meta);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.meta);
    await settle(tester);
    expect(fakes.log, contains('duplicateItem'));
  });

  testWidgets(
    'keeps the value when the window gets narrow',
    variant: onDesktop,
    (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, [password]);
      await tap(tester, button('Show Password'));
      tester.view.physicalSize = const Size(700, 760);
      await settle(tester);
      expect(find.text('hunter2'), findsOneWidget);
      expect(find.text('Zoo'), findsNothing);
      await tap(tester, find.text('Back'));
      expect(find.text('Zoo'), findsOneWidget);
      semantics.dispose();
    },
  );

  testWidgets(
    'asks before another item replaces a new one',
    variant: onDesktop,
    (
      tester,
    ) async {
      await pump(tester, [email]);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.meta);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.meta);
      await settle(tester);
      await tester.enterText(find.byType(EditableText).first, 'Draft');
      await tap(tester, find.text('Zoo'));
      expect(find.text('Discard changes?'), findsOneWidget);
      await tap(tester, find.text('Discard'));
      expect(find.byType(ItemDetailsView), findsOneWidget);
      expect(find.text('Zoo'), findsNWidgets(2));
    },
  );

  testWidgets('shows the item that was just saved', variant: onDesktop, (
    tester,
  ) async {
    await pump(tester, [email]);
    for (final key in [LogicalKeyboardKey.keyN, LogicalKeyboardKey.keyS]) {
      if (key == LogicalKeyboardKey.keyS) {
        await tester.enterText(find.byType(EditableText).first, 'Bank');
        await tester.pump();
      }
      await tester.sendKeyDownEvent(LogicalKeyboardKey.meta);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.meta);
      await settle(tester);
    }
    expect(
      find.descendant(
        of: find.byType(ItemDetailsView),
        matching: find.text('Bank'),
      ),
      findsOneWidget,
    );
    expect(find.text(name), findsOneWidget);
  });

  for (final (label, phone, desktop, scale) in const [
    ('a small window', Size(320, 568), Size(640, 480), 1.0),
    ('large text', Size(390, 800), Size(1280, 760), 2.0),
    ('large text in a small window', Size(320, 568), Size(640, 480), 2.0),
  ]) {
    testWidgets('fits $label', variant: platforms, (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        [
          ItemSamples.words(12),
          ItemSamples.totp(),
          password,
          ItemSamples.key('Deploy key', fileName: 'a_long_file_name.pem'),
          ItemSamples.visible(FieldKind.url, 'URL', 'https://example.com/a/b'),
          ItemSamples.visible(FieldKind.note, 'Note', 'Long text ' * 20),
          ItemSamples.passkey(),
          ItemSamples.appLink(confirmed: false),
          ItemSamples.unknown(),
        ],
        size: isDesktop() ? desktop : phone,
        textScale: scale,
      );
      await tap(tester, button('Show Wallet words'));
      expect(find.byType(WordGrid), findsOneWidget);
      await tap(tester, find.text('alice-dev · github.com'));
      await tap(tester, find.text('Delete passkey'));
      expect(find.text('Delete this passkey?'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tap(tester, find.text('Cancel'));
      await tap(tester, find.text('com.github.android'));
      await tap(tester, find.text('Remove app link'));
      expect(find.text('Remove this app link?'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      semantics.dispose();
    });
  }
}
