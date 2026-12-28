import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/desktop/centered_page_desktop.dart';
import '../../../core/ui/vossken_logo.dart';
import 'onboarding_header_desktop.dart';
import 'open_vault_dialog_desktop.dart';

class WelcomeScreenDesktop extends StatelessWidget {
  const WelcomeScreenDesktop({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return CenteredPageDesktop(
      children: [
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: VosskenLogo(height: 72),
        ),
        OnboardingHeaderDesktop(
          title: l10n.welcomeTitleDesktop,
          subtitle: l10n.welcomeSubtitleDesktop,
        ),
        ShadCard(
          padding: EdgeInsets.zero,
          columnCrossAxisAlignment: CrossAxisAlignment.stretch,
          child: Column(
            children: [
              _Promise(
                icon: LucideIcons.cloudOff,
                title: l10n.welcomeOfflineTitle,
                subtitle: l10n.welcomeOfflineSubtitleDesktop,
              ),
              const ShadSeparator.horizontal(margin: EdgeInsets.zero),
              _Promise(
                icon: LucideIcons.userX,
                title: l10n.welcomeNoAccountTitle,
                subtitle: l10n.welcomeNoAccountSubtitle,
              ),
              const ShadSeparator.horizontal(margin: EdgeInsets.zero),
              _Promise(
                icon: LucideIcons.shieldCheck,
                title: l10n.welcomeZeroKnowledgeTitle,
                subtitle: l10n.welcomeZeroKnowledgeSubtitle,
              ),
            ],
          ),
        ),
        ShadButton(
          onPressed: () => context.go(Routes.createVault),
          child: Text(l10n.welcomeCreateVault),
        ),
        ShadButton.outline(
          onPressed: () => showOpenVaultDialogDesktop(context),
          child: Text(l10n.welcomeHaveVault),
        ),
      ],
    );
  }
}

class _Promise extends StatelessWidget {
  const _Promise({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ShadItem(
      decoration: ShadDecoration.none,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      gap: 14,
      media: Icon(
        icon,
        size: 20,
        color: ShadTheme.of(context).colorScheme.mutedForeground,
      ),
      title: Text(title),
      // As the child, the text keeps the icon centred.
      child: ShadItemDescription(child: Text(subtitle)),
    );
  }
}
