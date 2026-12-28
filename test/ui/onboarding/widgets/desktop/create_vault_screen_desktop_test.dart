import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vossken_app/l10n/l10n.dart';
import 'package:vossken_app/ui/core/themes/desktop_theme.dart';
import 'package:vossken_app/ui/onboarding/widgets/desktop/create_vault_screen_desktop.dart';

import '../../../../../testing/app_fakes.dart';

void main() {
  Future<void> pump(WidgetTester tester) {
    return tester.pumpWidget(
      ShadApp(
        localizationsDelegates: localizationsDelegates,
        theme: DesktopTheme.light,
        materialThemeBuilder: DesktopTheme.material,
        home: CreateVaultScreenDesktop(
          viewModel: AppFakes().createVault(),
        ),
      ),
    );
  }

  ShadButton createButton(WidgetTester tester) =>
      tester.widget(find.widgetWithText(ShadButton, 'Create vault'));

  testWidgets('enables Create vault once a fair password is repeated', (
    tester,
  ) async {
    await pump(tester);
    expect(createButton(tester).enabled, isFalse);

    final fields = find.byType(ShadInput);
    await tester.enterText(fields.at(0), 'sunset fox river lantern');
    await tester.pump();
    expect(find.text('Good'), findsOneWidget);
    expect(find.text('· hard to guess'), findsOneWidget);

    await tester.enterText(fields.at(1), 'sunset fox');
    await tester.pump();
    expect(find.text('Passwords don’t match'), findsOneWidget);
    expect(createButton(tester).enabled, isFalse);

    await tester.enterText(fields.at(1), 'sunset fox river lantern');
    await tester.pump();
    expect(find.text('Passwords don’t match'), findsNothing);
    expect(createButton(tester).enabled, isTrue);
  });

  testWidgets('shows and hides the password', (tester) async {
    await pump(tester);
    ShadInput first() => tester.widget(find.byType(ShadInput).first);

    expect(first().obscureText, isTrue);
    await tester.tap(find.byIcon(LucideIcons.eye).first);
    await tester.pump();
    expect(first().obscureText, isFalse);
  });

  testWidgets('names the fields and their buttons for screen readers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);

    expect(
      tester.getSemantics(find.byType(EditableText).first),
      isSemantics(label: 'Master password', isTextField: true),
    );
    expect(
      find.bySemanticsLabel('Show password'),
      findsNWidgets(2),
    );
    semantics.dispose();
  });

  testWidgets('moves from the password to the repeat field on Enter', (
    tester,
  ) async {
    await pump(tester);

    await tester.enterText(find.byType(ShadInput).at(0), 'sunset fox');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();

    final repeat = tester.widget<ShadInput>(find.byType(ShadInput).at(1));
    expect(repeat.focusNode?.hasFocus, isTrue);
  });

  testWidgets('keeps its layout when a field gets focus or an error', (
    tester,
  ) async {
    await pump(tester);
    final fields = find.byType(ShadInput);
    final height = tester.getSize(fields.at(0)).height;
    expect(height, 40);
    expect(tester.getSize(fields.at(1)).height, height);

    await tester.enterText(fields.at(1), 'other');
    await tester.pump();
    expect(tester.getSize(fields.at(1)).height, height);
  });
}
