import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoApp, CupertinoIcons;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vossken_app/ui/core/themes/android_theme.dart';
import 'package:vossken_app/ui/core/themes/colors.dart';
import 'package:vossken_app/ui/core/themes/ios_theme.dart';
import 'package:vossken_app/ui/core/ui/info_card.dart';

void main() {
  Widget material(Brightness brightness, InfoCardTone tone) => MaterialApp(
    theme: brightness == Brightness.light
        ? AndroidTheme.light
        : AndroidTheme.dark,
    home: Scaffold(
      body: Builder(
        builder: (context) => InfoCard(
          message: 'Message',
          tone: tone,
          style: AndroidTheme.infoCardStyle(context),
        ),
      ),
    ),
  );

  Widget cupertino(Brightness brightness, InfoCardTone tone) => CupertinoApp(
    theme: IosTheme.data.copyWith(brightness: brightness),
    home: Center(
      child: Builder(
        builder: (context) => InfoCard(
          message: 'Message',
          tone: tone,
          style: IosTheme.infoCardStyle(context),
        ),
      ),
    ),
  );

  for (final (platform, app, infoIcon, warningIcon) in [
    ('Material', material, Icons.info_outline, Icons.warning_amber_rounded),
    (
      'Cupertino',
      cupertino,
      CupertinoIcons.info_circle,
      CupertinoIcons.exclamationmark_triangle,
    ),
  ]) {
    for (final (brightness, colors) in [
      (Brightness.light, VosskenColors.light),
      (Brightness.dark, VosskenColors.dark),
    ]) {
      for (final (tone, background, icon) in [
        (InfoCardTone.info, colors.infoContainer, infoIcon),
        (InfoCardTone.warning, colors.warningContainer, warningIcon),
      ]) {
        testWidgets(
          '$platform: shows the ${tone.name} style in ${brightness.name} mode',
          (tester) async {
            await tester.pumpWidget(app(brightness, tone));

            final box = tester.widget<DecoratedBox>(
              find.descendant(
                of: find.byType(InfoCard),
                matching: find.byType(DecoratedBox),
              ),
            );
            expect(find.text('Message'), findsOneWidget);
            expect(find.byIcon(icon), findsOneWidget);
            expect((box.decoration as BoxDecoration).color, background);
          },
        );
      }
    }
  }
}
