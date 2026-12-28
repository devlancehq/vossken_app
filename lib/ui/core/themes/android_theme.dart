import 'package:material_ui/material_ui.dart';

import '../ui/android/back_swipe_scope_android.dart';
import '../ui/info_card.dart';
import '../ui/password_strength_meter.dart';
import 'colors.dart';
import 'fonts.dart';

/// Material theme in brand colours and fonts. Dynamic colour is left out on purpose, so
/// the app looks the same on every device.
abstract final class AndroidTheme {
  static const double toolbarHeight = 64;

  static final ThemeData light = _build(
    VosskenColorSchemes.light,
    VosskenColors.light,
  );

  static final ThemeData dark = _build(
    VosskenColorSchemes.dark,
    VosskenColors.dark,
  );

  /// Material look for the shared [InfoCard].
  static InfoCardStyle infoCardStyle(BuildContext context) => InfoCardStyle(
    colors: context.vossken,
    infoIcon: Icons.info_outline,
    warningIcon: Icons.warning_amber_rounded,
    iconSize: 20,
    textStyle: Theme.of(context).textTheme.bodyMedium!,
    borderRadius: BorderRadius.circular(12),
  );

  /// Material look for the shared [PasswordStrengthMeter].
  static PasswordStrengthMeterStyle strengthMeterStyle(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final vossken = context.vossken;
    return PasswordStrengthMeterStyle(
      weak: (
        bar: colors.error,
        text: colors.error,
        icon: Icons.gpp_bad_outlined,
      ),
      fair: (
        bar: vossken.warningFill,
        text: vossken.warning,
        icon: Icons.gpp_maybe_outlined,
      ),
      good: (
        bar: vossken.info,
        text: vossken.info,
        icon: Icons.verified_user_outlined,
      ),
      strong: (
        bar: vossken.successFill,
        text: vossken.success,
        icon: Icons.verified_outlined,
      ),
      trackColor: colors.outlineVariant,
      iconSize: 18,
      labelStyle: text.titleSmall!,
      hintStyle: text.bodySmall!.copyWith(color: colors.onSurfaceVariant),
      barHeight: 6,
    );
  }

  /// Tall button for a screen's main actions.
  static ButtonStyle largeButton(BuildContext context) => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size.fromHeight(56)),
    textStyle: WidgetStatePropertyAll(Theme.of(context).textTheme.titleMedium),
  );

  static ThemeData _build(ColorScheme scheme, VosskenColors vossken) {
    final typography = Typography.material2021(colorScheme: scheme);

    return ThemeData(
      colorScheme: scheme,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: PageTransitionsBuilderAndroid()},
      ),
      fontFamily: VosskenFonts.sans,
      typography: typography.copyWith(
        englishLike: _untracked(typography.englishLike),
        dense: _untracked(typography.dense),
        tall: _untracked(typography.tall),
      ),
      extensions: [vossken],
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        toolbarHeight: toolbarHeight,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        modalBackgroundColor: scheme.surface,
      ),
      bottomAppBarTheme: BottomAppBarThemeData(color: scheme.surfaceContainer),
      inputDecorationTheme: InputDecorationTheme(
        border: const OutlineInputBorder(),
        // Stays neutral when the field has an error.
        suffixIconColor: scheme.onSurfaceVariant,
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.error)
                ? scheme.error
                : states.contains(WidgetState.focused)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      sliderTheme: SliderThemeData(
        // The current Material 3 look.
        // ignore: deprecated_member_use
        year2023: false,
        showValueIndicator: ShowValueIndicator.never,
        tickMarkShape: SliderTickMarkShape.noTickMark,
      ),
      switchTheme: SwitchThemeData(
        thumbIcon: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? const Icon(Icons.check)
              : null,
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withValues(alpha: 0.3),
        selectionHandleColor: scheme.primary,
      ),
    );
  }

  /// Material's letter spacing is tuned for Roboto and too wide for Geist.
  static TextTheme _untracked(TextTheme theme) =>
      theme.apply(letterSpacingFactor: 0);
}
