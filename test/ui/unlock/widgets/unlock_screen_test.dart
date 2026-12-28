import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/biometric/biometric_gate.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/onboarding/widgets/welcome_screen.dart';
import 'package:vossken_app/ui/unlock/widgets/unlock_screen.dart';
import 'package:vossken_app/ui/vault/widgets/vault_screen.dart';

import '../../../../testing/app_fakes.dart';

/// Runs the whole app, so routing and auto-lock are part of it.
void main() {
  const platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });

  final fields = find.byType(EditableText);
  final wrong = find.textContaining('doesn’t open your vault');

  Future<AppFakes> pump(
    WidgetTester tester, {
    void Function(AppFakes fakes)? prepare,
  }) async {
    final fakes = AppFakes()..lockedVault();
    fakes.session
      ..onDisk = VaultState.locked
      ..state = VaultState.unknown;
    prepare?.call(fakes);
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    return fakes;
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  testWidgets('opens Welcome without a vault', variant: platforms, (
    tester,
  ) async {
    await pump(
      tester,
      prepare: (fakes) => fakes.session.onDisk = VaultState.none,
    );
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('offers another try after a failed start', variant: platforms, (
    tester,
  ) async {
    await pump(
      tester,
      prepare: (fakes) => fakes.session.failNext['load'] = const AppException(
        AppError.storageUnavailable,
      ),
    );
    expect(find.textContaining('can’t use its storage'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(UnlockScreen), findsOneWidget);
  });

  testWidgets(
    'unlocks after a wrong password and locks again',
    variant: platforms,
    (tester) async {
      final fakes = await pump(tester);
      expect(find.text('Vossken is locked'), findsOneWidget);

      await tester.enterText(fields, 'wrong');
      await submit(tester);
      expect(wrong, findsOneWidget);
      expect(
        tester.widget<EditableText>(fields).focusNode.hasFocus,
        isTrue,
        reason: 'the password can be corrected right away',
      );

      await tester.enterText(fields, 'right');
      await tester.pump();
      expect(wrong, findsNothing);
      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();
      expect(find.byType(VaultScreen), findsOneWidget);
      expect(fakes.autoLock.isRunning, isTrue);

      await fakes.session.lock();
      await tester.pumpAndSettle();
      expect(find.byType(UnlockScreen), findsOneWidget);
      expect(fakes.autoLock.isRunning, isFalse);
      expect(
        tester.widget<EditableText>(fields).controller.text,
        isEmpty,
      );
    },
  );

  testWidgets('asks for a missing Secret Key', variant: platforms, (
    tester,
  ) async {
    await pump(tester, prepare: (fakes) => fakes.secretKeys.stored = null);
    await tester.enterText(fields, 'right');
    await submit(tester);
    expect(fields, findsNWidgets(2));
    expect(find.textContaining('can’t read your Secret Key'), findsOneWidget);
    expect(
      tester.widget<EditableText>(fields.at(1)).focusNode.hasFocus,
      isTrue,
    );

    await tester.enterText(fields.at(1), 'V1-KEY');
    await submit(tester);
    expect(find.byType(VaultScreen), findsOneWidget);
  });

  void biometricsOn(AppFakes fakes) => fakes.biometrics
    ..gateValue = const BiometricGate.ready()
    ..stored = [5, 5];
  final biometricButton = find.text('Unlock with fingerprint');

  testWidgets('unlocks with biometrics', variant: platforms, (tester) async {
    final fakes = await pump(tester, prepare: biometricsOn);
    expect(
      find.text('Use your fingerprint or your master password.'),
      findsOneWidget,
    );
    expect(
      fakes.log,
      isNot(contains('biometricPrompt')),
      reason: 'only the user opens the prompt',
    );
    expect(
      tester.widget<EditableText>(fields).focusNode.hasFocus,
      defaultTargetPlatform == TargetPlatform.macOS,
      reason: 'a keyboard would cover the button',
    );

    await tester.tap(biometricButton);
    await tester.pumpAndSettle();
    expect(find.byType(VaultScreen), findsOneWidget);
  });

  testWidgets('goes to the password from the prompt', variant: platforms, (
    tester,
  ) async {
    final fakes = await pump(tester, prepare: biometricsOn);
    fakes.biometrics.failNext['biometricPrompt'] = const AppException(
      AppError.biometricCancelled,
    );
    await tester.tap(biometricButton);
    await tester.pumpAndSettle();
    expect(find.byType(UnlockScreen), findsOneWidget);
    expect(tester.widget<EditableText>(fields).focusNode.hasFocus, isTrue);
  });

  testWidgets('tells why biometrics can’t be used', variant: platforms, (
    tester,
  ) async {
    for (final (reason, text) in [
      (BiometricReason.restart, 'restarted'),
      (BiometricReason.passwordTooOld, 'every 14 days'),
      (BiometricReason.lockout, 'Too many failed tries'),
      (BiometricReason.changed, 'changed'),
      (BiometricReason.unknown, 'once, then your fingerprint works again'),
    ]) {
      await pump(
        tester,
        prepare: (fakes) => fakes.biometrics.gateValue =
            BiometricGate.passwordRequired(reason),
      );
      expect(find.textContaining(text), findsOneWidget);
      expect(biometricButton, findsNothing);
      expect(tester.widget<EditableText>(fields).focusNode.hasFocus, isTrue);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('fits biometrics with large text', variant: platforms, (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 480)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester, prepare: biometricsOn);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits a small window with large text', variant: platforms, (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 480)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester, prepare: (fakes) => fakes.secretKeys.stored = null);
    await tester.enterText(fields, 'right');
    await submit(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tells the auto-lock about touches and keys', (tester) async {
    final fakes = await pump(tester);
    final before = fakes.autoLock.activities;
    await tester.tapAt(const Offset(5, 5));
    expect(fakes.autoLock.activities, greaterThan(before));

    final touched = fakes.autoLock.activities;
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    expect(fakes.autoLock.activities, greaterThan(touched));
  });

  testWidgets('labels the password field for screen readers', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final semantics = tester.ensureSemantics();
    await pump(tester);
    expect(find.byType(CupertinoTextField), findsOneWidget);
    expect(find.bySemanticsLabel('Master password'), findsOneWidget);
    expect(find.bySemanticsLabel('Show password'), findsOneWidget);
    semantics.dispose();
    debugDefaultTargetPlatformOverride = null;
  });
}
