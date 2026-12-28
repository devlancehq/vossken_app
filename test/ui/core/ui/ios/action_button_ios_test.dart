import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/ui/core/themes/ios_theme.dart';
import 'package:vossken_app/ui/core/ui/ios/action_button_ios.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget button) => tester.pumpWidget(
    CupertinoApp(
      theme: IosTheme.data,
      home: Center(child: button),
    ),
  );

  testWidgets('is 50 points tall and calls onPressed', (tester) async {
    var taps = 0;
    for (final button in [
      ActionButtonIos(label: 'Go', onPressed: () => taps++),
      ActionButtonIos.secondary(label: 'Go', onPressed: () => taps++),
    ]) {
      await pump(tester, button);
      expect(tester.getSize(find.byType(CupertinoButton)).height, 50);
      await tester.tap(find.text('Go'));
    }
    expect(taps, 2);
  });

  testWidgets('shows an activity indicator while busy', (tester) async {
    await pump(
      tester,
      const ActionButtonIos(label: 'Go', busy: true, onPressed: null),
    );
    expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
    expect(find.text('Go'), findsNothing);
  });
}
