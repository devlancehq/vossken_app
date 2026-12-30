import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/item/item_icon.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/item_icons.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/grouped_list_desktop.dart';
import '../../../core/ui/desktop/task_page_desktop.dart';
import '../../view_models/passkeys_viewmodel.dart';
import '../passkeys_view.dart';

/// Whether the computer offers Vossken for logins and passkeys, and how to
/// change that.
/// Takes the place of the settings next to the sidebar.
class PasskeysScreenDesktop extends StatelessWidget {
  const PasskeysScreenDesktop({super.key, required this.viewModel});

  final PasskeysViewModel viewModel;

  @override
  Widget build(BuildContext context) => PasskeysView(
    viewModel: viewModel,
    onError: showErrorDesktop,
    builder: _page,
  );

  Widget _page(BuildContext context) {
    final l10n = context.l10n;
    final isOn = viewModel.isOn;
    final suggests = viewModel.suggestAccounts;
    final isTooOld = viewModel.isSystemTooOld;
    final openSettings = viewModel.openSystemSettings.execute;
    return TaskPageDesktop(
      onBack: () => context.go(Routes.settings),
      title: l10n.autofillPasskeysTitle,
      text: l10n.autofillPasskeysLeadDesktop,
      children: [
        GroupedListDesktop(
          children: [
            GroupedRowDesktop(
              icon: ItemIcon.passkey.desktop,
              title: isTooOld
                  ? l10n.autofillUnsupported
                  : isOn
                  ? l10n.passkeysOnTitle
                  : l10n.passkeysOff,
              details: isTooOld
                  ? l10n.autofillUnsupportedTextMacos(
                      viewModel.outdatedSystem ?? '',
                    )
                  : isOn
                  ? l10n.autofillPasskeysOnTextDesktop
                  : l10n.autofillOffText,
            ),
          ],
        ),
        if (isTooOld)
          GroupedListDesktop(
            title: l10n.autofillHelp,
            children: [
              GroupedRowDesktop(
                icon: LucideIcons.copy,
                title: l10n.autofillHelpCopy,
                details: l10n.autofillHelpCopyText,
              ),
              GroupedRowDesktop(
                icon: LucideIcons.settings,
                title: l10n.autofillHelpUpdate,
                details: l10n.autofillHelpUpdateTextMacos,
              ),
            ],
          )
        else if (isOn) ...[
          GroupedListDesktop(
            title: l10n.autofillSuggestions,
            note: l10n.autofillSuggestNoteMacos,
            children: [
              GroupedRowDesktop.toggle(
                icon: LucideIcons.listChecks,
                title: l10n.autofillSuggest,
                details: l10n.autofillSuggestText,
                value: suggests,
                onChanged: viewModel.setSuggestAccounts.execute,
              ),
            ],
          ),
          GroupedListDesktop(
            title: l10n.passkeysUse,
            children: [
              GroupedRowDesktop(
                icon: LucideIcons.logIn,
                title: l10n.autofillUse,
                details: suggests
                    ? l10n.autofillSuggestedLoginMacos
                    : l10n.autofillUseTextDesktop,
              ),
              GroupedRowDesktop(
                icon: LucideIcons.timer,
                title: suggests ? l10n.autofillUseCode : l10n.autofillCopyCode,
                details: suggests
                    ? l10n.autofillSuggestedCodeMacos
                    : l10n.autofillCopyCodeText,
              ),
              GroupedRowDesktop(
                icon: LucideIcons.circlePlus,
                title: l10n.passkeysUseSave,
                details: l10n.passkeysUseSaveText,
              ),
              GroupedRowDesktop(
                icon: ItemIcon.passkey.desktop,
                title: l10n.autofillUsePasskey,
                details: suggests
                    ? l10n.autofillSuggestedPasskeyMacos
                    : l10n.passkeysUseSignInTextApple,
              ),
            ],
          ),
        ] else
          GroupedListDesktop(
            title: l10n.passkeysHow,
            children: [
              GroupedRowDesktop(
                icon: LucideIcons.settings,
                letters: '1',
                title: l10n.passkeysStepOpen,
                details: l10n.passkeysStepOpenText,
              ),
              GroupedRowDesktop(
                icon: LucideIcons.check,
                letters: '2',
                title: l10n.passkeysStepTurnOn,
                details: l10n.passkeysStepTurnOnText,
              ),
            ],
          ),
        if (!isTooOld) ...[
          ShadAlert(
            icon: const Icon(LucideIcons.lock),
            description: Text(
              '${l10n.autofillNoteApple} ${l10n.autofillNoteDesktop}',
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: isOn
                ? ShadButton.outline(
                    onPressed: openSettings,
                    child: Flexible(
                      child: Text(
                        l10n.passkeysChangeAction,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                : ShadButton(
                    onPressed: openSettings,
                    child: Flexible(
                      child: Text(
                        l10n.passkeysOpenAction,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
          ),
        ],
      ],
    );
  }
}
