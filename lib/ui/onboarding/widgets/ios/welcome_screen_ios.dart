import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/vossken_logo.dart';
import 'open_vault_sheet_ios.dart';

class WelcomeScreenIos extends StatelessWidget {
  const WelcomeScreenIos({super.key});

  @override
  Widget build(BuildContext context) {
    final text = CupertinoTheme.of(context).textTheme;
    final l10n = context.l10n;

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 48, 16, 24),
                children: [
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: VosskenLogo(),
                  ),
                  const SizedBox(height: 16),
                  Text(l10n.welcomeTitle, style: text.title1),
                  const SizedBox(height: 16),
                  Text(
                    l10n.welcomeSubtitle,
                    style: text.textStyle.copyWith(
                      color: IosTheme.supportingText.resolveFrom(context),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CupertinoListSection.insetGrouped(
                    margin: EdgeInsets.zero,
                    topMargin: 0,
                    additionalDividerMargin:
                        IconListTileIos.additionalDividerMargin,
                    children: [
                      IconListTileIos(
                        icon: CupertinoIcons.wifi_slash,
                        title: l10n.welcomeOfflineTitle,
                        subtitle: l10n.welcomeOfflineSubtitle,
                      ),
                      IconListTileIos(
                        icon: CupertinoIcons.person_badge_minus,
                        title: l10n.welcomeNoAccountTitle,
                        subtitle: l10n.welcomeNoAccountSubtitle,
                      ),
                      IconListTileIos(
                        icon: CupertinoIcons.lock_shield,
                        title: l10n.welcomeZeroKnowledgeTitle,
                        subtitle: l10n.welcomeZeroKnowledgeSubtitle,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  ActionButtonIos(
                    onPressed: () => context.go(Routes.createVault),
                    label: l10n.welcomeCreateVault,
                  ),
                  ActionButtonIos.secondary(
                    onPressed: () => showOpenVaultSheetIos(context),
                    label: l10n.welcomeHaveVault,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
