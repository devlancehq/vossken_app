import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vossken_app/domain/models/password_strength/password_strength.dart';
import 'package:vossken_app/l10n/l10n.dart';
import 'package:vossken_app/ui/core/themes/android_theme.dart';
import 'package:vossken_app/ui/core/themes/ios_theme.dart';
import 'package:vossken_app/ui/core/ui/password_strength_meter.dart';

void main() {
  final apps = <String, Widget Function(PasswordStrength)>{
    'Material': (strength) => MaterialApp(
      localizationsDelegates: localizationsDelegates,
      theme: AndroidTheme.light,
      home: Scaffold(
        body: Builder(
          builder: (context) => PasswordStrengthMeter(
            strength: strength,
            style: AndroidTheme.strengthMeterStyle(context),
          ),
        ),
      ),
    ),
    'Cupertino': (strength) => CupertinoApp(
      localizationsDelegates: localizationsDelegates,
      theme: IosTheme.data,
      home: Center(
        child: Builder(
          builder: (context) => PasswordStrengthMeter(
            strength: strength,
            style: IosTheme.strengthMeterStyle(context),
          ),
        ),
      ),
    ),
  };

  for (final MapEntry(key: platform, value: app) in apps.entries) {
    for (final (strength, label, filled) in [
      (PasswordStrength.tooShort, 'Too short', 0),
      (PasswordStrength.weak, 'Weak', 1),
      (PasswordStrength.fair, 'Fair', 2),
      (PasswordStrength.good, 'Good', 3),
      (PasswordStrength.strong, 'Strong', 4),
    ]) {
      testWidgets('$platform: shows $label with $filled filled bars', (
        tester,
      ) async {
        await tester.pumpWidget(app(strength));

        final meter = tester.widget<PasswordStrengthMeter>(
          find.byType(PasswordStrengthMeter),
        );
        final track = meter.style.trackColor.toARGB32();
        final bars = tester
            .widgetList<Container>(
              find.descendant(
                of: find.byType(Expanded),
                matching: find.byType(Container),
              ),
            )
            .map(
              (bar) => (bar.decoration! as BoxDecoration).color!.toARGB32(),
            );
        expect(find.text(label), findsOneWidget);
        expect(bars, hasLength(4));
        expect(bars.where((color) => color != track), hasLength(filled));
      });
    }
  }
}
