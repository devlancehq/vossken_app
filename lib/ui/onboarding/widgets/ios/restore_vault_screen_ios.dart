import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/bottom_bar_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/field_section_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/password_field_ios.dart';
import '../../../core/ui/ios/secret_key_field_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../view_models/restore_vault_viewmodel.dart';
import '../restore_vault_form.dart';

class RestoreVaultScreenIos extends StatelessWidget {
  const RestoreVaultScreenIos({super.key, required this.viewModel});

  final RestoreVaultViewModel viewModel;

  @override
  Widget build(BuildContext context) => RestoreVaultForm(
    viewModel: viewModel,
    onError: showErrorIos,
    builder: (context, form) {
      final hasFile = form.viewModel.info != null;
      return CupertinoPageScaffold(
        backgroundColor: CupertinoColors.systemGroupedBackground,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: AbsorbPointer(
                absorbing: form.isRunning,
                child: CustomScrollView(
                  slivers: [
                    CupertinoSliverNavigationBar(
                      largeTitle: Text(context.l10n.restoreVaultNavTitle),
                    ),
                    SliverSafeArea(
                      top: false,
                      bottom: false,
                      sliver: SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        sliver: SliverToBoxAdapter(child: _Fields(form)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (hasFile)
              BottomBarIos(
                child: ActionButtonIos(
                  label: context.l10n.restoreVaultAction,
                  busy: form.isRunning,
                  onPressed: form.submit,
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _Fields extends StatelessWidget {
  const _Fields(this.form);

  final RestoreVaultFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = form.viewModel;
    final hasFile = viewModel.info != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(
          l10n.restoreVaultSubtitle,
          style: CupertinoTheme.of(context).textTheme.subheadline.copyWith(
            color: IosTheme.supportingText.resolveFrom(context),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            CupertinoListSection.insetGrouped(
              margin: EdgeInsets.zero,
              topMargin: 0,
              children: [
                if (hasFile)
                  IconListTileIos(
                    icon: CupertinoIcons.doc_text,
                    title: viewModel.fileName,
                    titleLines: 3,
                    subtitle: form.fileDetails,
                    trailing: CupertinoButton(
                      padding: const EdgeInsetsDirectional.only(start: 12),
                      onPressed: form.pick,
                      child: Text(
                        l10n.backupImportChange,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  )
                else
                  IconListTileIos(
                    icon: CupertinoIcons.square_arrow_down,
                    title: l10n.backupImportChoose,
                    subtitle: l10n.backupImportChooseText,
                    onTap: form.pick,
                  ),
              ],
            ),
            if (form.fileError case final error?)
              Semantics(
                liveRegion: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: SectionCaptionIos(
                    error,
                    color: CupertinoColors.systemRed.resolveFrom(context),
                    icon: CupertinoIcons.exclamationmark_circle,
                  ),
                ),
              ),
          ],
        ),
        if (hasFile) ...[
          FieldSectionIos(
            key: const ValueKey('password'),
            label: l10n.createVaultPasswordLabel,
            error: null,
            child: PasswordFieldIos(
              label: l10n.createVaultPasswordLabel,
              controller: form.password,
              focusNode: form.passwordFocus,
              obscured: viewModel.obscurePassword,
              onToggleObscured: viewModel.toggleObscurePassword,
              onChanged: viewModel.setPassword,
              textInputAction: TextInputAction.next,
              onEditingComplete: form.secretKeyFocus.requestFocus,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              FieldSectionIos(
                key: const ValueKey('secretKey'),
                label: l10n.emergencyKitSecretKey,
                error: form.secretKeyError,
                child: SecretKeyFieldIos(
                  label: l10n.emergencyKitSecretKey,
                  controller: form.secretKey,
                  focusNode: form.secretKeyFocus,
                  onChanged: viewModel.setSecretKey,
                  onEditingComplete: form.secretKeyFocus.unfocus,
                ),
              ),
              if (form.secretKeyError == null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: SectionCaptionIos(l10n.restoreVaultKeysHelp),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
