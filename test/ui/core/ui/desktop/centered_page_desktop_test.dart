import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vossken_app/ui/core/themes/desktop_theme.dart';
import 'package:vossken_app/ui/core/ui/desktop/centered_page_desktop.dart';

void main() {
  const content = ValueKey('content');

  Future<void> pump(WidgetTester tester, {required double height}) {
    return tester.pumpWidget(
      ShadApp(
        theme: DesktopTheme.light,
        home: CenteredPageDesktop(
          children: [SizedBox(key: content, height: height)],
        ),
      ),
    );
  }

  testWidgets('centres the content in the window', (tester) async {
    await pump(tester, height: 200);
    expect(tester.getCenter(find.byKey(content)), const Offset(400, 300));

    tester.view
      ..physicalSize = const Size(1000, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pump();
    expect(tester.getCenter(find.byKey(content)), const Offset(500, 450));
  });

  testWidgets('keeps the top in place when the content grows', (tester) async {
    await pump(tester, height: 200);
    final top = tester.getTopLeft(find.byKey(content));
    await pump(tester, height: 280);
    expect(tester.getTopLeft(find.byKey(content)), top);
  });

  testWidgets('keeps a gap at the top and scrolls in a short window', (
    tester,
  ) async {
    await pump(tester, height: 900);
    expect(tester.getTopLeft(find.byKey(content)).dy, 40);

    await tester.drag(find.byKey(content), const Offset(0, -1000));
    await tester.pump();
    expect(tester.getBottomLeft(find.byKey(content)).dy, 600 - 40);
  });
}
