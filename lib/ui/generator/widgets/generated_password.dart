import 'package:flutter/widgets.dart';

import '../../../domain/errors.dart';
import '../../../domain/models/generator/password_options.dart';
import '../../../domain/models/password_strength/password_strength.dart';
import '../../../l10n/l10n.dart';
import '../../core/error_text.dart';
import '../../core/themes/fonts.dart';
import '../../core/ui/password_strength_meter.dart';
import '../view_models/generator_viewmodel.dart';

/// The generated password, or why it is hidden. Always takes the height of
/// [lines], so that nothing below it moves when the password gets longer.
class GeneratedPassword extends StatelessWidget {
  const GeneratedPassword({
    super.key,
    required this.viewModel,
    required this.lines,
    required this.style,
    required this.messageStyle,
  });

  final GeneratorViewModel viewModel;
  final int lines;

  /// Needs a size and a height.
  final TextStyle style;
  final TextStyle messageStyle;

  @override
  Widget build(BuildContext context) {
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) *
        style.height!;
    final password = viewModel.visiblePassword;
    final reason = viewModel.hiddenReason;
    return SizedBox(
      width: double.infinity,
      height: (lineHeight * lines).ceilToDouble(),
      child: Center(
        // For large text.
        child: SingleChildScrollView(
          child: reason != null
              ? Text(
                  errorText(context.l10n, AppException(reason)),
                  textAlign: TextAlign.center,
                  style: messageStyle,
                )
              : Text(
                  _breakable(password ?? ''),
                  semanticsLabel: password,
                  textAlign: TextAlign.center,
                  style: style.copyWith(
                    fontFamily: VosskenFonts.mono,
                    letterSpacing: 0,
                    fontFeatures: VosskenFonts.separateCharacters,
                  ),
                ),
        ),
      ),
    );
  }

  /// Random characters fill each line, instead of breaking at the symbols.
  String _breakable(String password) => switch (viewModel.mode) {
    GeneratorMode.random => password.split('').join('\u200b'),
    GeneratorMode.passphrase => password,
  };
}

/// Always takes the height of the longest text, so that nothing below it
/// moves.
class GeneratedPasswordStrength extends StatelessWidget {
  const GeneratedPasswordStrength({
    super.key,
    required this.strength,
    required this.style,
  });

  final PasswordStrength strength;
  final PasswordStrengthMeterStyle style;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      for (final other in PasswordStrength.values)
        if (other != strength && other != PasswordStrength.none)
          Visibility(
            key: ValueKey(other),
            visible: false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: PasswordStrengthMeter(strength: other, style: style),
          ),
      if (strength != PasswordStrength.none)
        PasswordStrengthMeter(strength: strength, style: style),
    ],
  );
}
