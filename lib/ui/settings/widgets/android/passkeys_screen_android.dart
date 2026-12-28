import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/credentials/provider_status.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/themes/colors.dart';
import '../../../core/ui/android/bottom_button_android.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/page_note_android.dart';
import '../../../core/ui/android/state_card_android.dart';
import '../../../core/ui/android/titled_list_android.dart';
import '../../view_models/passkeys_viewmodel.dart';
import '../passkeys_view.dart';

/// Whether Vossken fills in logins and passkeys, and how to change that.
class PasskeysScreenAndroid extends StatelessWidget {
  const PasskeysScreenAndroid({super.key, required this.viewModel});

  final PasskeysViewModel viewModel;

  @override
  Widget build(BuildContext context) => PasskeysView(
    viewModel: viewModel,
    onError: showErrorAndroid,
    builder: _page,
  );

  Widget _page(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final passkeys = viewModel.arePasskeysSupported;
    final isOn = viewModel.state == ProviderState.on;
    final isTooOld = viewModel.isSystemTooOld;
    final openSettings = viewModel.openSystemSettings.execute;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.autofillPasskeysTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
              child: Text(
                passkeys || isTooOld
                    ? l10n.autofillPasskeysLead
                    : l10n.autofillLead,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            _state(context),
            if (isTooOld)
              _help(context)
            else ...[
              if (isOn) _use(context) else _steps(context),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: PageNoteAndroid(
                  l10n.autofillNote,
                  icon: Icons.lock_outline,
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: isOn || isTooOld
          ? null
          : BottomButtonAndroid(
              label: l10n.passkeysOpenAction,
              onPressed: openSettings,
            ),
    );
  }

  Widget _state(BuildContext context) {
    final l10n = context.l10n;
    final vossken = context.vossken;
    final isOn = viewModel.state == ProviderState.on;
    return StateCardAndroid(
      icon: Icons.how_to_reg_outlined,
      background: isOn
          ? vossken.success.withValues(alpha: 0.12)
          : vossken.warningContainer,
      foreground: isOn ? vossken.success : vossken.onWarningContainer,
      title: switch (viewModel.state) {
        _ when viewModel.isSystemTooOld => l10n.autofillUnsupported,
        ProviderState.on => l10n.passkeysOnTitle,
        ProviderState.partly => l10n.autofillPartly,
        ProviderState.off => l10n.passkeysOff,
      },
      text: switch (viewModel.state) {
        _ when viewModel.isSystemTooOld => l10n.autofillUnsupportedTextAndroid(
          viewModel.outdatedSystem ?? '',
        ),
        ProviderState.on when viewModel.arePasskeysSupported =>
          l10n.autofillPasskeysOnText,
        ProviderState.on => l10n.autofillOnText,
        ProviderState.partly when viewModel.arePasswordsOn =>
          l10n.autofillOnlyPasswordsText,
        ProviderState.partly => l10n.autofillOnlyPasskeysText,
        ProviderState.off => l10n.autofillOffText,
      },
      action: isOn
          ? OutlinedButton(
              onPressed: viewModel.openSystemSettings.execute,
              child: Text(l10n.passkeysChangeAction),
            )
          : null,
    );
  }

  Widget _steps(BuildContext context) {
    final l10n = context.l10n;
    return TitledListAndroid(
      title: l10n.passkeysHow,
      children: [
        _Row(
          leading: const _Number(1),
          title: l10n.passkeysStepOpen,
          text: l10n.passkeysStepOpenText,
        ),
        _Row(
          leading: const _Number(2),
          title: l10n.passkeysStepChoose,
          text: viewModel.arePasskeysSupported
              ? l10n.autofillStepChooseTextPasskeys
              : l10n.autofillStepChooseText,
        ),
        _Row(
          leading: const _Number(3),
          title: l10n.autofillChrome,
          text: l10n.autofillChromeText,
        ),
        // As wide as the numbers above.
        ?_noPasskeys(context, iconWidth: 28),
      ],
    );
  }

  Widget _help(BuildContext context) {
    final l10n = context.l10n;
    final color = Theme.of(context).colorScheme.primary;
    return TitledListAndroid(
      title: l10n.autofillHelp,
      children: [
        _Row(
          leading: Icon(Icons.content_copy, color: color),
          title: l10n.autofillHelpCopy,
          text: l10n.autofillHelpCopyText,
        ),
        _Row(
          leading: Icon(Icons.system_update, color: color),
          title: l10n.autofillHelpUpdate,
          text: l10n.autofillHelpUpdateTextAndroid,
        ),
      ],
    );
  }

  /// Why this page doesn't mention passkeys.
  Widget? _noPasskeys(BuildContext context, {double? iconWidth}) {
    final version = viewModel.outdatedSystem;
    if (viewModel.arePasskeysSupported || version == null) return null;
    return _Row(
      leading: SizedBox(
        width: iconWidth,
        child: Icon(
          Icons.info_outline,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      title: context.l10n.passkeysUnsupported,
      text: context.l10n.passkeysUnsupportedTextAndroid(version),
    );
  }

  Widget _use(BuildContext context) {
    final l10n = context.l10n;
    final color = Theme.of(context).colorScheme.primary;
    return TitledListAndroid(
      title: l10n.passkeysUse,
      children: [
        _Row(
          leading: Icon(Icons.password, color: color),
          title: l10n.autofillUse,
          text: l10n.autofillUseText,
        ),
        if (viewModel.arePasskeysSupported) ...[
          _Row(
            leading: Icon(Icons.add_circle_outline, color: color),
            title: l10n.passkeysUseSave,
            text: l10n.passkeysUseSaveText,
          ),
          _Row(
            leading: Icon(Icons.login, color: color),
            title: l10n.autofillUsePasskey,
            text: l10n.passkeysUseSignInText,
          ),
        ],
        _Row(
          leading: Icon(Icons.public, color: color),
          title: l10n.autofillChrome,
          text: l10n.autofillChromeText,
        ),
        ?_noPasskeys(context),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.leading, required this.title, required this.text});

  final Widget leading;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) =>
      ListTile(leading: leading, title: Text(title), subtitle: Text(text));
}

class _Number extends StatelessWidget {
  const _Number(this.number);

  final int number;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return CircleAvatar(
      radius: 14,
      backgroundColor: colors.secondaryContainer,
      child: Text(
        '$number',
        style: theme.textTheme.labelLarge?.copyWith(
          color: colors.onSecondaryContainer,
        ),
      ),
    );
  }
}
