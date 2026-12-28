import 'package:cupertino_ui/cupertino_ui.dart';

import '../ui/info_card.dart';
import '../ui/password_strength_meter.dart';
import 'colors.dart';

/// Cupertino theme with the brand colour as the tint. Every other colour comes
/// from [CupertinoColors], so the app keeps the system's look on iOS.
abstract final class IosTheme {
  static final CupertinoThemeData data = CupertinoThemeData(
    primaryColor: CupertinoDynamicColor.withBrightness(
      color: VosskenColorSchemes.light.primary,
      darkColor: VosskenColorSchemes.dark.primary,
    ),
    primaryContrastingColor: CupertinoDynamicColor.withBrightness(
      color: VosskenColorSchemes.light.onPrimary,
      darkColor: VosskenColorSchemes.dark.onPrimary,
    ),
    selectionHandleColor: CupertinoDynamicColor.withBrightness(
      color: VosskenColorSchemes.light.primary,
      darkColor: VosskenColorSchemes.dark.primary,
    ),
  );

  /// For text that explains a screen. Stronger than
  /// [CupertinoColors.secondaryLabel], which is too faint on the grouped
  /// background.
  static const supportingText = CupertinoDynamicColor.withBrightness(
    color: Color(0xFF3C3C43),
    darkColor: Color(0xFFEBEBF5),
  );

  /// Cupertino look for the shared [InfoCard].
  static InfoCardStyle infoCardStyle(BuildContext context) => InfoCardStyle(
    colors: context.vosskenIos,
    infoIcon: CupertinoIcons.info_circle,
    warningIcon: CupertinoIcons.exclamationmark_triangle,
    iconSize: 20,
    textStyle: CupertinoTheme.of(context).textTheme.footnote,
    borderRadius: BorderRadius.circular(12),
  );

  /// Cupertino look for the shared [PasswordStrengthMeter].
  static PasswordStrengthMeterStyle strengthMeterStyle(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final vossken = context.vosskenIos;
    final scheme = CupertinoTheme.brightnessOf(context) == Brightness.dark
        ? VosskenColorSchemes.dark
        : VosskenColorSchemes.light;
    final error = scheme.error;
    return PasswordStrengthMeterStyle(
      weak: (
        bar: error,
        text: error,
        icon: CupertinoIcons.exclamationmark_shield,
      ),
      fair: (
        bar: vossken.warningFill,
        text: vossken.warning,
        icon: CupertinoIcons.exclamationmark_shield,
      ),
      good: (
        bar: vossken.info,
        text: vossken.info,
        icon: CupertinoIcons.checkmark_shield,
      ),
      strong: (
        bar: vossken.successFill,
        text: vossken.success,
        icon: CupertinoIcons.checkmark_seal,
      ),
      trackColor: CupertinoColors.systemFill.resolveFrom(context),
      iconSize: 18,
      labelStyle: theme.textTheme.subheadline.copyWith(
        fontWeight: FontWeight.w600,
      ),
      hintStyle: theme.textTheme.footnote.copyWith(
        color: CupertinoColors.secondaryLabel.resolveFrom(context),
      ),
      barHeight: 6,
    );
  }
}

extension VosskenColorsCupertino on BuildContext {
  /// Brand colours for the current Cupertino brightness.
  VosskenColors get vosskenIos =>
      CupertinoTheme.brightnessOf(this) == Brightness.dark
      ? VosskenColors.dark
      : VosskenColors.light;
}

/// Apple text styles that [CupertinoTextThemeData] has no slot for, built on
/// its body style.
extension IosTextStyles on CupertinoTextThemeData {
  TextStyle get title1 => textStyle.copyWith(
    fontFamily: 'CupertinoSystemDisplay',
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.38,
  );

  TextStyle get title2 => textStyle.copyWith(
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.26,
  );

  TextStyle get title3 => textStyle.copyWith(
    fontSize: 20,
    height: 25 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.45,
  );

  TextStyle get subheadline => textStyle.copyWith(
    fontSize: 15,
    height: 20 / 15,
    letterSpacing: -0.23,
  );

  TextStyle get footnote => textStyle.copyWith(
    fontSize: 13,
    height: 18 / 13,
    letterSpacing: -0.08,
  );
}
