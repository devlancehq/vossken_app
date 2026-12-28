import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/icon_note.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/bottom_bar_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/password_dialog_ios.dart';
import '../../../core/ui/ios/secret_key_card_ios.dart';
import '../../view_models/secret_key_viewmodel.dart';
import '../secret_key_view.dart';
import '../settings_text.dart';

class SecretKeyScreenIos extends StatelessWidget {
  const SecretKeyScreenIos({super.key, required this.viewModel});

  final SecretKeyViewModel viewModel;

  static Future<Exception?> _confirm(
    BuildContext context,
    SecretKeyViewModel viewModel,
  ) => showCupertinoDialog<Exception>(
    context: context,
    builder: (context) => SecretKeyConfirmForm(
      viewModel: viewModel,
      builder: (context, form) => PasswordDialogIos(form: form),
    ),
  );

  @override
  Widget build(BuildContext context) => SecretKeyView(
    viewModel: viewModel,
    confirm: _confirm,
    onError: showErrorIos,
    onCopied: HapticFeedback.lightImpact,
    builder: (context, view) {
      final text = CupertinoTheme.of(context).textTheme;
      final l10n = context.l10n;
      final viewModel = view.viewModel;
      final isShown = viewModel.isShown;
      final supporting = IosTheme.supportingText.resolveFrom(context);
      final noteStyle = text.footnote.copyWith(color: supporting);
      final expiry = viewModel.clipboardExpiry;
      return CupertinoPageScaffold(
        backgroundColor: CupertinoColors.systemGroupedBackground,
        navigationBar: CupertinoNavigationBar(
          // The tabs would fight over one shared transition.
          transitionBetweenRoutes: false,
          leading: CupertinoNavigationBarBackButton(
            previousPageTitle: l10n.settingsTitle,
            onPressed: () => Navigator.of(context).pop(),
          ),
          middle: Text(l10n.emergencyKitSecretKey),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [
                      Text(
                        isShown ? l10n.secretKeyShownLead : l10n.secretKeyLead,
                        style: text.subheadline.copyWith(color: supporting),
                      ),
                      if (isShown) ...[
                        SecretKeyCardIos(
                          secretKey: viewModel.visibleSecretKey,
                          isCaptured: viewModel.isCaptured,
                          copied: viewModel.copied,
                          onCopy: view.copy,
                          onSavePdf: view.savePdf,
                        ),
                        IconNote(
                          icon: CupertinoIcons.timer,
                          text: l10n.secretKeyHides(
                            SecretKeyViewModel.shownFor.inSeconds,
                          ),
                          style: noteStyle,
                        ),
                        if (expiry.duration != null)
                          IconNote(
                            icon: CupertinoIcons.doc_on_clipboard,
                            text: l10n.secretKeyClipboard(expiry.label(l10n)),
                            style: noteStyle,
                          ),
                        IconNote(
                          icon: CupertinoIcons.eye_slash,
                          text: l10n.settingsScreenNoteIos,
                          style: noteStyle,
                        ),
                      ] else ...[
                        CupertinoListSection.insetGrouped(
                          margin: EdgeInsets.zero,
                          children: [
                            IconListTileIos(
                              icon: CupertinoIcons.lock_shield,
                              title: l10n.secretKeySaved,
                              subtitle: l10n.secretKeyStoreIos,
                            ),
                          ],
                        ),
                        IconNote(
                          icon: CupertinoIcons.doc_text,
                          text: l10n.secretKeyKit,
                          style: noteStyle,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            BottomBarIos(
              child: isShown
                  ? ActionButtonIos.secondary(
                      label: l10n.secretKeyHide,
                      onPressed: viewModel.hide,
                    )
                  : ActionButtonIos(
                      label: l10n.secretKeyShow,
                      onPressed: view.show,
                    ),
            ),
          ],
        ),
      );
    },
  );
}
