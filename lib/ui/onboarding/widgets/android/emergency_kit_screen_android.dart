import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/emergency_kit_pdf.dart';
import '../../../core/themes/android_theme.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/secret_key_card_android.dart';
import '../../../core/ui/command_listener.dart';
import '../../../core/ui/info_card.dart';
import '../../view_models/emergency_kit_viewmodel.dart';

class EmergencyKitScreenAndroid extends StatelessWidget {
  const EmergencyKitScreenAndroid({super.key, required this.viewModel});

  final EmergencyKitViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: Listenable.merge([
        viewModel,
        viewModel.load,
        viewModel.savePdf,
      ]),
      builder: (context, _) => CommandListener(
        command: viewModel.copy,
        onError: showErrorAndroid,
        child: CommandListener(
          command: viewModel.savePdf,
          onError: showErrorAndroid,
          child: Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              title: Text(l10n.emergencyKitAppBarTitle),
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Text(
                        l10n.emergencyKitTitle,
                        style: text.headlineSmall?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      Text(
                        l10n.emergencyKitSubtitle,
                        style: text.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SecretKeyCardAndroid(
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
                      viewModel.hasSecretKey && !viewModel.savePdf.running
                      ? () => viewModel.savePdf.execute(emergencyKitPdf(l10n))
                      : null,
                ),
                const SizedBox(height: 16),
                InfoCard(
                  style: AndroidTheme.infoCardStyle(context),
                  tone: InfoCardTone.warning,
                  message: l10n.emergencyKitWarning,
                ),
                const SizedBox(height: 16),
                GroupedList(
                  children: [
                    CheckboxListTile(
                      title: Text(l10n.emergencyKitConfirm),
                      value: viewModel.savedConfirmed,
                      onChanged: (value) =>
                          viewModel.setSavedConfirmed(value ?? false),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    l10n.emergencyKitLaterHint,
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: BottomAppBar(
              height: 80,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              child: FilledButton(
                style: AndroidTheme.largeButton(context),
                onPressed: viewModel.canContinue
                    ? () => context.go(Routes.vault)
                    : null,
                child: Text(l10n.continueAction),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
