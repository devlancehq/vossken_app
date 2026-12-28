import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vossken_app/l10n/l10n.dart';
import 'package:vossken_app/ui/core/themes/android_theme.dart';
import 'package:vossken_app/ui/onboarding/widgets/android/welcome_screen_android.dart';

void main() {
  Future<void> pump(WidgetTester tester, ThemeData theme) {
    return tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: localizationsDelegates,
        theme: theme,
        home: const WelcomeScreenAndroid(),
      ),
    );
  }

  testWidgets('shows the welcome content and both actions', (tester) async {
    await pump(tester, AndroidTheme.light);

    expect(find.text('Your secrets, only on your devices'), findsOneWidget);
    expect(find.text('Offline by default'), findsOneWidget);
    expect(find.text('No account, no email'), findsOneWidget);
    expect(find.text('Zero-knowledge sync'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Create a new vault'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(OutlinedButton, 'I already have a vault'),
      findsOneWidget,
    );
  });

  testWidgets('opens the open-vault sheet from "I already have a vault"', (
    tester,
  ) async {
    await pump(tester, AndroidTheme.light);

    await tester.tap(find.text('I already have a vault'));
    await tester.pumpAndSettle();

    expect(find.text('Open your vault'), findsOneWidget);
    expect(find.text('Join a synced vault'), findsOneWidget);
    expect(find.text('Restore from a backup file'), findsOneWidget);
  });
}
