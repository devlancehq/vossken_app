import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/l10n/l10n.dart';
import 'package:vossken_app/ui/core/themes/ios_theme.dart';
import 'package:vossken_app/ui/onboarding/widgets/ios/welcome_screen_ios.dart';

void main() {
  Future<void> pump(WidgetTester tester) {
    return tester.pumpWidget(
      CupertinoApp(
        theme: IosTheme.data,
        localizationsDelegates: localizationsDelegates,
        home: const WelcomeScreenIos(),
      ),
    );
  }

  testWidgets('shows the welcome content and both actions', (tester) async {
    await pump(tester);

    expect(find.text('Your secrets, only on your devices'), findsOneWidget);
    expect(find.text('Offline by default'), findsOneWidget);
    expect(find.text('No account, no email'), findsOneWidget);
    expect(find.text('Zero-knowledge sync'), findsOneWidget);
    expect(
      find.widgetWithText(CupertinoButton, 'Create a new vault'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(CupertinoButton, 'I already have a vault'),
      findsOneWidget,
    );
  });

  testWidgets('opens and cancels the open-vault sheet', (tester) async {
    await pump(tester);

    await tester.tap(find.text('I already have a vault'));
    await tester.pumpAndSettle();

    expect(find.text('Open your vault'), findsOneWidget);
    expect(find.text('Join a synced vault'), findsOneWidget);
    expect(find.text('Restore from a backup file'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Open your vault'), findsNothing);
  });

  testWidgets('closes the open-vault sheet when dragged down', (tester) async {
    await pump(tester);

    await tester.tap(find.text('I already have a vault'));
    await tester.pumpAndSettle();
    await tester.fling(
      find.text('Open your vault'),
      const Offset(0, 300),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('Open your vault'), findsNothing);
  });

  testWidgets('keeps the open-vault sheet after a short drag', (tester) async {
    await pump(tester);

    await tester.tap(find.text('I already have a vault'));
    await tester.pumpAndSettle();
    await tester.timedDrag(
      find.text('Open your vault'),
      const Offset(0, 40),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();
    expect(find.text('Open your vault'), findsOneWidget);
  });
}
