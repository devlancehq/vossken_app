import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vossken_app/ui/core/themes/desktop_theme.dart';
import 'package:vossken_app/ui/core/ui/desktop/dialog_desktop.dart';

void main() {
  testWidgets('keeps a tall dialog away from the window edges', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1000, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ShadApp(
        theme: DesktopTheme.light,
        home: Builder(
          builder: (context) => ShadButton(
            onPressed: () => showDialogDesktop<void>(
              context: context,
              barrierLabel: 'Close',
              builder: (context) => const ShadDialog(
                title: Text('Title'),
                actions: [Text('Done')],
                child: SizedBox(height: 2000),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final card = tester.getRect(
      find
          .descendant(
            of: find.byType(ShadDialog),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(card.top, 24);
    expect(card.bottom, 576);
    expect(tester.getRect(find.text('Done')).bottom, lessThan(576));

    await tester.tapAt(const Offset(500, 10));
    await tester.pumpAndSettle();
    expect(find.text('Title'), findsNothing);
  });
}
