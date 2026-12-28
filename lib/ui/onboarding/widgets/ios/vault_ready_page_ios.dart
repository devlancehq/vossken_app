import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/biometric_text.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/biometric_icon.dart';
import '../../../core/ui/info_card.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/bottom_bar_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../../settings/view_models/settings_viewmodel.dart';
import '../../../settings/widgets/ios/biometric_enable_dialog_ios.dart';
import '../../../settings/widgets/settings_view.dart';
import '../vault_ready_step.dart';

/// Says that a restored or joined vault is ready to use.
class VaultReadyPageIos extends StatelessWidget {
  const VaultReadyPageIos({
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
    final error = await showBiometricEnableDialogIos(
      context,
      viewModel.biometricKind,
    );
    if (error != null && context.mounted) {
      unawaited(showErrorIos(context, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = CupertinoTheme.of(context).textTheme;
    final colors = IosTheme.infoCardStyle(context).colors;
    Widget row(VaultReadyStep step) => CupertinoListTile(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      leadingSize: 22,
      leading: Icon(
        step.isComplete
            ? CupertinoIcons.checkmark_circle
            : CupertinoIcons.exclamationmark_triangle,
        size: 22,
        color: step.isComplete ? colors.success : colors.warning,
      ),
      title: Text(step.text, maxLines: 3),
    );
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      child: SettingsView(
        viewModel: viewModel,
        onError: showErrorIos,
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [
                      Semantics(
                        header: true,
                        liveRegion: true,
                        child: Text(
                          title,
                          style: text.title2.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      CupertinoListSection.insetGrouped(
                        margin: EdgeInsets.zero,
                        topMargin: 0,
                        additionalDividerMargin: 36,
                        children: [
                          for (final step in steps) row(step),
                        ],
                      ),
                      if (warning case final warning?)
                        InfoCard(
                          message: warning,
                          tone: InfoCardTone.warning,
                          style: IosTheme.infoCardStyle(context),
                        ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 6,
                        children: [
                          if (nextTitle case final title?)
                            Semantics(
                              header: true,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: SectionCaptionIos(
                                  title.toUpperCase(),
                                ),
                              ),
                            ),
                          CupertinoListSection.insetGrouped(
                            margin: EdgeInsets.zero,
                            topMargin: 0,
                            additionalDividerMargin:
                                IconListTileIos.additionalDividerMargin,
                            children: [
                              ...nextChildren,
                              if (viewModel.hasBiometrics)
                                IconListTileIos(
                                  icon: biometricIcon(viewModel.biometricKind),
                                  title: l10n.unlockBiometricAction(
                                    viewModel.biometricKind.name,
                                  ),
                                  subtitle: viewModel.canChangeBiometrics
                                      ? l10n.settingsBiometricText
                                      : viewModel.biometricKind.notEnrolled(
                                          l10n,
                                        ),
                                  trailing: CupertinoSwitch(
                                    value: viewModel.isBiometricUnlockOn,
                                    onChanged: viewModel.canChangeBiometrics
                                        ? (isOn) => unawaited(
                                            _changeBiometrics(context, isOn),
                                          )
                                        : null,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            BottomBarIos(
              child: ActionButtonIos(
                label: l10n.vaultRestoredAction,
                onPressed: () => context.go(Routes.vault),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
