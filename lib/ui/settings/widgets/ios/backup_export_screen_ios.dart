import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/icon_note.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/bottom_bar_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/field_section_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/password_field_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../../core/ui/ios/sheet_header_ios.dart';
import '../../view_models/backup_export_viewmodel.dart';
import '../backup_export_form.dart';

class BackupExportScreenIos extends StatelessWidget {
  const BackupExportScreenIos({super.key, required this.viewModel});

  final BackupExportViewModel viewModel;

  @override
  Widget build(BuildContext context) => BackupExportForm(
    viewModel: viewModel,
    text: context.l10n.backupExportLead,
    action: context.l10n.backupExportAction,
    onError: showErrorIos,
    builder: (context, form) {
      final text = CupertinoTheme.of(context).textTheme;
      final l10n = context.l10n;
      final supporting = IosTheme.supportingText.resolveFrom(context);
      return CupertinoPageScaffold(
        backgroundColor: CupertinoColors.systemGroupedBackground,
        navigationBar: CupertinoNavigationBar(
          transitionBetweenRoutes: false,
          padding: EdgeInsetsDirectional.zero,
          leading: BarTextButtonIos(
            label: l10n.cancelAction,
            onPressed: form.cancel,
          ),
          middle: Text(form.title),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: AbsorbPointer(
                absorbing: form.isBusy,
                child: SafeArea(
                  bottom: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 16,
                      children: [
                        Text(
                          form.text,
                          style: text.subheadline.copyWith(color: supporting),
                        ),
                        CupertinoListSection.insetGrouped(
                          margin: EdgeInsets.zero,
                          topMargin: 0,
                          children: [
                            IconListTileIos(
                              icon: CupertinoIcons.tray_full,
                              title: l10n.backupExportWhole,
                              subtitle: l10n.backupExportWholeText,
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 6,
                          children: [
                            FieldSectionIos(
                              label: l10n.createVaultPasswordLabel,
                              error: form.error,
                              child: PasswordFieldIos(
                                label: l10n.createVaultPasswordLabel,
                                focusNode: form.focus,
                                autofocus: true,
                                obscured: form.obscured,
                                onToggleObscured: form.toggleObscured,
                                onChanged: form.setPassword,
                                textInputAction: TextInputAction.done,
                                onEditingComplete: form.submitFromKeyboard,
                              ),
                            ),
                            if (form.error == null)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: SectionCaptionIos(
                                  l10n.backupExportConfirm,
                                ),
                              ),
                          ],
                        ),
                        IconNote(
                          icon: CupertinoIcons.clock,
                          text: l10n.backupExportOld,
                          style: text.footnote.copyWith(color: supporting),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            BottomBarIos(
              child: ActionButtonIos(
                label: form.action,
                busy: form.isBusy,
                onPressed: form.submit,
              ),
            ),
          ],
        ),
      );
    },
  );
}
