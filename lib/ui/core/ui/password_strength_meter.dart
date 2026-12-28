import 'package:flutter/widgets.dart';

import '../../../domain/models/password_strength/password_strength.dart';
import '../../../l10n/l10n.dart';

/// How a [PasswordStrengthMeter] shows one strength.
typedef PasswordStrengthLook = ({Color bar, Color text, IconData icon});

/// What a [PasswordStrengthMeter] takes from the platform's design language.
/// Each platform theme builds one, so the meter's layout stays shared.
class PasswordStrengthMeterStyle {
  const PasswordStrengthMeterStyle({
    required this.weak,
    required this.fair,
    required this.good,
    required this.strong,
    required this.trackColor,
    required this.iconSize,
    required this.labelStyle,
    required this.hintStyle,
    required this.barHeight,
    this.gap = 8,
  });

  final PasswordStrengthLook weak;
  final PasswordStrengthLook fair;
  final PasswordStrengthLook good;
  final PasswordStrengthLook strong;

  /// Colour of the bars that are not filled.
  final Color trackColor;

  final double iconSize;

  /// Takes the strength's colour on top.
  final TextStyle labelStyle;
  final TextStyle hintStyle;
  final double barHeight;

  /// Space between the bars and the label.
  final double gap;
}

/// Four-step bar with a label and hint for a [PasswordStrength].
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({
    super.key,
    required this.strength,
    required this.style,
  });

  final PasswordStrength strength;
  final PasswordStrengthMeterStyle style;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final (bars, look, label, hint) = switch (strength) {
      PasswordStrength.none || PasswordStrength.tooShort => (
        0,
        style.weak,
        l10n.passwordStrengthTooShort,
        l10n.passwordStrengthTooShortHint(PasswordStrength.minLength),
      ),
      PasswordStrength.weak => (
        1,
        style.weak,
        l10n.passwordStrengthWeak,
        l10n.passwordStrengthWeakHint,
      ),
      PasswordStrength.fair => (
        2,
        style.fair,
        l10n.passwordStrengthFair,
        l10n.passwordStrengthFairHint,
      ),
      PasswordStrength.good => (
        3,
        style.good,
        l10n.passwordStrengthGood,
        l10n.passwordStrengthGoodHint,
      ),
      PasswordStrength.strong => (
        4,
        style.strong,
        l10n.passwordStrengthStrong,
        l10n.passwordStrengthStrongHint,
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: style.gap,
      children: [
        Row(
          spacing: 4,
          children: [
            for (var i = 1; i <= 4; i++)
              Expanded(
                child: Container(
                  height: style.barHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: i <= bars ? look.bar : style.trackColor,
                  ),
                ),
              ),
          ],
        ),
        Semantics(
          liveRegion: true,
          child: Row(
            spacing: 6,
            children: [
              Icon(look.icon, size: style.iconSize, color: look.text),
              Text(label, style: style.labelStyle.copyWith(color: look.text)),
              Expanded(child: Text('· $hint', style: style.hintStyle)),
            ],
          ),
        ),
      ],
    );
  }
}
