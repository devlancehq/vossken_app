import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Title and introduction of an onboarding screen.
class OnboardingHeaderDesktop extends StatelessWidget {
  const OnboardingHeaderDesktop({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: theme.textTheme.h2.copyWith(
              color: theme.colorScheme.foreground,
            ),
          ),
        ),
        Text(
          subtitle,
          style: theme.textTheme.p.copyWith(
            height: 24 / 16,
            color: theme.colorScheme.mutedForeground,
          ),
        ),
      ],
    );
  }
}
