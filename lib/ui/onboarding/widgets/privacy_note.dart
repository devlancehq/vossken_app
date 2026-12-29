import 'package:flutter/widgets.dart';

import '../../../l10n/l10n.dart';

/// Says where to read how the app handles data. The whole line opens it,
/// because the coloured words alone are too small to tap.
class PrivacyNote extends StatefulWidget {
  const PrivacyNote({
    super.key,
    required this.style,
    required this.linkColor,
    this.padding = EdgeInsets.zero,
    required this.onPressed,
  });

  final TextStyle? style;
  final Color linkColor;

  /// Can be tapped too.
  final EdgeInsetsGeometry padding;
  final VoidCallback onPressed;

  @override
  State<PrivacyNote> createState() => _PrivacyNoteState();
}

class _PrivacyNoteState extends State<PrivacyNote> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final link = l10n.createVaultPrivacyLink;
    final text = l10n.createVaultPrivacy(link);
    final start = text.indexOf(link);

    return MergeSemantics(
      child: Semantics(
        link: true,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => widget.onPressed(),
            ),
          },
          onShowFocusHighlight: (value) => setState(() => _focused = value),
          onShowHoverHighlight: (value) => setState(() => _hovered = value),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onPressed,
            child: Padding(
              padding: widget.padding,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: text.substring(0, start)),
                    TextSpan(
                      text: link,
                      style: TextStyle(
                        color: widget.linkColor,
                        decoration: _focused || _hovered
                            ? TextDecoration.underline
                            : null,
                        decorationColor: widget.linkColor,
                      ),
                    ),
                    TextSpan(text: text.substring(start + link.length)),
                  ],
                ),
                style: widget.style,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
