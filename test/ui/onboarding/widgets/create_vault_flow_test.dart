import 'dart:async';

import 'package:flutter/foundation.dart';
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

  testWidgets('goes back to Welcome', variant: platforms, (tester) async {
    await open(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(CreateVaultScreen), findsNothing);
  });
}
