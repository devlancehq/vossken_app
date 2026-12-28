import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../ui/password_strength_meter.dart';
import 'colors.dart';
import 'fonts.dart';

/// shadcn_ui theme in brand colours and fonts. The same on every desktop
/// system.
abstract final class DesktopTheme {
  static final ShadThemeData light = _build(
    brightness: Brightness.light,
    colors: const ShadColorScheme(
      background: Color(0xFFF7F8F9),
      foreground: Color(0xFF16171A),
      card: Color(0xFFFFFFFF),
      cardForeground: Color(0xFF16171A),
      popover: Color(0xFFFFFFFF),
      popoverForeground: Color(0xFF16171A),
      primary: Color(0xFFC2410C),
      primaryForeground: Color(0xFFFFFFFF),
      secondary: Color(0xFFEFF0F2),
      secondaryForeground: Color(0xFF16171A),
      muted: Color(0xFFEFF0F2),
      mutedForeground: Color(0xFF5F636B),
      accent: Color(0xFFEFF0F2),
      accentForeground: Color(0xFF16171A),
      destructive: Color(0xFFD42A37),
      destructiveForeground: Color(0xFFFFFFFF),
      border: Color(0xFFD7D9DD),
      input: Color(0xFFD7D9DD),
      ring: Color(0xFFC2410C),
      selection: Color(0x4DC2410C),
    ),
    primaryHover: const Color(0xFFA8350A),
  );

  static final ShadThemeData dark = _build(
    brightness: Brightness.dark,
    colors: const ShadColorScheme(
      background: Color(0xFF111214),
      foreground: Color(0xFFEDEEF0),
      card: Color(0xFF191A1D),
      cardForeground: Color(0xFFEDEEF0),
      popover: Color(0xFF191A1D),
      popoverForeground: Color(0xFFEDEEF0),
      primary: Color(0xFFFF7A2E),
      primaryForeground: Color(0xFF2A0F00),
      secondary: Color(0xFF222428),
      secondaryForeground: Color(0xFFEDEEF0),
      muted: Color(0xFF222428),
      mutedForeground: Color(0xFFA0A4AB),
      accent: Color(0xFF222428),
      accentForeground: Color(0xFFEDEEF0),
      destructive: Color(0xFFFF6369),
      destructiveForeground: Color(0xFF2A0508),
      border: Color(0xFF2E3136),
      input: Color(0xFF2E3136),
      ring: Color(0xFFFF7A2E),
      selection: Color(0x4DFF7A2E),
    ),
    primaryHover: const Color(0xFFFF9452),
  );

  /// Adds the brand colours to the Material theme that [ShadApp] creates.
  static ThemeData material(BuildContext context, ThemeData theme) =>
      theme.copyWith(
        extensions: [
          theme.brightness == Brightness.dark
              ? VosskenColors.dark
              : VosskenColors.light,
        ],
      );

  /// Desktop look for the shared [PasswordStrengthMeter].
  static PasswordStrengthMeterStyle strengthMeterStyle(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final vossken = context.vossken;
    final caption = captionStyle(context);
    return PasswordStrengthMeterStyle(
      weak: (
        bar: colors.destructive,
        text: colors.destructive,
        icon: LucideIcons.triangleAlert,
      ),
      fair: (
        bar: vossken.warningFill,
        text: vossken.warning,
        icon: LucideIcons.info,
      ),
      good: (
        bar: vossken.info,
        text: vossken.info,
        icon: LucideIcons.circleCheck,
      ),
      strong: (
        bar: vossken.successFill,
        text: vossken.success,
        icon: LucideIcons.badgeCheck,
      ),
      trackColor: colors.border,
      iconSize: 14,
      labelStyle: caption.copyWith(fontWeight: FontWeight.w600),
      hintStyle: caption,
      barHeight: 3,
      gap: 6,
    );
  }

  /// Small muted text, such as a label or a tip.
  static TextStyle captionStyle(BuildContext context) {
    final theme = ShadTheme.of(context);
    return theme.textTheme.muted.copyWith(
      fontSize: 12,
      height: 16 / 12,
      color: theme.colorScheme.mutedForeground,
    );
  }

