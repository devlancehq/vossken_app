import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/biometric_text.dart';
import '../../../core/themes/android_theme.dart';
import '../../../core/themes/colors.dart';
import '../../../core/ui/android/biometric_icon_android.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/info_card.dart';
import '../../../settings/view_models/settings_viewmodel.dart';
import '../../../settings/widgets/android/biometric_enable_dialog_android.dart';
import '../../../settings/widgets/settings_view.dart';
import '../vault_ready_step.dart';

/// Says that a restored or joined vault is ready to use.
class VaultReadyPageAndroid extends StatelessWidget {
  const VaultReadyPageAndroid({
    super.key,
    required this.title,
    required this.steps,
    this.warning,
    this.nextTitle,
    required this.nextChildren,
    required this.viewModel,
  });

  final String title;
  final List<VaultReadyStep> steps;
  final String? warning;

  /// The title of the list with [nextChildren] and the biometric unlock.
  final String? nextTitle;
  final List<Widget> nextChildren;
  final SettingsViewModel viewModel;

  Future<void> _changeBiometrics(BuildContext context, bool isOn) async {
    if (!isOn) return viewModel.turnOffBiometrics.execute();
    final error = await showBiometricEnableDialogAndroid(
      context,
      viewModel.biometricKind,
    );
    if (error != null && context.mounted) showErrorAndroid(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vossken = context.vossken;
    Widget row(VaultReadyStep step) => ListTile(
      leading: Icon(
        step.isComplete ? Icons.check_circle_outline : Icons.warning_amber,
        color: step.isComplete ? vossken.success : vossken.warning,
      ),
      title: Text(step.text),
    );
    return Scaffold(
      body: SettingsView(
        viewModel: viewModel,
        onError: showErrorAndroid,
        builder: (context) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                GroupedList(
                  children: [
                    for (final step in steps) row(step),
                  ],
                ),
                if (warning case final warning?) ...[
                  const SizedBox(height: 16),
                  InfoCard(
                    message: warning,
                    tone: InfoCardTone.warning,
                    style: AndroidTheme.infoCardStyle(context),
                  ),
                ],
                if (nextTitle case final title?)
                  GroupedListHeader(title)
                else
                  const SizedBox(height: 16),
                GroupedList(
                  children: [
                    ...nextChildren,
                    if (viewModel.hasBiometrics)
                      SwitchListTile(
                        secondary: GroupedListIcon(
                          biometricIconAndroid(viewModel.biometricKind),
                        ),
                        title: Text(
                          l10n.unlockBiometricAction(
                            viewModel.biometricKind.name,
                          ),
                        ),
                        subtitle: Text(
                          viewModel.canChangeBiometrics
                              ? l10n.settingsBiometricText
                              : viewModel.biometricKind.notEnrolled(l10n),
                        ),
                        value: viewModel.isBiometricUnlockOn,
                        onChanged: viewModel.canChangeBiometrics
                            ? (isOn) =>
                                  unawaited(_changeBiometrics(context, isOn))
                            : null,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        height: 80,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: FilledButton(
          style: AndroidTheme.largeButton(context),
          onPressed: () => context.go(Routes.vault),
          child: Text(l10n.vaultRestoredAction),
        ),
      ),
    );
  }
}
