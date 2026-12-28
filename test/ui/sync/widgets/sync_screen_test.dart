import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/sync/sync_phase.dart';
import 'package:vossken_app/domain/models/sync/sync_result.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/l10n/l10n.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/sync/widgets/sync_screen.dart';
import 'package:vossken_app/ui/sync/widgets/sync_setup_screen.dart';
import 'package:vossken_app/ui/sync/widgets/sync_text.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/fakes/repositories/sync_repository_fake.dart';

/// Runs the whole app and turns sync on and off as a user does.
void main() {
  const platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });
  const pin = 'sha256/YlmHooYeaSUZ8Bufwii4lyuw65t1FZb9zPYOUwYUR84=';
  final invite = 'A' * 43;
  final link = Uri.parse(
    'vossken://server?url=https%3A%2F%2Fvault.example.com'
    '&pin=${Uri.encodeQueryComponent(pin)}&invite=$invite',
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

  Future<AppFakes> start(
    WidgetTester tester, {
    Size? size,
    bool locked = false,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize =
          size ?? (isDesktop() ? const Size(1280, 800) : const Size(390, 852));
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final fakes = AppFakes();
    if (locked) {
      fakes.lockedVault();
      fakes.session.onDisk = VaultState.locked;
    } else {
      fakes.unlock();
      fakes.session
        ..password = 'right'.codeUnits
        ..onDisk = VaultState.unlocked;
    }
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

  testWidgets('turns sync on', variant: platforms, (tester) async {
    final fakes = await start(tester);
    await openSync(tester);
    expect(find.text('Sync is off'), findsOneWidget);
    await tap(tester, find.text('Set up sync'));
    await tester.enterText(field('address'), 'vault.example.com');
    await tester.enterText(field('pin'), pin);
    await tester.enterText(field('invite'), invite);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Check server'));
    expect(find.text('Server checked'), findsOneWidget);
    await tap(tester, find.text('Use this server'));
    fakes.session.failNext['verifyPassword'] = const VosskenException(
      VosskenError.wrongPassword,
      'Test',
    );
    await tester.enterText(field('password'), 'wrong');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Encrypt and upload'));
    expect(
      find.text('This isn’t your master password. Try again.'),
      findsOneWidget,
    );
    await tester.enterText(field('password'), 'right');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Encrypt and upload'));
    expect(find.byType(SyncSetupScreen), findsNothing);
    expect(find.byType(SyncScreen), findsOneWidget);
    expect(find.text('Syncing…'), findsOneWidget);
    expect(fakes.sync.invite, invite);
    fakes.sync.show(SyncPhase.idle, lastSyncedAt: DateTime.now());
    await tester.pumpAndSettle();
    expect(find.text('Synced'), findsOneWidget);
    expect(find.textContaining('0123 4567 89ab cdef'), findsOneWidget);
  });

  testWidgets('shows a refused invite at its field', variant: platforms, (
    tester,
  ) async {
    final fakes = await start(tester);
    fakes.serverLinks.accept(link);
    await tester.pumpAndSettle();
    expect(find.byType(SyncSetupScreen), findsOneWidget);
    await tap(tester, find.text('Check server'));
    await tap(tester, find.text('Use this server'));
    await tester.enterText(field('password'), 'right');
    await tester.pumpAndSettle();
    fakes.sync.failNext['enableSync'] = const VosskenException(
      VosskenError.signUpNotAllowed,
      'Test',
    );
    await tap(tester, find.text('Encrypt and upload'));
    expect(
      find.textContaining('This invite code doesn’t work.'),
      findsOneWidget,
    );
    expect(
      tester.widget<EditableText>(field('invite')).controller.text,
      invite,
    );
    // Done from a link leads to the page about sync.
    await tap(tester, find.text('Check server'));
    await tap(tester, find.text('Use this server'));
    await tester.enterText(field('password'), 'right');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Encrypt and upload'));
    expect(find.byType(SyncScreen), findsOneWidget);
  });

  testWidgets('opens a link after the unlock', variant: platforms, (
    tester,
  ) async {
    final fakes = await start(tester, locked: true);
    fakes.serverLinks.accept(link);
    await tester.pumpAndSettle();
    expect(find.byType(SyncSetupScreen), findsNothing);
    fakes.unlock();
    await tester.pumpAndSettle();
    expect(find.byType(SyncSetupScreen), findsOneWidget);
    expect(
      tester.widget<EditableText>(field('address')).controller.text,
      'https://vault.example.com',
    );
  });

  testWidgets('says that a link is wrong', variant: platforms, (tester) async {
    final fakes = await start(tester);
    fakes.serverLinks.accept(Uri.parse('vossken://server'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('This setup link isn’t valid.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('goes back a step', variant: platforms, (tester) async {
    final fakes = await start(tester);
    await openSync(tester);
    fakes.serverLinks.accept(link);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Check server'));
    if (isDesktop()) {
      await tap(tester, find.text('Self-hosted server'));
    } else {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
    expect(find.text('Check server'), findsOneWidget);
    expect(
      tester.widget<EditableText>(field('pin')).controller.text,
      pin,
    );
  });

  testWidgets('the settings say where sync stands', variant: platforms, (
    tester,
  ) async {
    final fakes = await start(tester);
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(find.text('Off'), findsOneWidget);
    fakes.sync.show(SyncPhase.idle);
    await tester.pumpAndSettle();
    expect(find.text('On · vault.example.com'), findsOneWidget);
    fakes.sync.show(SyncPhase.signedOut);
    await tester.pumpAndSettle();
    expect(
      find.text('Signed out of sync · vault.example.com'),
      findsOneWidget,
    );
  });

  for (final deletes in [false, true]) {
    testWidgets(
      'turns sync off, ${deletes ? 'with' : 'without'} the copy',
      variant: platforms,
      (tester) async {
        final fakes = await start(tester);
        fakes.sync.show(SyncPhase.idle);
        await openSync(tester);
        await tap(tester, find.text('Turn off sync'));
        expect(find.text('Turn off sync?'), findsOneWidget);
        await tap(tester, find.text('Cancel'));
        expect(fakes.sync.deletedFromServer, isNull);
        await tap(tester, find.text('Turn off sync'));
        if (deletes) {
          await tap(tester, find.text('Delete everything from the server'));
          await tap(tester, find.text('Delete and turn off'));
        } else {
          await tap(tester, find.text('Turn off sync').last);
        }
        expect(fakes.sync.deletedFromServer, deletes);
        expect(find.text('Sync is off'), findsOneWidget);
      },
    );
  }

  testWidgets('fits large text and says what is wrong', variant: platforms, (
    tester,
  ) async {
    final fakes = await start(
      tester,
      size: isDesktop() ? const Size(900, 600) : const Size(320, 640),
    );
    fakes.sync.show(SyncPhase.idle);
    await openSync(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    for (final phase in SyncPhase.values) {
      fakes.sync.show(
        phase,
        status: phase == SyncPhase.off
            ? SyncRepositoryFake.onStatus.copyWith(on: false)
            : SyncRepositoryFake.onStatus.copyWith(quarantined: 2, pending: 3),
        problem: phase == SyncPhase.idle
            ? const VosskenException(VosskenError.network, 'Test')
            : null,
        lastResult: const SyncResult(withheld: 1),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$phase');
    }
    fakes.sync.show(SyncPhase.identityChanged);
    await tester.pumpAndSettle();
    expect(find.text('Server identity changed'), findsOneWidget);
  });

  testWidgets('the setup fits large text', variant: platforms, (tester) async {
    final fakes = await start(
      tester,
      size: isDesktop() ? const Size(900, 600) : const Size(320, 640),
    );
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    fakes.serverLinks.accept(link);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Check server'));
    await tap(tester, find.text('Use this server'));
    expect(find.text('Turn on sync'), findsOneWidget);
    await tap(tester, find.text('What the server can see'));
    expect(find.text('Your IP address'), findsOneWidget);
  });

  testWidgets('lists what the server can see', variant: platforms, (
    tester,
  ) async {
    final fakes = await start(tester);
    fakes.serverLinks.accept(link);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Check server'));
    await tap(tester, find.text('Use this server'));
    expect(find.text('Your IP address'), findsNothing);
    await tap(tester, find.text('What the server can see'));
    final l10n = lookupAppLocalizations(const Locale('en'));
    for (final text in [...serverSees(l10n), ...serverNeverSees(l10n)]) {
      expect(find.text(text), findsOneWidget);
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    } else {
      await tap(tester, find.text('Done'));
    }
    expect(find.text('Your IP address'), findsNothing);
    expect(find.text('Turn on sync'), findsOneWidget);
  });

  testWidgets('follows the app to the background', (tester) async {
    final fakes = await start(tester);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(fakes.sync.foreground, isFalse);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(fakes.sync.foreground, isTrue);
  });
}
