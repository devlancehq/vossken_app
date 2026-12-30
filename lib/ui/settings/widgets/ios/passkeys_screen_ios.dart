import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/item/item_icon.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/item_icons.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/bottom_bar_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/page_note_ios.dart';
import '../../../core/ui/ios/state_card_ios.dart';
import '../../../core/ui/ios/titled_list_ios.dart';
import '../../view_models/passkeys_viewmodel.dart';
import '../passkeys_view.dart';

/// Whether the phone offers Vossken for logins and passkeys, and how to change
/// that.
class PasskeysScreenIos extends StatelessWidget {
  const PasskeysScreenIos({super.key, required this.viewModel});

  final PasskeysViewModel viewModel;

  @override
  Widget build(BuildContext context) => PasskeysView(
    viewModel: viewModel,
    onError: showErrorIos,
    builder: _page,
  );

  Widget _page(BuildContext context) {
    final l10n = context.l10n;
    final vossken = context.vosskenIos;
    final isOn = viewModel.isOn;
    final suggests = viewModel.suggestAccounts;
    final isTooOld = viewModel.isSystemTooOld;
    final openSettings = viewModel.openSystemSettings.execute;
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        // The tabs would fight over one shared transition.
        transitionBetweenRoutes: false,
        leading: CupertinoNavigationBarBackButton(
          previousPageTitle: l10n.settingsTitle,
          onPressed: () => Navigator.of(context).pop(),
        ),
        middle: Text(l10n.autofillPasskeysTitle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SafeArea(
              bottom: isOn || isTooOld,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 24,
                  children: [
                    Text(
                      l10n.autofillPasskeysLead,
                      style: CupertinoTheme.of(context).textTheme.subheadline
                          .copyWith(
                            color: IosTheme.supportingText.resolveFrom(
                              context,
                            ),
                          ),
                    ),
                    StateCardIos(
                      icon: ItemIcon.passkey.ios,
                      background: isOn
                          ? vossken.success.withValues(alpha: 0.12)
                          : vossken.warningContainer,
                      foreground: isOn
                          ? vossken.success
                          : vossken.onWarningContainer,
                      title: isTooOld
                          ? l10n.autofillUnsupported
                          : isOn
                          ? l10n.passkeysOnTitle
                          : l10n.passkeysOff,
                      text: isTooOld
                          ? l10n.autofillUnsupportedTextIos(
                              viewModel.outdatedSystem ?? '',
                            )
                          : isOn
                          ? l10n.autofillPasskeysOnText
                          : l10n.autofillOffText,
                      action: isOn
                          ? CupertinoButton.tinted(
                              sizeStyle: CupertinoButtonSize.medium,
                              onPressed: openSettings,
                              child: Text(l10n.passkeysChangeAction),
                            )
                          : null,
                    ),
                    if (isTooOld)
                      TitledListIos(
                        title: l10n.autofillHelp,
                        children: [
                          IconListTileIos(
                            icon: CupertinoIcons.doc_on_doc,
                            title: l10n.autofillHelpCopy,
                            subtitle: l10n.autofillHelpCopyText,
                          ),
                          IconListTileIos(
                            icon: CupertinoIcons.square_arrow_down,
                            title: l10n.autofillHelpUpdate,
                            subtitle: l10n.autofillHelpUpdateTextIos,
                          ),
                        ],
                      )
                    else if (isOn) ...[
                      TitledListIos(
                        title: l10n.autofillSuggestions,
                        note: l10n.autofillSuggestNoteIos,
                        children: [
                          MergeSemantics(
                            child: IconListTileIos(
                              icon: CupertinoIcons.list_number,
                              title: l10n.autofillSuggest,
                              subtitle: l10n.autofillSuggestText,
                              trailing: CupertinoSwitch(
                                value: suggests,
                                onChanged:
                                    viewModel.setSuggestAccounts.execute,
                              ),
                            ),
                          ),
                        ],
                      ),
                      TitledListIos(
                        title: l10n.passkeysUse,
                        children: [
                          IconListTileIos(
                            icon: CupertinoIcons.square_arrow_right,
                            title: l10n.autofillUse,
                            subtitle: suggests
                                ? l10n.autofillSuggestedLoginIos
                                : l10n.autofillUseTextIos,
                          ),
                          IconListTileIos(
                            icon: CupertinoIcons.timer,
                            title: l10n.autofillUseCode,
                            subtitle: suggests
                                ? l10n.autofillSuggestedCodeIos
                                : l10n.autofillUseCodeTextIos,
                          ),
                          IconListTileIos(
                            icon: CupertinoIcons.square_arrow_down,
                            title: l10n.autofillUseSave,
                            subtitle: l10n.autofillUseSaveTextIos,
                          ),
                          IconListTileIos(
                            icon: CupertinoIcons.plus_circle,
                            title: l10n.passkeysUseSave,
                            subtitle: l10n.passkeysUseSaveText,
                          ),
                          IconListTileIos(
                            icon: ItemIcon.passkey.ios,
                            title: l10n.autofillUsePasskey,
                            subtitle: suggests
                                ? l10n.autofillSuggestedPasskeyIos
                                : l10n.passkeysUseSignInTextApple,
                          ),
                        ],
                      ),
                    ] else
                      TitledListIos(
                        title: l10n.passkeysHow,
                        dividerInset: 60,
                        children: [
                          IconListTileIos(
                            icon: CupertinoIcons.settings,
                            letters: '1',
                            circled: true,
                            title: l10n.passkeysStepOpen,
                            subtitle: l10n.passkeysStepOpenText,
                          ),
                          IconListTileIos(
                            icon: CupertinoIcons.checkmark_circle,
                            letters: '2',
                            circled: true,
                            title: l10n.passkeysStepTurnOn,
                            subtitle: l10n.passkeysStepTurnOnText,
                          ),
                        ],
                      ),
                    if (!isTooOld)
                      PageNoteIos(
                        l10n.autofillNoteApple,
                        icon: CupertinoIcons.lock,
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (!isOn && !isTooOld)
            BottomBarIos(
              child: ActionButtonIos(
                label: l10n.passkeysOpenAction,
                onPressed: openSettings,
              ),
            ),
        ],
      ),
    );
  }
}
