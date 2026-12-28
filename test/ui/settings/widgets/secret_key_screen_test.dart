import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoNavigationBarBackButton;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/settings/clipboard_expiry.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/settings/widgets/secret_key_screen.dart';
import 'package:vossken_app/ui/settings/widgets/settings_screen.dart';
import 'package:vossken_app/ui/unlock/widgets/unlock_screen.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/fakes/repositories/session_repository_fake.dart';
import '../../../../testing/item_samples.dart';

/// Runs the whole app and opens the page as a user does.
void main() {
  const platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });
  final onIos = TargetPlatformVariant.only(TargetPlatform.iOS);
  final onDesktop = TargetPlatformVariant.only(TargetPlatform.macOS);
  bool isDesktop() => defaultTargetPlatform == TargetPlatform.macOS;
  final key = find.text(SessionRepositoryFake.secretKey);
  final field = find.byType(EditableText).last;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<AppFakes> open(
    WidgetTester tester, {
    Size? size,
    double textScale = 1,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize =
          size ?? (isDesktop() ? const Size(1280, 800) : const Size(390, 852));
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final fakes = AppFakes()..unlock();
    fakes.session.onDisk = VaultState.unlocked;
    fakes.items.seed([ItemSamples.item(const [])]);
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Secret Key'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, find.text('Secret Key'));
    expect(find.byType(SecretKeyScreen), findsOneWidget);
    return fakes;
  }

  Future<void> show(WidgetTester tester) async {
    await tap(tester, find.text('Show Secret Key'));
    await tester.enterText(field, 'password');
    await tester.pump();
    await tap(tester, find.text('Show'));
    expect(key, findsOneWidget);
  }

  testWidgets('shows the key after the password', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    expect(key, findsNothing);
    await tap(tester, find.text('Show Secret Key'));
    await tap(tester, find.text('Show'));
    expect(fakes.session.log, isNot(contains('verifyPassword')));

    fakes.session.failNext['verifyPassword'] = const VosskenException(
      VosskenError.wrongPassword,
      'Test',
    );
    await tester.enterText(field, 'wrong');
    await tester.pump();
    await tap(tester, find.text('Show'));
    expect(find.textContaining('isn’t your master password'), findsOneWidget);
    expect(key, findsNothing);

    await tester.enterText(field, 'password');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Enter your master password'), findsNothing);
    expect(key, findsOneWidget);
    expect(fakes.screen.isProtecting, isTrue);

    await tap(tester, find.text('Hide Secret Key'));
    expect(key, findsNothing);
    expect(fakes.screen.isProtecting, isFalse);

    // Nothing is left of the password.
    await tap(tester, find.text('Show Secret Key'));
    expect(tester.widget<EditableText>(field).controller.text, isEmpty);
  });

  testWidgets('copies the key and saves the PDF', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    await show(tester);
    await tap(tester, find.text('Copy'));
    expect(fakes.clipboard.sensitive, SessionRepositoryFake.secretKey);
    expect(find.text('Copied'), findsOneWidget);
    await tap(tester, find.text('Save as PDF'));
    expect(fakes.kits.saved?.secretKey, SessionRepositoryFake.secretKey);
  });

  testWidgets('hides the key after a minute', variant: platforms, (
    tester,
  ) async {
    await open(tester);
    await show(tester);
    await tester.pump(const Duration(seconds: 50));
    expect(key, findsOneWidget);
    await tester.pump(const Duration(seconds: 11));
    expect(key, findsNothing);
    expect(find.text('Show Secret Key'), findsOneWidget);
  });

  testWidgets('hides the key when the page is left', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    await show(tester);
    if (isDesktop()) {
      await tap(tester, find.text('Generator'));
      expect(
        find.text(SessionRepositoryFake.secretKey, skipOffstage: false),
        findsNothing,
      );
      // The page is still open behind the generator.
      await tap(tester, find.text('Settings').last);
      expect(find.byType(SecretKeyScreen), findsOneWidget);
      expect(key, findsNothing);
      await show(tester);
      await tap(tester, find.text('Settings').first);
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      await tap(tester, find.byType(CupertinoNavigationBarBackButton));
    } else {
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    expect(find.byType(SecretKeyScreen), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(fakes.screen.isProtecting, isFalse);
  });

  testWidgets('leaves with the sidebar', variant: onDesktop, (tester) async {
    await open(tester);
    await tap(tester, find.text('Settings').last);
    expect(find.byType(SecretKeyScreen), findsNothing);
    expect(find.text('Auto-lock'), findsOneWidget);
  });

  testWidgets('leaves when the vault locks', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    await tap(tester, find.text('Show Secret Key'));
    await fakes.session.lock();
    await tester.pumpAndSettle();
    expect(find.byType(UnlockScreen), findsOneWidget);
    expect(find.text('Enter your master password'), findsNothing);
  });

  testWidgets('tells when the key can’t be read', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    fakes.secretKeys.stored = null;
    await tap(tester, find.text('Show Secret Key'));
    await tester.enterText(field, 'password');
    await tester.pump();
    await tap(tester, find.text('Show'));
    expect(find.text('Enter your master password'), findsNothing);
    expect(find.textContaining('Secret Key can’t be read'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  testWidgets('names the password field once', variant: onIos, (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    await tap(tester, find.text('Show Secret Key'));
    expect(tester.getSemantics(field).label, 'Master password');
    await tester.enterText(field, 'password');
    await tester.pumpAndSettle();
    expect(tester.getSemantics(field).label, 'Master password');
    semantics.dispose();
  });

  testWidgets('tells when a copied key is cleared', variant: onIos, (
    tester,
  ) async {
    final fakes = await open(tester);
    await show(tester);
    expect(find.textContaining('cleared after'), findsOneWidget);
    await tap(tester, find.text('Hide Secret Key'));
    await fakes.settings.setClipboardExpiry(ClipboardExpiry.never);
    await show(tester);
    expect(find.textContaining('cleared after'), findsNothing);
  });

  for (final (label, size, scale) in [
    ('small screens', const Size(320, 568), 1.0),
    ('large text', null, 2.0),
  ]) {
    testWidgets('fits $label', variant: platforms, (tester) async {
      final fakes = await open(
        tester,
        size: isDesktop() && size != null ? const Size(720, 480) : size,
        textScale: scale,
      );
      expect(tester.takeException(), isNull);
      await tap(tester, find.text('Show Secret Key'));
      fakes.session.failNext['verifyPassword'] = const VosskenException(
        VosskenError.wrongPassword,
        'Test',
      );
      await tester.enterText(field, 'wrong');
      await tester.pump();
      await tap(tester, find.text('Show'));
      expect(tester.takeException(), isNull);
      await tester.enterText(field, 'password');
      await tester.pump();
      await tap(tester, find.text('Show'));
      expect(tester.takeException(), isNull);
      expect(key, findsOneWidget);
    });
  }
}
