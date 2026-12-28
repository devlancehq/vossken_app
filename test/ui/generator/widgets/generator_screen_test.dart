import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoSlider, CupertinoSwitch;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Slider, SwitchListTile;
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadSlider, ShadSwitch;
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/generator/password_options.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/generator/widgets/generated_password.dart';
import 'package:vossken_app/ui/generator/widgets/generator_view.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/item_samples.dart';

/// Runs the whole app and opens the generator as a user does.
void main() {
  const platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });
  final onDesktop = TargetPlatformVariant.only(TargetPlatform.macOS);
  bool isIos() => defaultTargetPlatform == TargetPlatform.iOS;
  bool isDesktop() => defaultTargetPlatform == TargetPlatform.macOS;

  Future<AppFakes> pump(
    WidgetTester tester, {
    Size? size,
    double textScale = 1,
    AppFakes? withFakes,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize =
          size ?? (isDesktop() ? const Size(1280, 800) : const Size(390, 852));
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final fakes = (withFakes ?? AppFakes())..unlock();
    fakes.session.onDisk = VaultState.unlocked;
    fakes.items.seed([ItemSamples.item(const [])]);
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Generator'));
    await tester.pumpAndSettle();
    expect(find.byType(GeneratorView), findsOneWidget);
    return fakes;
  }

  Finder password() => find.descendant(
    of: find.byType(GeneratedPassword),
    matching: find.byType(Text),
  );
  String shown(WidgetTester tester) =>
      tester.widget<Text>(password()).data!.replaceAll('\u200b', '');

  Finder slider() => find.byType(
    isDesktop()
        ? ShadSlider
        : isIos()
        ? CupertinoSlider
        : Slider,
  );
  Finder switches() => find.byType(
    isDesktop()
        ? ShadSwitch
        : isIos()
        ? CupertinoSwitch
        : SwitchListTile,
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('makes and copies passwords', variant: platforms, (
    tester,
  ) async {
    final fakes = await pump(tester);
    final first = shown(tester);
    expect(first, hasLength(20));

    await tap(tester, find.text('Regenerate'));
    final second = shown(tester);
    expect(second, isNot(first));

    await tester.tap(find.text('Copy'));
    await tester.pump();
    await tester.pump();
    expect(fakes.clipboard.sensitive, second);
    expect(
      find.text('Password copied'),
      isDesktop() ? findsOneWidget : findsNothing,
    );
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('changes the options', variant: platforms, (tester) async {
    final fakes = await pump(tester);
    PasswordOptions last() => fakes.generator.requests.last;

    expect(switches(), findsNWidgets(5));
    await tap(tester, switches().at(3));
    expect(last().symbols, isFalse);
    await tap(tester, switches().last);
    expect(last().noLookAlikes, isTrue);

    await tap(tester, find.text('Passphrase'));
    expect(switches(), findsNWidgets(3));
    expect(find.text('5 words'), findsOneWidget);
    expect(shown(tester), startsWith('word'));
    await tap(tester, switches().last);
    expect(last().hyphens, isFalse);

    await tap(tester, find.text('Random'));
    expect(find.text('20 characters'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(fakes.settings.settings.generator, last());
  });

  testWidgets('keeps everything in place at any length', variant: platforms, (
    tester,
  ) async {
    await pump(tester);
    List<Rect> places() => [
      for (final finder in [
        find.text('Copy'),
        find.text('Regenerate'),
        find.text('Random'),
        slider(),
        switches().first,
      ])
        tester.getRect(finder),
    ];
    final before = places();
    // The length stands at the end of its row.
    expect(
      tester.getRect(find.text('20 characters')).right,
      closeTo(tester.getRect(slider()).right, 9),
    );
    final track = tester.getRect(slider());
    for (final (x, length) in [
      (track.right + 60, PasswordOptions.maxLength),
      (track.left - 60, PasswordOptions.minLength),
    ]) {
      // From the thumb, which is at 20 or at the end.
      final from = tester.any(find.text('20 characters'))
          ? track.left + track.width * 12 / 56
          : track.right - 4;
      final drag = await tester.startGesture(Offset(from, track.center.dy));
      // The first move only starts the drag.
      await drag.moveBy(Offset(from < track.center.dx ? 25 : -25, 0));
      await tester.pump();
      await drag.moveTo(Offset(x, track.center.dy));
      await tester.pump();
      await drag.up();
      await tester.pumpAndSettle();
      expect(shown(tester), hasLength(length));
      expect(find.text('$length characters'), findsOneWidget);
      expect(places(), before);
    }
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('is only protected while it is open', variant: platforms, (
    tester,
  ) async {
    final fakes = await pump(tester);
    expect(fakes.screen.holders, 1);
    final before = shown(tester);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(fakes.screen.holders, 0);
    await tester.tap(find.text('Generator'));
    await tester.pumpAndSettle();
    expect(fakes.screen.holders, 1);
    expect(shown(tester), before);
  });

  testWidgets('tells why the password is hidden', variant: platforms, (
    tester,
  ) async {
    final fakes = await pump(tester);
    fakes.screen.isCaptured = true;
    await tester.pumpAndSettle();
    expect(
      shown(tester),
      'Stop recording or mirroring the screen to see this.',
    );
  });

  testWidgets('shows an error when no password is made', variant: platforms, (
    tester,
  ) async {
    final fakes = AppFakes();
    fakes.generator.failNext = const VosskenException(
      VosskenError.internal,
      'Test',
    );
    await pump(tester, withFakes: fakes);
    expect(find.textContaining('wrong'), findsWidgets);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  testWidgets('jumps to a click on the length', variant: onDesktop, (
    tester,
  ) async {
    await pump(tester);
    final track = tester.getRect(slider());
    for (final (part, length) in [(0.5, 36), (0.75, 50), (0.25, 22)]) {
      await tester.tapAt(
        Offset(track.left + track.width * part, track.center.dy),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(find.text('$length characters'), findsOneWidget);
      expect(shown(tester), hasLength(length));
    }
    // Dragging ends where the mouse is.
    final drag = await tester.startGesture(
      Offset(track.left + track.width * 0.25, track.center.dy),
      kind: PointerDeviceKind.mouse,
    );
    await drag.moveBy(const Offset(30, 0));
    await drag.moveTo(track.center);
    await drag.up();
    await tester.pumpAndSettle();
    expect(find.text('36 characters'), findsOneWidget);
    // Arrow keys take single steps.
    Focus.of(
      tester.element(
        find.descendant(of: slider(), matching: find.byType(MouseRegion)).last,
      ),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('37 characters'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('has shortcuts', variant: onDesktop, (tester) async {
    final fakes = await pump(tester);
    final before = shown(tester);
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
    }

    await press(LogicalKeyboardKey.keyR);
    expect(shown(tester), isNot(before));
    await press(LogicalKeyboardKey.keyC);
    expect(fakes.clipboard.sensitive, shown(tester));
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  for (final (label, size, scale) in [
    ('small screens', const Size(320, 568), 1.0),
    ('large text', null, 2.0),
  ]) {
    testWidgets('fits $label', variant: platforms, (tester) async {
      await pump(
        tester,
        size: isDesktop() && size != null ? const Size(720, 480) : size,
        textScale: scale,
      );
      expect(tester.takeException(), isNull);
      await tap(tester, find.text('Passphrase'));
      await tester.ensureVisible(switches().last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
