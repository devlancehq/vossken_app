import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/l10n/l10n.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/core/themes/ios_theme.dart';
import 'package:vossken_app/ui/onboarding/widgets/ios/emergency_kit_screen_ios.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../../testing/app_fakes.dart';
import '../../../../../testing/fakes/repositories/session_repository_fake.dart';

void main() {
  const secretKey = SessionRepositoryFake.secretKey;
  late AppFakes fakes;

  setUp(() => fakes = AppFakes()..unlock());

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      CupertinoApp(
        theme: IosTheme.data,
        localizationsDelegates: localizationsDelegates,
        home: EmergencyKitScreenIos(
          viewModel: fakes.emergencyKit(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('enables Continue once the key is confirmed as saved', (
    tester,
  ) async {
    await pump(tester);
    CupertinoButton button() =>
        tester.widget(find.widgetWithText(CupertinoButton, 'Continue'));

    expect(find.text(secretKey), findsOneWidget);
    expect(button().onPressed, isNull);

    await tester.tap(find.text('I saved my Secret Key'));
    await tester.pump();
    expect(button().onPressed, isNotNull);
    expect(
      tester.widget<CupertinoCheckbox>(find.byType(CupertinoCheckbox)).value,
      isTrue,
    );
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
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      fakes.session.state = VaultState.none;
      await tester.pumpWidget(
        MultiProvider(providers: fakes.providers, child: const MainApp()),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoApp), findsOneWidget);

      await tester.tap(find.text('Create a new vault'));
      await tester.pumpAndSettle();

      final fields = find.byType(CupertinoTextField);
      await tester.enterText(fields.at(0), 'sunset fox river lantern');
      await tester.enterText(fields.at(1), 'sunset fox river lantern');
      await tester.pump();
      await tester.tap(find.text('Create vault'));
      await tester.pumpAndSettle();

      expect(find.text('Emergency Kit'), findsWidgets);
      expect(find.text('I saved my Secret Key'), findsOneWidget);
      expect(find.byType(CupertinoNavigationBarBackButton), findsNothing);
    },
  );

  testWidgets('saves the kit as a PDF and reports a failure', (tester) async {
    await pump(tester);
    fakes.kits.saveResult = const Result.error(
      AppException(AppError.fileFailed),
    );
    await tester.tap(find.text('Save as PDF'));
    await tester.pumpAndSettle();
    expect(fakes.kits.saved?.secretKey, secretKey);
    expect(find.text('The file couldn’t be saved.'), findsOneWidget);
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
