import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../themes/colors.dart';

/// An alert about a risk.
class WarningAlertDesktop extends StatelessWidget {
  const WarningAlertDesktop(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final vossken = context.vossken;
    return ShadAlert(
      icon: const Icon(LucideIcons.triangleAlert),
      iconColor: vossken.warning,
      decoration: ShadDecoration(
        border: ShadBorder.all(color: vossken.warningFill),
      ),
      descriptionStyle: ShadTheme.of(
        context,
      ).textTheme.muted.copyWith(color: vossken.onWarningContainer),
      description: Text(text),
    );
  }
}
