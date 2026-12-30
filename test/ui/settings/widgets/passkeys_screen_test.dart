import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSwitch;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadSwitch;
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/credentials/provider_status.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/settings/widgets/passkeys_screen.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/item_samples.dart';

/// Opens the page from the settings, as a user does.
void main() {
  const off = ProviderStatus(supported: true, passkeysSupported: true);
  final on = off.copyWith(passwordsEnabled: true, passkeysEnabled: true);
  const tooOld = ProviderStatus(outdatedSystem: '10');
  const onlyPasswords = ProviderStatus(supported: true, outdatedSystem: '13');
  const platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });

  Future<AppFakes> pump(
    WidgetTester tester,
    ProviderStatus status, {
    bool small = false,
    double textScale = 1,
  }) async {
    final isDesktop = defaultTargetPlatform == TargetPlatform.macOS;
    final size = switch ((isDesktop, small)) {
      (true, true) => const Size(800, 560),
      (true, false) => const Size(1280, 800),
      (false, true) => const Size(320, 568),
      (false, false) => const Size(390, 852),
    };
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final fakes = AppFakes()..unlock();
    fakes.session.onDisk = VaultState.unlocked;
    fakes.items.seed([ItemSamples.item(const [])]);
    fakes.credentials.nextStatus = status;
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    return fakes;
  }

  const title = 'Autofill & passkeys';

  Future<void> open(WidgetTester tester) async {
    final entry = find.text(title);
    await tester.scrollUntilVisible(
      entry,
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(entry);
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.byType(PasskeysScreen), findsOneWidget);
  }

  testWidgets('leads to the system settings and follows them', (
    tester,
  ) async {
    final fakes = await pump(tester, off);
    expect(find.text('Not set up'), findsOneWidget);
    await open(tester);
    await tester.tap(find.text('Open system settings').last);
    expect(fakes.log, contains('openSystemSettings'));

    fakes.credentials.nextStatus = on;
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('Change in system settings'), findsOneWidget);
    expect(find.text('Open system settings'), findsNothing);
  }, variant: platforms);

  testWidgets(
    'explains logins, 2FA codes and passkeys',
    (tester) async {
      await pump(tester, on);
      await open(tester);
      expect(find.text('Fill in a login'), findsOneWidget);
      final isIos = defaultTargetPlatform == TargetPlatform.iOS;
      expect(
        find.text(isIos ? 'Fill in a 2FA code' : 'Use a 2FA code'),
        findsOneWidget,
      );
      expect(find.text('Sign in with a passkey'), findsOneWidget);
      expect(
        find.text('Save a login'),
        isIos ? findsOneWidget : findsNothing,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  const apple = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });
  final toggle = find.byWidgetPredicate(
    (widget) => widget is CupertinoSwitch || widget is ShadSwitch,
  );
  bool isToggleOn(WidgetTester tester) => switch (tester.widget(toggle)) {
    CupertinoSwitch(:final value) => value,
    ShadSwitch(:final value) => value,
    _ => fail('No switch'),
  };

  testWidgets('suggests accounts only after turning it on', (tester) async {
    final fakes = await pump(tester, on);
    await open(tester);
    expect(isToggleOn(tester), isFalse);
    expect(find.textContaining('never shared'), findsOneWidget);
    expect(find.textContaining('the suggested account'), findsNothing);

    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(isToggleOn(tester), isTrue);
    expect(fakes.credentials.suggestAccounts, isTrue);
    expect(fakes.settings.settings.suggestAccounts, isTrue);
    expect(find.textContaining('the suggested account'), findsWidgets);
    expect(find.text('Fill in a 2FA code'), findsOneWidget);

    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(fakes.credentials.suggestAccounts, isFalse);
    expect(fakes.settings.settings.suggestAccounts, isFalse);
  }, variant: apple);

  testWidgets('says when the accounts can’t be suggested', (tester) async {
    final fakes = await pump(tester, on);
    fakes.credentials.failSuggest = AppError.suggestionsNotTurnedOn;
    await open(tester);
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('couldn’t be suggested'), findsOneWidget);
    expect(isToggleOn(tester), isFalse);
    expect(fakes.settings.settings.suggestAccounts, isFalse);
  }, variant: apple);

  testWidgets('has no suggestions while it is off', (tester) async {
    await pump(tester, off);
    await open(tester);
    expect(toggle, findsNothing);
    expect(find.text('Suggestions'), findsNothing);
  }, variant: platforms);

  testWidgets('has no suggestions on Android', (tester) async {
    await pump(tester, on);
    await open(tester);
    expect(find.text('Suggestions'), findsNothing);
    expect(find.text('Suggest my accounts'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('says when the system settings can’t be opened', (
    tester,
  ) async {
    final fakes = await pump(tester, off);
    fakes.credentials.canOpenSettings = false;
    await open(tester);
    await tester.tap(find.text('Open system settings').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('settings'), findsWidgets);
    expect(tester.takeException(), isNull);
  }, variant: platforms);

  testWidgets('is hidden while the system’s answer is unknown', (
    tester,
  ) async {
    await pump(tester, const ProviderStatus());
    expect(find.text(title), findsNothing);
  }, variant: platforms);

  testWidgets('says what is missing if only one of the two is on', (
    tester,
  ) async {
    final fakes = await pump(tester, off.copyWith(passkeysEnabled: true));
    expect(find.text('Partly on'), findsOneWidget);
    await open(tester);
    expect(find.textContaining('Only passkeys work'), findsOneWidget);
    expect(find.text('Open system settings'), findsNWidgets(2));

    fakes.credentials.nextStatus = off.copyWith(passwordsEnabled: true);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.textContaining('Only logins work'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('says why an old system is not supported', (tester) async {
    await pump(tester, tooOld);
    final (needs, has) = switch (defaultTargetPlatform) {
      TargetPlatform.android => ('Android 11', 'This phone has Android 10.'),
      TargetPlatform.iOS => ('iOS 17', 'This iPhone has iOS 10.'),
      _ => ('macOS 14', 'This Mac has macOS 10.'),
    };
    expect(find.text('Needs $needs or newer'), findsOneWidget);
    await open(tester);
    expect(find.text('Not supported'), findsOneWidget);
    expect(find.textContaining(has), findsOneWidget);
    expect(find.text('Copy and paste'), findsOneWidget);
    expect(find.text('Open system settings'), findsNothing);
    expect(find.text('How to turn it on'), findsNothing);
  }, variant: platforms);

  testWidgets('never mentions the version on a supported system', (
    tester,
  ) async {
    await pump(tester, on);
    await open(tester);
    expect(find.textContaining('supported'), findsNothing);
    expect(find.text('What you can do'), findsNothing);
  }, variant: platforms);

  testWidgets('explains missing passkeys where only passwords are supported', (
    tester,
  ) async {
    final fakes = await pump(tester, onlyPasswords);
    await open(tester);
    expect(find.text('Not set up'), findsOneWidget);
    expect(find.textContaining('This phone has Android 13.'), findsOneWidget);

    fakes.credentials.nextStatus = onlyPasswords.copyWith(
      passwordsEnabled: true,
    );
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('Fill in a login'), findsOneWidget);
    expect(find.text('Passkeys aren’t supported'), findsOneWidget);
    expect(find.text('Save a passkey'), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  for (final status in [off, on, tooOld]) {
    testWidgets('fits a small screen with large text ($status)', (
      tester,
    ) async {
      await pump(tester, status, small: true, textScale: 2);
      await open(tester);
      expect(tester.takeException(), isNull);
    }, variant: platforms);
  }
}
