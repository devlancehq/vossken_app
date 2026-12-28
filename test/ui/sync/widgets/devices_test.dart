import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/sync/sync_phase.dart';
import 'package:vossken_app/domain/models/sync/sync_status.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/sync/widgets/devices_screen.dart';
import 'package:vossken_app/ui/sync/widgets/server_pin_screen.dart';
import 'package:vossken_app/ui/sync/widgets/sync_screen.dart';

import '../../../../testing/app_fakes.dart';

/// Runs the whole app with devices that come and go and a sync that stopped.
void main() {
  const platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });
  const oldPin = 'sha256/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=';
  const newPin = 'sha256/YlmHooYeaSUZ8Bufwii4lyuw65t1FZb9zPYOUwYUR84=';
  const status = SyncStatus(
    on: true,
    origin: 'https://vault.example.com',
    pin: oldPin,
  );

  /// Some platforms write headings in capitals.
  Finder heading(String text) =>
      find.textContaining(RegExp('^$text\$', caseSensitive: false));
  bool isDesktop() => defaultTargetPlatform == TargetPlatform.macOS;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<AppFakes> start(
    WidgetTester tester, {
    double textScale = 1,
    SyncPhase phase = SyncPhase.idle,
    SyncStatus status = status,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = isDesktop()
          ? const Size(1280, 800)
          : const Size(360, 780);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final fakes = AppFakes()..unlock();
    fakes.session
      ..password = 'right'.codeUnits
      ..onDisk = VaultState.unlocked;
    fakes.sync.show(phase, status: status);
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    return fakes;
  }

  Future<void> openSync(WidgetTester tester) async {
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Sync').last);
    expect(find.byType(SyncScreen), findsOneWidget);
  }

  testWidgets('signs a device out and renames this one', variant: platforms, (
    tester,
  ) async {
    final fakes = await start(tester);
    await openSync(tester);
    await tap(tester, find.text('Devices'));
    expect(find.byType(DevicesScreen), findsOneWidget);
    expect(heading('2 devices'), findsOneWidget);

    await tap(tester, find.text('Sign out'));
    expect(find.text('Sign out Old laptop?'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(fakes.sync.revoked, isNull);
    await tap(tester, find.text('Sign out'));
    await tester.tap(find.text('Sign out').last);
    await tester.pumpAndSettle();
    expect(fakes.sync.revoked, 'two');
    expect(heading('1 device'), findsOneWidget);
    expect(find.text('Signed out'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();

    await tap(tester, find.text('Remove'));
    expect(fakes.log, contains('removeDevice'));
    expect(find.text('Old laptop'), findsNothing);
    expect(find.text('Remove'), findsNothing);
    expect(heading('1 device'), findsOneWidget);

    await tap(
      tester,
      find.text(isDesktop() ? 'Rename' : 'Rename this device'),
    );
    await tester.enterText(find.byType(EditableText).last, 'My phone');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Save'));
    expect(fakes.sync.deviceName, 'My phone');
    expect(find.textContaining('My phone ·'), findsOneWidget);
  });

  testWidgets('loads the devices again', variant: platforms, (tester) async {
    final fakes = await start(tester);
    await openSync(tester);
    fakes.sync.failNext['devices'] = const VosskenException(
      VosskenError.network,
      'Test',
    );
    await tap(tester, find.text('Devices'));
    expect(find.text('Sign out'), findsNothing);
    await tap(tester, find.text('Try again'));
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('takes a new pin', variant: platforms, (tester) async {
    final fakes = await start(tester, phase: SyncPhase.identityChanged);
    expect(find.textContaining('doesn’t match its pin'), findsOneWidget);
    await tap(tester, find.text('Open sync'));
    expect(heading('What can cause this'), findsOneWidget);
    expect(find.text('Devices'), findsNothing);
    await tap(tester, find.text('Enter new pin'));
    expect(find.byType(ServerPinScreen), findsOneWidget);
    expect(find.text(oldPin), findsOneWidget);
    final field = find.descendant(
      of: find.byKey(const ValueKey('pin')),
      matching: find.byType(EditableText),
    );
    await tester.enterText(field, newPin);
    await tester.pumpAndSettle();
    fakes.sync.failNext['setPin'] = const VosskenException(
      VosskenError.serverIdentityChanged,
      'Test',
    );
    await tap(tester, find.text('Save and check'));
    expect(find.textContaining('doesn’t match your server'), findsOneWidget);
    await tap(tester, find.text('Save and check'));
    expect(find.byType(ServerPinScreen), findsNothing);
    expect(find.byType(SyncScreen), findsOneWidget);
    expect(heading('What can cause this'), findsNothing);
    expect(fakes.sync.pin, newPin);
  });

  testWidgets('takes a changed password', variant: platforms, (tester) async {
    final fakes = await start(tester, phase: SyncPhase.loginNeeded);
    fakes.sync.failNext['relogin'] = const VosskenException(
      VosskenError.wrongPassword,
      'Test',
    );
    await tap(tester, find.text('Enter password'));
    await tester.enterText(find.byType(EditableText).last, 'right');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Continue'));
    expect(find.textContaining('didn’t accept this password'), findsOneWidget);
    await tap(tester, find.text('Continue'));
    expect(find.text('Enter your master password'), findsNothing);
    expect(find.text('Enter password'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('joins again on the page', variant: platforms, (tester) async {
    final fakes = await start(tester, phase: SyncPhase.signedOut);
    await tap(tester, find.text('Open sync'));
    expect(find.text('Signed out of sync'), findsOneWidget);
    await tap(tester, find.text('Join again'));
    await tester.enterText(find.byType(EditableText).last, 'right');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Join again').last);
    await tester.pumpAndSettle();
    expect(fakes.log, contains('rejoin'));
    expect(find.text('Signed out of sync'), findsNothing);
  });

  testWidgets('tells about new devices', variant: platforms, (tester) async {
    final fakes = await start(
      tester,
      status: status.copyWith(newDevices: 1),
    );
    const notice = 'A new device joined your vault.';
    expect(find.textContaining(notice), findsOneWidget);
    if (isDesktop()) {
      await tap(tester, find.bySemanticsLabel('Dismiss').last);
    } else {
      await tap(tester, find.text('Dismiss'));
    }
    expect(find.textContaining(notice), findsNothing);
    fakes.sync.show(
      SyncPhase.idle,
      status: status.copyWith(newDevices: 2),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('2 new devices joined'), findsOneWidget);
    await tap(tester, find.text('Review'));
    expect(find.byType(DevicesScreen), findsOneWidget);
    expect(fakes.sync.status.newDevices, 0);
  });

  testWidgets('has room for large text', variant: platforms, (tester) async {
    final fakes = await start(
      tester,
      textScale: 2,
      phase: SyncPhase.loginNeeded,
    );
    for (final phase in [SyncPhase.signedOut, SyncPhase.identityChanged]) {
      fakes.sync.show(phase, status: status);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tap(tester, find.text('Open sync'));
    await tap(tester, find.text('Enter new pin'));
    expect(tester.takeException(), isNull);
    fakes.sync.show(SyncPhase.idle, status: status);
    if (isDesktop()) {
      await tap(tester, find.text('Sync').last);
    } else {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
    await tap(tester, find.text('Devices'));
    await tap(tester, find.text('Sign out'));
    expect(tester.takeException(), isNull);
  });
}
