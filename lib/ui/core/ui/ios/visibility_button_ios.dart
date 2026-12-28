import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/l10n.dart';

/// Shows or hides a secret value, such as a password.
class VisibilityButtonIos extends StatelessWidget {
  const VisibilityButtonIos({
    super.key,
    required this.obscured,
    required this.onPressed,
    this.label,
  });

  final bool obscured;
  final VoidCallback onPressed;

  /// Names the value for screen readers, as in "Show password". Defaults to
  /// password.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = label ?? l10n.secretPassword;
    return Semantics(
      label: obscured ? l10n.showSecret(name) : l10n.hideSecret(name),
      excludeSemantics: true,
      button: true,
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        minimumSize: const Size.square(44),
        onPressed: () {
          HapticFeedback.selectionClick();
          onPressed();
        },
        child: Icon(
          obscured ? CupertinoIcons.eye : CupertinoIcons.eye_slash,
          size: 24,
        ),
      ),
    );
  }
}
