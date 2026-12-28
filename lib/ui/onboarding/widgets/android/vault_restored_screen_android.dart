import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/backup/import_result.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../settings/view_models/settings_viewmodel.dart';
import '../vault_ready_step.dart';
import '../vault_restored_screen.dart';
import 'vault_ready_page_android.dart';

class VaultRestoredScreenAndroid extends StatelessWidget {
  const VaultRestoredScreenAndroid({
    super.key,
    required this.result,
    required this.viewModel,
  });

  final ImportResult result;
  final SettingsViewModel viewModel;

  Future<void> _changePassword(BuildContext context) async {
    final isChanged = await context.push<bool>(Routes.changePassword);
    if (isChanged != true || !context.mounted) return;
    showMessageAndroid(context, context.l10n.passwordChangeDone);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return VaultReadyPageAndroid(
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
        ListTile(
          leading: const GroupedListIcon(Icons.password),
          title: Text(l10n.passwordChangeTitle),
          subtitle: Text(l10n.vaultRestoredPasswordText),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => unawaited(_changePassword(context)),
        ),
      ],
    );
  }
}
