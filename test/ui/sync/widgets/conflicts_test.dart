import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/conflict/conflict_choice.dart';
import 'package:vossken_app/domain/models/sync/sync_phase.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/sync/widgets/sync_screen.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/conflict_samples.dart';

/// Runs the whole app with items that were changed in two places.
void main() {
  const platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });
  bool isDesktop() => defaultTargetPlatform == TargetPlatform.macOS;

  Finder heading(String text) =>
      find.textContaining(RegExp('^$text\$', caseSensitive: false));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<AppFakes> start(
    WidgetTester tester, {
    double textScale = 1,
    bool knowsOrigins = true,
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
    fakes.session.onDisk = VaultState.unlocked;
    final conflicts = [
      testConflict('a', 'GitHub', knowsOrigins: knowsOrigins),
      testConflict('b', 'Home Wi-Fi', knowsOrigins: knowsOrigins),
    ];
    fakes.conflicts.seed(conflicts);
    fakes.items.seed([
      for (final conflict in conflicts) ...[conflict.item, conflict.copy],
    ]);
    fakes.items.secrets.addAll({'a-pass': 'new', 'a-pass2': 'old'});
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    return fakes;
  }

  testWidgets('chooses what to keep', variant: platforms, (tester) async {
    final fakes = await start(tester);
    expect(find.textContaining('2 items were changed'), findsOneWidget);
    await tap(tester, find.text('Review'));
    expect(heading('2 items to check'), findsOneWidget);
    expect(
      find.textContaining('Also changed on MacBook Air'),
      findsNWidgets(2),
    );

    await tap(tester, find.text('GitHub').last);
    expect(find.text('Choose what to keep'), findsOneWidget);
    expect(
      find.text(
        '“GitHub” was changed on MacBook Air and on this device before they '
        'synced.',
      ),
      findsOneWidget,
    );
    expect(find.text('Current: sam\nOther: sam.old'), findsOneWidget);
    expect(find.text('Email · same'), findsOneWidget);
    expect(find.textContaining('Current: Not in this version'), findsOne);
    expect(find.text('Current: new\nOther: old'), findsNothing);
    await tap(
      tester,
      defaultTargetPlatform == TargetPlatform.android
          ? find.byTooltip('Show Password')
          : find.bySemanticsLabel('Show Password').last,
    );
    expect(find.text('Current: new\nOther: old'), findsOneWidget);

    await tap(tester, find.textContaining('Other version ·'));
    await tap(tester, find.text('Keep this choice'));
    expect(fakes.conflicts.choices, {'a-copy': ConflictChoice.other});
    expect(fakes.screen.holders, 0);
    expect(heading('1 item to check'), findsOneWidget);

    await tap(tester, find.text('Home Wi-Fi').last);
    await tap(tester, find.text('Both, as separate items'));
    await tap(tester, find.text('Keep this choice'));
    expect(fakes.conflicts.choices['b-copy'], ConflictChoice.both);
    expect(find.text('All checked'), findsOneWidget);
    expect(find.text('GitHub: other version kept'), findsOneWidget);
    expect(find.text('Home Wi-Fi: both versions kept'), findsOneWidget);

    await tap(tester, find.text('Done'));
    expect(find.textContaining('changed in two places'), findsNothing);
  });

  testWidgets('keeps everything on cancel', variant: platforms, (
    tester,
  ) async {
    final fakes = await start(tester);
    await tap(tester, find.text('Review'));
    await tap(tester, find.text('GitHub').last);
    if (defaultTargetPlatform == TargetPlatform.android) {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    } else {
      await tap(tester, find.text('Cancel'));
    }
    expect(heading('2 items to check'), findsOneWidget);
    expect(fakes.conflicts.choices, isEmpty);
  });

  testWidgets('goes back when it was settled elsewhere', variant: platforms, (
    tester,
  ) async {
    final fakes = await start(tester);
    await tap(tester, find.text('Review'));
    await tap(tester, find.text('GitHub').last);
    fakes.conflicts.remove('a-copy');
    await tester.pumpAndSettle();
    expect(find.text('Choose what to keep'), findsNothing);
    expect(heading('1 item to check'), findsOneWidget);
  });

  testWidgets('tells when it fails', variant: platforms, (tester) async {
    final fakes = await start(tester);
    fakes.conflicts.failNext['listConflicts'] = const VosskenException(
      VosskenError.ioError,
      'Test',
    );
    await tap(tester, find.text('Review'));
    await tap(tester, find.text('Try again'));
    await tap(tester, find.text('GitHub').last);
    fakes.conflicts.failNext['resolveConflict'] = const VosskenException(
      VosskenError.conflict,
      'Test',
    );
    await tap(tester, find.text('Keep this choice'));
    expect(find.textContaining('changed'), findsWidgets);
    expect(fakes.conflicts.choices, isEmpty);
    expect(find.text('Choose what to keep'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('opens from the sync page', variant: platforms, (tester) async {
    final fakes = await start(tester);
    fakes.sync.show(SyncPhase.idle);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Sync').last);
    expect(find.byType(SyncScreen), findsOneWidget);
    expect(find.text('2 to check · Both versions kept'), findsOneWidget);
    await tap(tester, find.text('Conflict copies'));
    expect(heading('2 items to check'), findsOneWidget);
  });

  testWidgets('fits large text', variant: platforms, (tester) async {
    await start(tester, textScale: 2, knowsOrigins: false);
    await tap(tester, find.text('Review'));
    expect(find.text('Two versions'), findsNWidgets(2));
    await tap(tester, find.text('GitHub').last);
    expect(find.text('There are two versions of “GitHub”.'), findsOneWidget);
    await tap(tester, find.text('Keep this choice'));
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(heading('1 item to check'), findsOneWidget);
  });
}
