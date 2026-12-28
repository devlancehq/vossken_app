import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/settings/app_theme_mode.dart';
import '../../../../domain/models/settings/auto_lock.dart';
import '../../../../domain/models/settings/clipboard_expiry.dart';
import '../../../../l10n/l10n.dart';
import '../../view_models/settings_viewmodel.dart';
import '../settings_text.dart';
import 'choice_screen_ios.dart';

class AutoLockScreenIos extends StatelessWidget {
  const AutoLockScreenIos({super.key, required this.viewModel});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ChoiceScreenIos(
      viewModel: viewModel,
      title: l10n.settingsAutoLock,
      lead: l10n.settingsAutoLockLead,
      header: l10n.settingsAutoLockHeader,
      note: l10n.settingsAutoLockNote,
      values: AutoLock.values,
      current: () => viewModel.autoLock,
      label: (value) => value.label(l10n),
      onChanged: viewModel.setAutoLock.execute,
    );
  }
}

class ClearClipboardScreenIos extends StatelessWidget {
  const ClearClipboardScreenIos({super.key, required this.viewModel});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ChoiceScreenIos(
      viewModel: viewModel,
      title: l10n.settingsClipboard,
      lead: l10n.settingsClipboardLead,
      header: l10n.settingsClipboardHeader,
      note: l10n.settingsClipboardNote,
      values: ClipboardExpiry.values,
      current: () => viewModel.clipboardExpiry,
      label: (value) => value.label(l10n),
      onChanged: viewModel.setClipboardExpiry.execute,
    );
  }
}

class ThemeScreenIos extends StatelessWidget {
  const ThemeScreenIos({super.key, required this.viewModel});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ChoiceScreenIos(
      viewModel: viewModel,
      title: l10n.settingsTheme,
      lead: l10n.settingsThemeLead,
      values: const [
        AppThemeMode.system,
        AppThemeMode.light,
        AppThemeMode.dark,
      ],
      current: () => viewModel.themeMode,
      label: (value) => value.label(l10n),
      onChanged: viewModel.setThemeMode.execute,
    );
  }
}
