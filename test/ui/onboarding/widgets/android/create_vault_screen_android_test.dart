import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vossken_app/l10n/l10n.dart';
import 'package:vossken_app/ui/core/themes/android_theme.dart';
import 'package:vossken_app/ui/onboarding/widgets/android/create_vault_screen_android.dart';

import '../../../../../testing/app_fakes.dart';

void main() {
  Future<void> pump(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: localizationsDelegates,
        theme: AndroidTheme.light,
        home: CreateVaultScreenAndroid(
          viewModel: AppFakes().createVault(),
        ),
      ),
    );
  }

  FilledButton createButton(WidgetTester tester) => tester.widget(
    find.widgetWithText(FilledButton, 'Create vault'),
  );

  testWidgets('enables Create vault once a fair password is repeated', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Create your master password'), findsOneWidget);
    expect(createButton(tester).onPressed, isNull);
    expect(find.text('Weak'), findsNothing);

    final fields = find.byType(TextField);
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

  testWidgets('keeps Create vault above the keyboard', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    await pump(tester);
    final button = find.widgetWithText(FilledButton, 'Create vault');
    final closed = tester.getRect(button);

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump();
    expect(tester.getRect(button), closed.translate(0, -300));

    tester.view.resetViewInsets();
    await tester.pump();
    expect(tester.getRect(button), closed);
  });

  testWidgets('shows and hides the password', (tester) async {
    await pump(tester);
    TextField first() =>
        tester.widget<TextField>(find.byType(TextField).at(0));

    expect(first().obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password').first);
    await tester.pump();
    expect(first().obscureText, isFalse);
  });

  testWidgets('keeps the repeated password when the first one is cleared', (
    tester,
  ) async {
    await pump(tester);

    await tester.enterText(find.byType(TextField).at(0), 'sunset');
    await tester.pump();
    await tester.enterText(find.byType(TextField).at(1), 'sunset fox');
    await tester.pump();
    await tester.enterText(find.byType(TextField).at(0), '');
    await tester.pump();

    expect(find.text('sunset fox'), findsOneWidget);
  });

  testWidgets('moves from the password to the repeat field on Next', (
    tester,
  ) async {
    await pump(tester);

    await tester.enterText(find.byType(TextField).at(0), 'sunset fox');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();

    final repeat = tester.widget<TextField>(find.byType(TextField).at(1));
    expect(repeat.focusNode?.hasFocus, isTrue);
  });
}
