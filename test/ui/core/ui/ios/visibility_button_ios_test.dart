import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/l10n/l10n.dart';
import 'package:vossken_app/ui/core/themes/ios_theme.dart';
import 'package:vossken_app/ui/core/ui/ios/visibility_button_ios.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required bool obscured,
    required VoidCallback onPressed,
    String? label,
  }) {
    return tester.pumpWidget(
      CupertinoApp(
        theme: IosTheme.data,
        localizationsDelegates: localizationsDelegates,
        home: Center(
          child: VisibilityButtonIos(
            obscured: obscured,
            onPressed: onPressed,
            label: label,
          ),
        ),
      ),
    );
  }

  testWidgets('describes the action for each state', (tester) async {
    await pump(tester, obscured: true, onPressed: () {});
    expect(find.bySemanticsLabel('Show password'), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.eye), findsOneWidget);

    await pump(tester, obscured: false, onPressed: () {});
    expect(find.bySemanticsLabel('Hide password'), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.eye_slash), findsOneWidget);

    await pump(tester, obscured: true, onPressed: () {}, label: 'PIN');
    expect(find.bySemanticsLabel('Show PIN'), findsOneWidget);
  });

  testWidgets('calls onPressed when tapped', (tester) async {
    var taps = 0;
    await pump(tester, obscured: true, onPressed: () => taps++);
    await tester.tap(find.byType(VisibilityButtonIos));
    expect(taps, 1);
  });
}
