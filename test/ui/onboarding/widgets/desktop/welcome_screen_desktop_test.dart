import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vossken_app/l10n/l10n.dart';
import 'package:vossken_app/ui/core/themes/desktop_theme.dart';
import 'package:vossken_app/ui/onboarding/widgets/desktop/welcome_screen_desktop.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    ThemeMode mode = ThemeMode.light,
  }) {
    return tester.pumpWidget(
      ShadApp(
        localizationsDelegates: localizationsDelegates,
        themeMode: mode,
        theme: DesktopTheme.light,
        darkTheme: DesktopTheme.dark,
        materialThemeBuilder: DesktopTheme.material,
        home: const WelcomeScreenDesktop(),
      ),
    );
  }

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('shows the content and both actions, ${mode.name}', (
      tester,
    ) async {
      await pump(tester, mode: mode);

      expect(find.text('Offline by default'), findsOneWidget);
      expect(find.text('No account, no email'), findsOneWidget);
      expect(find.text('Zero-knowledge sync'), findsOneWidget);
      expect(find.textContaining('phone'), findsNothing);
      expect(
        find.widgetWithText(ShadButton, 'Create a new vault'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(ShadButton, 'I already have a vault'),
        findsOneWidget,
      );
    });
  }

  testWidgets('gives filled and bordered buttons the same size', (
    tester,
  ) async {
    await pump(tester);
    final buttons = find.byType(ShadButton);
    expect(tester.getSize(buttons.at(0)).height, 40);
    expect(tester.getSize(buttons.at(1)), tester.getSize(buttons.at(0)));
  });

  testWidgets('opens the open-vault dialog and closes it again', (
    tester,
  ) async {
    await pump(tester);

    for (final close in [
      () => tester.tap(find.text('Cancel')),
      () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
    ]) {
      await tester.ensureVisible(find.text('I already have a vault'));
      await tester.tap(find.text('I already have a vault'));
      await tester.pumpAndSettle();
      expect(find.text('Open your vault'), findsOneWidget);
      expect(find.text('Join a synced vault'), findsOneWidget);
      expect(find.text('Restore from a backup file'), findsOneWidget);

      await close();
      await tester.pumpAndSettle();
      expect(find.text('Open your vault'), findsNothing);
    }
  });
}
