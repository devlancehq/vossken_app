import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../domain/models/backup/import_result.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../settings/view_models/settings_viewmodel.dart';
import '../vault_ready_step.dart';
import '../vault_restored_screen.dart';
import 'vault_ready_page_ios.dart';

class VaultRestoredScreenIos extends StatelessWidget {
  const VaultRestoredScreenIos({
    super.key,
    required this.result,
    required this.viewModel,
  });

  final ImportResult result;
  final SettingsViewModel viewModel;

  Future<void> _changePassword(BuildContext context) async {
    final isChanged = await context.push<bool>(Routes.changePassword);
    if (isChanged != true || !context.mounted) return;
    final l10n = context.l10n;
    await showMessageIos(
      context,
      title: l10n.passwordChangeDone,
      message: l10n.passwordChangeDoneText,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return VaultReadyPageIos(
      viewModel: viewModel,
      title: l10n.vaultRestoredTitle,
      steps: [
        VaultReadyStep(l10n.vaultRestoredOpened),
        VaultReadyStep(
          result.countText(l10n),
          isComplete: result.isComplete,
        ),
        VaultReadyStep(l10n.vaultRestoredSaved),
      ],
      warning: result.isComplete
          ? null
          : l10n.backupImportUnreadable(result.skipped),
      nextTitle: l10n.vaultRestoredNext,
      nextChildren: [
        IconListTileIos(
          icon: CupertinoIcons.lock_rotation,
          title: l10n.passwordChangeTitle,
          subtitle: l10n.vaultRestoredPasswordText,
          onTap: () => unawaited(_changePassword(context)),
        ),
      ],
    );
  }
}
