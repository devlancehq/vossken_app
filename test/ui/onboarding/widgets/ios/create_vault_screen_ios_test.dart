import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/l10n/l10n.dart';
import 'package:vossken_app/ui/core/themes/ios_theme.dart';
import 'package:vossken_app/ui/onboarding/widgets/ios/create_vault_screen_ios.dart';

import '../../../../../testing/app_fakes.dart';

void main() {
  Future<void> pump(WidgetTester tester) {
    return tester.pumpWidget(
      CupertinoApp(
        theme: IosTheme.data,
        localizationsDelegates: localizationsDelegates,
        home: CreateVaultScreenIos(viewModel: AppFakes().createVault()),
      ),
    );
  }

  final fields = find.byType(CupertinoTextField);

  CupertinoButton createButton(WidgetTester tester) => tester.widget(
    find.widgetWithText(CupertinoButton, 'Create vault'),
  );

  testWidgets('enables Create vault once a fair password is repeated', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Master password'), findsWidgets);
    expect(find.text('MASTER PASSWORD'), findsOneWidget);
    expect(createButton(tester).onPressed, isNull);
    expect(find.text('Weak'), findsNothing);

    await tester.enterText(fields.at(0), 'sunset fox river lantern');
    await tester.pump();
    expect(find.text('Good'), findsOneWidget);

    await tester.enterText(fields.at(1), 'sunset fox');
    await tester.pump();
    expect(find.text('Passwords don’t match'), findsOneWidget);
    expect(createButton(tester).onPressed, isNull);

    await tester.enterText(fields.at(1), 'sunset fox river lantern');
    await tester.pump();
    expect(find.text('Passwords don’t match'), findsNothing);
    expect(createButton(tester).onPressed, isNotNull);
  });

  testWidgets('shows and hides the password', (tester) async {
    await pump(tester);
    CupertinoTextField first() => tester.widget(fields.at(0));

    expect(first().obscureText, isTrue);
    await tester.tap(find.byIcon(CupertinoIcons.eye).first);
    await tester.pump();
    expect(first().obscureText, isFalse);
  });

  testWidgets('keeps the repeated password when the first one is cleared', (
    tester,
  ) async {
    await pump(tester);

    await tester.enterText(fields.at(0), 'sunset');
    await tester.pump();
    await tester.enterText(fields.at(1), 'sunset fox');
    await tester.pump();
    await tester.enterText(fields.at(0), '');
    await tester.pump();

    expect(find.text('sunset fox'), findsOneWidget);
  });

  testWidgets('moves from the password to the repeat field on Next', (
    tester,
  ) async {
    await pump(tester);

    await tester.enterText(fields.at(0), 'sunset fox');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();

    final repeat = tester.widget<CupertinoTextField>(fields.at(1));
    expect(repeat.focusNode?.hasFocus, isTrue);
  });
}
