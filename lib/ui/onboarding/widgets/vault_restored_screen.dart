import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/models/backup/import_result.dart';
import '../../../l10n/l10n.dart';
import '../../settings/view_models/settings_viewmodel.dart';
import 'android/vault_restored_screen_android.dart';
import 'desktop/vault_restored_screen_desktop.dart';
import 'ios/vault_restored_screen_ios.dart';

/// Picks the Vault restored screen for the current platform.
class VaultRestoredScreen extends StatelessWidget {
  const VaultRestoredScreen({
    super.key,
    required this.result,
    required this.viewModel,
  });

  final ImportResult result;
  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => VaultRestoredScreenIos(
      result: result,
      viewModel: viewModel,
    ),
    TargetPlatform.macOS ||
    TargetPlatform.linux ||
    TargetPlatform.windows => VaultRestoredScreenDesktop(
      result: result,
      viewModel: viewModel,
    ),
    _ => VaultRestoredScreenAndroid(result: result, viewModel: viewModel),
  };
}

extension RestoredText on ImportResult {
  bool get isComplete => skipped == 0;

  String countText(AppLocalizations l10n) => isComplete
      ? l10n.vaultRestoredCount(added)
      : l10n.vaultRestoredPartly(added, added + skipped);
}
