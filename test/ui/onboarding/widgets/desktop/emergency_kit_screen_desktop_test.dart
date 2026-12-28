import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/l10n/l10n.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/core/themes/desktop_theme.dart';
import 'package:vossken_app/ui/onboarding/widgets/desktop/emergency_kit_screen_desktop.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../../testing/app_fakes.dart';
import '../../../../../testing/fakes/repositories/session_repository_fake.dart';

void main() {
  const secretKey = SessionRepositoryFake.secretKey;
  late AppFakes fakes;

  setUp(() => fakes = AppFakes()..unlock());

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      ShadApp(
        localizationsDelegates: localizationsDelegates,
        theme: DesktopTheme.light,
        materialThemeBuilder: DesktopTheme.material,
        home: EmergencyKitScreenDesktop(viewModel: fakes.emergencyKit()),
      ),
    );
    await tester.pump();
  }

  testWidgets('enables Continue once the key is confirmed as saved', (
    tester,
  ) async {
    await pump(tester);
    ShadButton button() =>
        tester.widget(find.widgetWithText(ShadButton, 'Continue'));

    expect(find.text(secretKey), findsOneWidget);
    expect(button().enabled, isFalse);

    await tester.ensureVisible(find.text('I saved my Secret Key'));
    await tester.tap(find.text('I saved my Secret Key'));
    await tester.pumpAndSettle();
    expect(button().enabled, isTrue);
  });

  testWidgets('copies the Secret Key as sensitive', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Copy'));
    await tester.pump();

    expect(fakes.clipboard.sensitive, secretKey);
    expect(find.text('Copied'), findsOneWidget);
  });

  testWidgets(
    'opens after creating a vault, with no way back',
    variant: TargetPlatformVariant.desktop(),
    (tester) async {
      fakes.session.state = VaultState.none;
      await tester.pumpWidget(
        MultiProvider(providers: fakes.providers, child: const MainApp()),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Create a new vault'));
      await tester.tap(find.text('Create a new vault'));
      await tester.pumpAndSettle();
      expect(find.text('Back'), findsOneWidget);

      final fields = find.byType(ShadInput);
      await tester.enterText(fields.at(0), 'sunset fox river lantern');
      await tester.enterText(fields.at(1), 'sunset fox river lantern');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.text('Save your Emergency Kit'), findsOneWidget);
      expect(find.text('Back'), findsNothing);
    },
  );

  testWidgets('saves the kit as a PDF and reports a failure', (tester) async {
    await pump(tester);
    fakes.kits.saveResult = const Result.error(
      AppException(AppError.fileFailed),
    );
    await tester.tap(find.text('Save as PDF'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(fakes.kits.saved?.secretKey, secretKey);
    expect(find.text('The file couldn’t be saved.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('says why there is no key and tries again', (tester) async {
    fakes.screen.failProtect = true;
    await pump(tester);
    expect(find.text(secretKey), findsNothing);
    expect(find.text('Copy'), findsNothing);

    fakes.screen.failProtect = false;
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();
    expect(find.text(secretKey), findsOneWidget);
  });
}
