import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/themes/android_theme.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/vossken_logo.dart';
import 'open_vault_sheet_android.dart';

class WelcomeScreenAndroid extends StatelessWidget {
  const WelcomeScreenAndroid({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final dark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 48, 16, 24),
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: EdgeInsetsDirectional.only(start: 4),
                  child: VosskenLogo(),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 4),
                child: Text(
                  l10n.welcomeTitle,
                  style: text.headlineMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 4),
                child: Text(
                  l10n.welcomeSubtitle,
                  style: text.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GroupedList(
                children: [
                  ListTile(
                    leading: const GroupedListIcon(
                      Icons.cloud_off_outlined,
                    ),
                    title: Text(l10n.welcomeOfflineTitle),
                    subtitle: Text(l10n.welcomeOfflineSubtitle),
                  ),
                  ListTile(
                    leading: const GroupedListIcon(
                      Icons.person_off_outlined,
                    ),
                    title: Text(l10n.welcomeNoAccountTitle),
                    subtitle: Text(l10n.welcomeNoAccountSubtitle),
                  ),
                  ListTile(
                    leading: const GroupedListIcon(
                      Icons.shield_outlined,
                    ),
                    title: Text(l10n.welcomeZeroKnowledgeTitle),
                    subtitle: Text(l10n.welcomeZeroKnowledgeSubtitle),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Here a snackbar shows above the buttons instead of over them.
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                FilledButton(
                  style: AndroidTheme.largeButton(context),
                  onPressed: () => context.go(Routes.createVault),
                  child: Text(l10n.welcomeCreateVault),
                ),
                OutlinedButton(
                  style: AndroidTheme.largeButton(context),
                  onPressed: () => showOpenVaultSheetAndroid(context),
                  child: Text(l10n.welcomeHaveVault),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
