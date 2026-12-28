import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/ui/core/themes/android_theme.dart';
import 'package:vossken_app/ui/core/themes/colors.dart';
import 'package:vossken_app/ui/core/themes/fonts.dart';

void main() {
  test('uses the brand schemes and extension colours', () {
    expect(AndroidTheme.light.colorScheme, VosskenColorSchemes.light);
    expect(AndroidTheme.dark.colorScheme, VosskenColorSchemes.dark);
    expect(
      AndroidTheme.light.extension<VosskenColors>(),
      VosskenColors.light,
    );
    expect(AndroidTheme.dark.extension<VosskenColors>(), VosskenColors.dark);
  });

  test('marks focused inputs with the primary colour', () {
    final focused = AndroidTheme.light.inputDecorationTheme.focusedBorder;
    expect(focused?.borderSide.color, VosskenColorSchemes.light.primary);
  });

  test('uses Geist without letter spacing', () {
    final text = AndroidTheme.light.textTheme;
    expect(text.bodyLarge?.fontFamily, VosskenFonts.sans);
    expect(
      AndroidTheme.light.typography.englishLike.bodyLarge?.letterSpacing,
      0,
    );
  });
}
