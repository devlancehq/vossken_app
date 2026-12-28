import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/onboarding/widgets/vault_joined_screen.dart';
import 'package:vossken_app/ui/onboarding/widgets/welcome_screen.dart';
import 'package:vossken_app/ui/sync/widgets/join_vault_screen.dart';
import 'package:vossken_app/ui/vault/widgets/vault_screen.dart';

import '../../../../testing/app_fakes.dart';

/// Runs the whole app and joins a synced vault as a user does.
void main() {
  const platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });
  const pin = 'sha256/YlmHooYeaSUZ8Bufwii4lyuw65t1FZb9zPYOUwYUR84=';
  final link = Uri.parse(
    'vossken://server?url=https%3A%2F%2Fvault.example.com'
    '&pin=${Uri.encodeQueryComponent(pin)}&invite=${'A' * 43}',
  );
  bool isDesktop() => defaultTargetPlatform == TargetPlatform.macOS;
  Finder field(String key) => find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(EditableText),
  );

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
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final fakes = AppFakes();
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('I already have a vault'));
    await tap(tester, find.text('Join a synced vault'));
    expect(find.byType(JoinVaultScreen), findsOneWidget);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    await tester.pumpAndSettle();
    return fakes;
  }

  Future<void> toKeys(WidgetTester tester) async {
    await tester.enterText(field('address'), 'vault.example.com');
    await tester.enterText(field('pin'), pin);
    await tester.pump();
    await tap(tester, find.text('Check server'));
    await tap(tester, find.text('Use this server'));
    await tester.enterText(
      field('vaultId'),
      '7c3e 91a0 5bd4 2f68 e0b7 134d 8a9f 62c5',
    );
    await tester.enterText(field('password'), 'right');
    await tester.enterText(field('secretKey'), 'V1-KEY');
    await tester.pump();
  }

  testWidgets('joins a synced vault', variant: platforms, (tester) async {
    final fakes = await open(tester);
    expect(field('invite'), findsNothing);
    await toKeys(tester);
    await tap(tester, find.text('Join and download'));
    expect(find.byType(VaultJoinedScreen), findsOneWidget);
    expect(find.text('Every record checked'), findsOneWidget);
    expect(find.text('Test phone joined'), findsOneWidget);
    expect(fakes.secretKeys.stored, 'V1-KEY'.codeUnits);
    await tap(tester, find.text('Open vault'));
    expect(find.byType(VaultScreen), findsOneWidget);
    expect(find.byType(VaultJoinedScreen), findsNothing);
  });

  testWidgets('shows what is wrong at the field', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    await toKeys(tester);
    for (final (error, message) in [
      (VosskenError.wrongPassword, 'or Secret Key is wrong'),
      (VosskenError.invalidArgument, 'has a typo'),
    ]) {
      fakes.sync.failNext['join'] = VosskenException(error, 'Test');
      await tap(tester, find.text('Join and download'));
      expect(find.textContaining(message), findsOneWidget);
    }
    await tester.enterText(field('vaultId'), '7c3e');
    await tester.pump();
    await tap(tester, find.text('Join and download'));
    expect(
      find.textContaining('This vault ID isn’t complete'),
      findsOneWidget,
    );
    expect(fakes.session.state, VaultState.none);
  });

  testWidgets('takes a link that is opened meanwhile', variant: platforms, (
    tester,
  ) async {
    final fakes = await open(tester);
    fakes.serverLinks.accept(link);
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(field('pin')).controller.text,
      pin,
    );
    expect(find.textContaining('There is no vault on this'), findsNothing);
  });

  testWidgets('goes back to the server, then to Welcome', variant: platforms, (
    tester,
  ) async {
    await open(tester);
    await toKeys(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Check server'), findsOneWidget);
    expect(field('secretKey'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(JoinVaultScreen), findsNothing);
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
      await toKeys(tester);
      fakes.sync.failNext['join'] = const VosskenException(
        VosskenError.wrongPassword,
        'Test',
      );
      await tap(tester, find.text('Join and download'));
      expect(tester.takeException(), isNull);
      await tap(tester, find.text('Join and download'));
      expect(find.byType(VaultJoinedScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