  static ShadThemeData _build({
    required Brightness brightness,
    required ShadColorScheme colors,
    required Color primaryHover,
  }) {
    final base = ShadTextTheme(family: VosskenFonts.sans);
    final text = base.copyWith(
      small: base.small.copyWith(height: 20 / 14),
      muted: base.muted.copyWith(color: colors.mutedForeground),
    );
    final item = ShadItemTheme(
      titleStyle: text.small.copyWith(color: colors.foreground),
      descriptionStyle: text.muted,
      // More than any text here needs, so nothing is cut off.
      descriptionMaxLines: 10,
      contentSpacing: 2,
    );

    return ShadThemeData(
      brightness: brightness,
      colorScheme: colors,
      textTheme: text,
      primaryButtonTheme: ShadButtonTheme(hoverBackgroundColor: primaryHover),
      outlineButtonTheme: ShadButtonTheme(
        backgroundColor: colors.card,
        foregroundColor: colors.foreground,
        // The border adds 1 pixel on each side.
        sizesTheme: const ShadButtonSizesTheme(
          regular: ShadButtonSizeTheme(
            height: 38,
            padding: EdgeInsets.symmetric(horizontal: 15),
          ),
        ),
      ),
      inputTheme: ShadInputTheme(
        style: text.muted.copyWith(color: colors.foreground),
        decoration: ShadDecoration(
          color: colors.card,
          disableSecondaryBorder: true,
          // The padding makes up for the thicker border on focus.
          border: ShadBorder.all(
            width: 1,
            color: colors.input,
            padding: const EdgeInsets.all(1),
          ),
          focusedBorder: ShadBorder.all(
            width: 2,
            color: colors.ring,
            padding: EdgeInsets.zero,
            radius: const BorderRadius.all(Radius.circular(6)),
          ),
          errorBorder: ShadBorder.all(
            width: 1,
            color: colors.destructive,
            padding: const EdgeInsets.all(1),
            radius: const BorderRadius.all(Radius.circular(6)),
          ),
        ),
      ),
      checkboxTheme: ShadCheckboxTheme(
        // Without the border.
        size: 14,
        uncheckedColor: colors.card,
        padding: const EdgeInsetsDirectional.only(start: 10),
        checkboxPadding: EdgeInsets.zero,
        decoration: ShadDecoration(
          border: ShadBorder.all(
            width: 1,
            color: colors.primary,
            radius: const BorderRadius.all(Radius.circular(4)),
          ),
        ),
      ),
      cardTheme: const ShadCardTheme(shadows: []),
      primaryAlertTheme: ShadAlertTheme(
        iconSize: 16,
        iconColor: colors.mutedForeground,
        // Centres the icon on the first line of the text.
        iconPadding: const EdgeInsetsDirectional.only(top: 2, end: 12),
        decoration: ShadDecoration(
          color: colors.card,
          border: ShadBorder.all(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ),
      primaryItemTheme: item,
      outlineItemTheme: item.copyWith(
        backgroundColor: colors.card,
        hoverBackgroundColor: colors.accent,
        decoration: ShadDecoration(
          border: ShadBorder.all(
            width: 1,
            color: colors.border,
            radius: const BorderRadius.all(Radius.circular(8)),
          ),
          focusedBorder: ShadBorder.all(
            width: 1,
            color: colors.ring,
            radius: const BorderRadius.all(Radius.circular(8)),
          ),
        ),
      ),
      primaryDialogTheme: ShadDialogTheme(
        backgroundColor: colors.card,
        constraints: const BoxConstraints(maxWidth: 480),
        gap: 16,
      ),
      primaryToastTheme: ShadToastTheme(
        backgroundColor: colors.card,
        radius: const BorderRadius.all(Radius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        offset: const Offset(24, 24),
        constraints: const BoxConstraints(maxWidth: 420),
        mainAxisSize: MainAxisSize.min,
      ),
    );
  }
}
