import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';

/// Shows or hides a secret value, such as a password.
class VisibilityButtonAndroid extends StatelessWidget {
  const VisibilityButtonAndroid({
    super.key,
    required this.obscured,
    required this.onPressed,
    this.label,
  });

  final bool obscured;
  final VoidCallback onPressed;

  /// Names the value in the tooltip, as in "Show password". Defaults to
  /// password.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = label ?? l10n.secretPassword;
    return IconButton(
      onPressed: onPressed,
      tooltip: obscured ? l10n.showSecret(name) : l10n.hideSecret(name),
      icon: Icon(
        obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
      ),
    );
  }
}
