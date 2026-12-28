import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vossken_app/l10n/l10n.dart';
import 'package:vossken_app/ui/core/ui/android/visibility_button_android.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required bool obscured,
    required VoidCallback onPressed,
    String label = 'password',
  }) {
    return tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: localizationsDelegates,
        home: Scaffold(
          body: VisibilityButtonAndroid(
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
    expect(find.byTooltip('Show password'), findsOneWidget);

    await pump(tester, obscured: false, onPressed: () {});
    expect(find.byTooltip('Hide password'), findsOneWidget);

    await pump(tester, obscured: true, onPressed: () {}, label: 'PIN');
    expect(find.byTooltip('Show PIN'), findsOneWidget);
  });

  testWidgets('calls onPressed when tapped', (tester) async {
    var taps = 0;
    await pump(tester, obscured: true, onPressed: () => taps++);
    await tester.tap(find.byType(VisibilityButtonAndroid));
    expect(taps, 1);
  });
}
