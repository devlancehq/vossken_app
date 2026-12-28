import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/ui/core/ui/ios/keyboard_inset_guard_ios.dart';

void main() {
  late MediaQueryData media;

  Future<void> pump(WidgetTester tester, double keyboard) => tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: const Size(402, 874),
        viewPadding: const EdgeInsets.only(top: 62, bottom: 34),
        viewInsets: EdgeInsets.only(bottom: keyboard),
        padding: EdgeInsets.only(
          top: 62,
          bottom: (34 - keyboard).clamp(0, double.infinity),
        ),
      ),
      child: KeyboardInsetGuardIos(
        child: CupertinoApp(
          home: Builder(
            builder: (context) {
              media = MediaQuery.of(context);
              return const CupertinoPageScaffold(child: CupertinoTextField());
            },
          ),
        ),
      ),
    ),
  );

  testWidgets('keeps the height of a real keyboard', (tester) async {
    await pump(tester, 336);
    expect(media.viewInsets.bottom, 336);
    expect(media.padding.bottom, 0);
  });

  for (final keyboard in [-19616.8, -4355472.5, 4355472.5]) {
    testWidgets('treats a height of $keyboard as no keyboard', (tester) async {
      await pump(tester, keyboard);
      expect(tester.takeException(), isNull);
      expect(media.viewInsets.bottom, 0);
      expect(media.padding, const EdgeInsets.only(top: 62, bottom: 34));
    });
  }

  testWidgets('keeps what was typed', (tester) async {
    await pump(tester, 336);
    await tester.enterText(find.byType(CupertinoTextField), 'typed');
    await pump(tester, -19616.8);
    await pump(tester, 0);
    expect(find.text('typed'), findsOneWidget);
  });
}
