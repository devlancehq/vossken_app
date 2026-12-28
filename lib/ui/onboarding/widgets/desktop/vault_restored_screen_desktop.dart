import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/backup/import_result.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../../../settings/view_models/settings_viewmodel.dart';
import '../../../settings/widgets/desktop/password_change_dialog_desktop.dart';
import '../vault_ready_step.dart';
import '../vault_restored_screen.dart';
import 'vault_ready_page_desktop.dart';

class VaultRestoredScreenDesktop extends StatelessWidget {
  const VaultRestoredScreenDesktop({
    super.key,
    required this.result,
    required this.viewModel,
  });

  final ImportResult result;
  final SettingsViewModel viewModel;

  Future<void> _changePassword(BuildContext context) async {
    final isChanged = await showPasswordChangeDialogDesktop(context);
    if (isChanged != true || !context.mounted) return;
    showMessageDesktop(context, context.l10n.passwordChangeDone);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return VaultReadyPageDesktop(
      viewModel: viewModel,
      title: l10n.vaultRestoredTitle,
      steps: [
        VaultReadyStep(l10n.vaultRestoredOpened),
        VaultReadyStep(
          result.countText(l10n),
          isComplete: result.isComplete,
        ),
        VaultReadyStep(l10n.vaultRestoredSavedDesktop),
      ],
      warning: result.isComplete
          ? null
          : l10n.backupImportUnreadable(result.skipped),
      nextTitle: l10n.vaultRestoredNext,
      nextChildren: [
        GroupedRowDesktop(
          icon: LucideIcons.rectangleEllipsis,
          title: l10n.passwordChangeTitle,
          details: l10n.vaultRestoredPasswordText,
          trailing: const Icon(LucideIcons.chevronRight, size: 16),
          onPressed: () => unawaited(_changePassword(context)),
        ),
      ],
    );
  }
}
