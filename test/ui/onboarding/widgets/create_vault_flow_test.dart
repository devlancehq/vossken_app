import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/onboarding/widgets/create_vault_screen.dart';
import 'package:vossken_app/ui/onboarding/widgets/emergency_kit_screen.dart';
import 'package:vossken_app/ui/onboarding/widgets/welcome_screen.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  const platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });

  Future<AppFakes> open(WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = defaultTargetPlatform == TargetPlatform.macOS
          ? const Size(1280, 800)
          : const Size(390, 852);
    addTearDown(tester.view.reset);
    final fakes = AppFakes();
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create a new vault'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateVaultScreen), findsOneWidget);
    return fakes;
  }

  testWidgets(
    'shows the Emergency Kit once the Secret Key is stored',
    variant: platforms,
    (tester) async {
      final fakes = await open(tester);
      const password = 'correct horse battery staple';
      for (final index in [0, 1]) {
        await tester.enterText(find.byType(EditableText).at(index), password);
      }
      await tester.pump();
      final gate = fakes.secretKeys.saveGate = Completer();
      await tester.tap(find.text('Create vault'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(fakes.session.isUnlocked, isTrue);
      expect(find.byType(CreateVaultScreen), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(EmergencyKitScreen), findsOneWidget);
    },
  );

  group('privacy policy', () {
    final note = find.textContaining('explains how we handle your data');
    final link = Uri.parse('https://vossken.com/privacy');

    testWidgets(
      'opens in the browser and keeps the page',
      variant: platforms,
      (
        tester,
      ) async {
        final fakes = await open(tester);
        await tester.enterText(find.byType(EditableText).first, 'sunset fox');
        await tester.tap(note);
        await tester.pumpAndSettle();
        expect(fakes.links.opened, [link]);
        expect(find.byType(CreateVaultScreen), findsOneWidget);
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText).first)
              .controller
              .text,
          'sunset fox',
        );
      },
    );

    testWidgets('is one link for screen readers', variant: platforms, (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      expect(
        tester.getSemantics(note),
        isSemantics(
          label: 'Our privacy\u00a0policy explains how we handle your data.',
          isLink: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets(
      'opens with the keyboard',
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      (tester) async {
        final fakes = await open(tester);
        Focus.of(tester.element(note)).requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(fakes.links.opened, [link]);
      },
    );

    testWidgets('tells when it can’t be opened', variant: platforms, (
      tester,
    ) async {
      final fakes = await open(tester);
      fakes.links.failOpen = true;
      await tester.tap(note);
      await tester.pumpAndSettle();
      expect(find.text('The link couldn’t be opened.'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });

    testWidgets('fits with large text', variant: platforms, (tester) async {
      await open(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        note,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('goes back to Welcome', variant: platforms, (tester) async {
    await open(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(CreateVaultScreen), findsNothing);
  });
}
