import 'package:material_ui/material_ui.dart';

/// Brand colour schemes, used on every platform instead of system colours.
abstract final class VosskenColorSchemes {
  static const _primaryLight = Color(0xFFC2410C);
  static const _onPrimaryLight = Color(0xFFFFFFFF);
  static const _primaryContainerLight = Color(0xFFFFDBC8);
  static const _onPrimaryContainerLight = Color(0xFF351000);

  static const _primaryDark = Color(0xFFFF7A2E);
  static const _onPrimaryDark = Color(0xFF2A0F00);
  static const _primaryContainerDark = Color(0xFF5C2506);
  static const _onPrimaryContainerDark = Color(0xFFFFDBC8);

  static const _primaryFixed = Color(0xFFFFDBC8);
  static const _primaryFixedDim = Color(0xFFFFB68F);
  static const _onPrimaryFixed = Color(0xFF351000);
  static const _onPrimaryFixedVariant = Color(0xFF7A2E04);

  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: _primaryLight,
    onPrimary: _onPrimaryLight,
    primaryContainer: _primaryContainerLight,
    onPrimaryContainer: _onPrimaryContainerLight,
    primaryFixed: _primaryFixed,
    primaryFixedDim: _primaryFixedDim,
    onPrimaryFixed: _onPrimaryFixed,
    onPrimaryFixedVariant: _onPrimaryFixedVariant,
    secondary: Color(0xFF5F636B),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFFDBC8),
    onSecondaryContainer: Color(0xFF7A2E04),
    tertiary: Color(0xFF0B9A82),
    onTertiary: Color(0xFF032621),
    tertiaryContainer: Color(0xFFE2F7F3),
    onTertiaryContainer: Color(0xFF0A6656),
    error: Color(0xFFD42A37),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFDECEE),
    onErrorContainer: Color(0xFFA11A26),
    surface: Color(0xFFFBF4F0),
    onSurface: Color(0xFF16171A),
    onSurfaceVariant: Color(0xFF5F636B),
    surfaceBright: Color(0xFFFFFFFF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFDF8F5),
    surfaceContainer: Color(0xFFF6EAE4),
    surfaceContainerHigh: Color(0xFFFFFFFF),
    surfaceContainerHighest: Color(0xFFF2E4DC),
    outline: Color(0xFF7E838B),
    outlineVariant: Color(0xFFD7D9DD),
    inverseSurface: Color(0xFF08090A),
    onInverseSurface: Color(0xFFEDEEF0),
    inversePrimary: _primaryDark,
    surfaceTint: Colors.transparent,
    scrim: Color(0xFF000000),
    shadow: Color(0xFF000000),
  );

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: _primaryDark,
    onPrimary: _onPrimaryDark,
    primaryContainer: _primaryContainerDark,
    onPrimaryContainer: _onPrimaryContainerDark,
    primaryFixed: _primaryFixed,
    primaryFixedDim: _primaryFixedDim,
    onPrimaryFixed: _onPrimaryFixed,
    onPrimaryFixedVariant: _onPrimaryFixedVariant,
    secondary: Color(0xFFA0A4AB),
    onSecondary: Color(0xFF08090A),
    secondaryContainer: Color(0xFF5A2B12),
    onSecondaryContainer: Color(0xFFFFB68F),
    tertiary: Color(0xFF2ED3B7),
    onTertiary: Color(0xFF032621),
    tertiaryContainer: Color(0xFF0A2A25),
    onTertiaryContainer: Color(0xFF7FEBD8),
    error: Color(0xFFFF6369),
    onError: Color(0xFF2A0508),
    errorContainer: Color(0xFF2A1013),
    onErrorContainer: Color(0xFFFFB3B6),
    surface: Color(0xFF0F0A08),
    onSurface: Color(0xFFEDEEF0),
    onSurfaceVariant: Color(0xFFA0A4AB),
    surfaceBright: Color(0xFF3D2E26),
    surfaceContainerLowest: Color(0xFF0A0605),
    surfaceContainerLow: Color(0xFF16100D),
    surfaceContainer: Color(0xFF1C1410),
    surfaceContainerHigh: Color(0xFF241A15),
    surfaceContainerHighest: Color(0xFF33261F),
    outline: Color(0xFF6E727A),
    outlineVariant: Color(0xFF463830),
    inverseSurface: Color(0xFFFFFFFF),
    onInverseSurface: Color(0xFF16171A),
    inversePrimary: _primaryLight,
    surfaceTint: Colors.transparent,
    scrim: Color(0xFF000000),
    shadow: Color(0xFF000000),
  );
}

/// Brand colours that have no role in [ColorScheme].
@immutable
class VosskenColors extends ThemeExtension<VosskenColors> {
  const VosskenColors({
    required this.success,
    required this.successFill,
    required this.warning,
    required this.warningFill,
    required this.info,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  static const light = VosskenColors(
    success: Color(0xFF0A7563),
    successFill: Color(0xFF0B9A82),
    warning: Color(0xFF9A5B00),
    warningFill: Color(0xFFF5B544),
    info: Color(0xFF0B6BCB),
    infoContainer: Color(0xFFE6F1FC),
    onInfoContainer: Color(0xFF0A4F96),
    warningContainer: Color(0xFFFEF4E2),
    onWarningContainer: Color(0xFF8A4B00),
  );

  static const dark = VosskenColors(
    success: Color(0xFF2ED3B7),
    successFill: Color(0xFF2ED3B7),
    warning: Color(0xFFF5B544),
    warningFill: Color(0xFFF5B544),
    info: Color(0xFF52A8FF),
    infoContainer: Color(0xFF0B1D33),
    onInfoContainer: Color(0xFF9CCBFF),
    warningContainer: Color(0xFF2A1E08),
    onWarningContainer: Color(0xFFFFD68A),
  );

  /// Readable as text on surfaces.
  final Color success;

  /// For shapes such as bars, not for text.
  final Color successFill;

  /// Readable as text on surfaces.
  final Color warning;

  /// For shapes such as bars, not for text.
  final Color warningFill;

  final Color info;

  final Color infoContainer;
  final Color onInfoContainer;
  final Color warningContainer;
  final Color onWarningContainer;

  @override
  VosskenColors copyWith({
    Color? success,
    Color? successFill,
    Color? warning,
    Color? warningFill,
    Color? info,
    Color? infoContainer,
    Color? onInfoContainer,
    Color? warningContainer,
    Color? onWarningContainer,
  }) => VosskenColors(
    success: success ?? this.success,
    successFill: successFill ?? this.successFill,
    warning: warning ?? this.warning,
    warningFill: warningFill ?? this.warningFill,
    info: info ?? this.info,
    infoContainer: infoContainer ?? this.infoContainer,
    onInfoContainer: onInfoContainer ?? this.onInfoContainer,
    warningContainer: warningContainer ?? this.warningContainer,
    onWarningContainer: onWarningContainer ?? this.onWarningContainer,
  );

  @override
  VosskenColors lerp(VosskenColors? other, double t) {
    if (other == null) return this;
    return VosskenColors(
      success: Color.lerp(success, other.success, t)!,
      successFill: Color.lerp(successFill, other.successFill, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningFill: Color.lerp(warningFill, other.warningFill, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfoContainer: Color.lerp(
        onInfoContainer,
        other.onInfoContainer,
        t,
      )!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
    );
  }
}

extension VosskenColorsContext on BuildContext {
  VosskenColors get vossken => Theme.of(this).extension<VosskenColors>()!;
}
