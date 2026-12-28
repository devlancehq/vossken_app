import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../centered_scroll_view.dart';

/// Page with one column in the middle of the window.
class CenteredPageDesktop extends StatelessWidget {
  const CenteredPageDesktop({
    super.key,
    this.spacing = 20,
    required this.children,
  });

  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: ShadTheme.of(context).colorScheme.background,
      child: CenteredScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing,
          children: children,
        ),
      ),
    );
  }
}
