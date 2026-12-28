import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/emergency_kit_pdf.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/command_listener.dart';
import '../../../core/ui/info_card.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/bottom_bar_ios.dart';
import '../../../core/ui/ios/checkbox_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/secret_key_card_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../view_models/emergency_kit_viewmodel.dart';

class EmergencyKitScreenIos extends StatelessWidget {
  const EmergencyKitScreenIos({super.key, required this.viewModel});

  final EmergencyKitViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final text = CupertinoTheme.of(context).textTheme;
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: Listenable.merge([
        viewModel,
        viewModel.load,
        viewModel.savePdf,
      ]),
      builder: (context, _) => CommandListener(
        command: viewModel.copy,
        onOk: (_, _) => HapticFeedback.lightImpact(),
        onError: showErrorIos,
        child: CommandListener(
          command: viewModel.savePdf,
          onError: showErrorIos,
          child: CupertinoPageScaffold(
            backgroundColor: CupertinoColors.systemGroupedBackground,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      CupertinoSliverNavigationBar(
                        automaticallyImplyLeading: false,
                        largeTitle: Text(l10n.emergencyKitAppBarTitle),
                      ),
                      SliverSafeArea(
                        top: false,
                        bottom: false,
                        sliver: SliverList.list(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Text(
                                l10n.emergencyKitSubtitle,
                                style: text.subheadline.copyWith(
                                  color: IosTheme.supportingText.resolveFrom(
                                    context,
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: SecretKeyCardIos(
                                secretKey: viewModel.visibleSecretKey,
                                isCaptured: viewModel.isCaptured,
                                copied: viewModel.copied,
                                error: switch (viewModel.load.result) {
                                  Error(:final error) => error,
                                  _ => null,
                                },
                                onRetry: viewModel.load.execute,
                                onCopy: viewModel.hasSecretKey
                                    ? viewModel.copy.execute
                                    : null,
                                onSavePdf:
                                    viewModel.hasSecretKey &&
                                        !viewModel.savePdf.running
                                    ? () => viewModel.savePdf.execute(
                                        emergencyKitPdf(l10n),
                                      )
                                    : null,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: InfoCard(
                                style: IosTheme.infoCardStyle(context),
                                tone: InfoCardTone.warning,
                                message: l10n.emergencyKitWarning,
                              ),
                            ),
                            CupertinoListSection.insetGrouped(
                              margin: const EdgeInsets.fromLTRB(
                                16,
                                16,
                                16,
                                16,
                              ),
                              footer: SectionCaptionIos(
                                l10n.emergencyKitLaterHint,
                                color: IosTheme.supportingText.resolveFrom(
                                  context,
                                ),
                              ),
                              children: [
                                CupertinoListTile(
                                  leadingSize: 28,
                                  leadingToTitle: 12,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 11,
                                  ),
                                  leading: CheckboxIos(
                                    value: viewModel.savedConfirmed,
                                    onChanged: _setSaved,
                                  ),
                                  title: Text(l10n.emergencyKitConfirm),
                                  onTap: () =>
                                      _setSaved(!viewModel.savedConfirmed),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                BottomBarIos(
                  child: ActionButtonIos(
                    onPressed: viewModel.canContinue
                        ? () => context.go(Routes.vault)
                        : null,
                    label: l10n.continueAction,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _setSaved(bool value) {
    HapticFeedback.selectionClick();
    viewModel.setSavedConfirmed(value);
  }
}
