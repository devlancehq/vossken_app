import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../domain/models/password_strength/password_strength.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/command_listener.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/bottom_bar_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/password_field_ios.dart';
import '../../../core/ui/ios/section_caption_ios.dart';
import '../../../core/ui/password_strength_meter.dart';
import '../../view_models/create_vault_viewmodel.dart';
import '../privacy_note.dart';

class CreateVaultScreenIos extends StatefulWidget {
  const CreateVaultScreenIos({super.key, required this.viewModel});

  final CreateVaultViewModel viewModel;

  @override
  State<CreateVaultScreenIos> createState() => _CreateVaultScreenIosState();
}

class _CreateVaultScreenIosState extends State<CreateVaultScreenIos> {
  static const _fieldMargin = EdgeInsets.fromLTRB(16, 0, 16, 8);

  final _repeatFocus = FocusNode();

  @override
  void dispose() {
    _repeatFocus.dispose();
    super.dispose();
  }

  void _create() {
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(widget.viewModel.create.execute());
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final text = CupertinoTheme.of(context).textTheme;
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: Listenable.merge([viewModel, viewModel.create]),
      builder: (context, _) => CommandListener(
        command: viewModel.create,
        onOk: (context, _) => context.go(Routes.emergencyKit),
        onError: showErrorIos,
        child: CommandListener(
          command: viewModel.openPrivacyPolicy,
          onError: showErrorIos,
          child: PopScope(
            canPop: !viewModel.create.running,
            child: CupertinoPageScaffold(
              backgroundColor: CupertinoColors.systemGroupedBackground,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: AbsorbPointer(
                      absorbing: viewModel.create.running,
                      child: CustomScrollView(
                        slivers: [
                          CupertinoSliverNavigationBar(
                            largeTitle: Text(l10n.createVaultNavTitle),
                          ),
                          SliverSafeArea(
                            top: false,
                            bottom: false,
                            sliver: SliverList.list(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    0,
                                    16,
                                    0,
                                  ),
                                  child: Text(
                                    l10n.createVaultSubtitle,
                                    style: text.subheadline.copyWith(
                                      color: IosTheme.supportingText
                                          .resolveFrom(
                                            context,
                                          ),
                                    ),
                                  ),
                                ),
                                CupertinoListSection.insetGrouped(
                                  margin: _fieldMargin,
                                  header: SectionCaptionIos(
                                    l10n.createVaultPasswordLabel
                                        .toUpperCase(),
                                  ),
                                  children: [
                                    PasswordFieldIos(
                                      label: l10n.createVaultPasswordLabel,
                                      autofocus: true,
                                      obscured: viewModel.obscurePassword,
                                      onToggleObscured:
                                          viewModel.toggleObscurePassword,
                                      onChanged: viewModel.setPassword,
                                      textInputAction: TextInputAction.next,
                                      onEditingComplete:
                                          _repeatFocus.requestFocus,
                                    ),
                                  ],
                                ),
                                if (viewModel.strength !=
                                    PasswordStrength.none)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 32,
                                    ),
                                    child: PasswordStrengthMeter(
                                      strength: viewModel.strength,
                                      style: IosTheme.strengthMeterStyle(
                                        context,
                                      ),
                                    ),
                                  ),
                                // Keeps the field's state when the meter above comes
                                // and goes.
                                CupertinoListSection.insetGrouped(
                                  key: const ValueKey('repeat'),
                                  margin: _fieldMargin,
                                  header: SectionCaptionIos(
                                    l10n.createVaultRepeatLabel.toUpperCase(),
                                  ),
                                  footer: viewModel.repeatMismatch
                                      ? SectionCaptionIos(
                                          l10n.createVaultMismatch,
                                          color: CupertinoColors.systemRed
                                              .resolveFrom(
                                                context,
                                              ),
                                        )
                                      : null,
                                  children: [
                                    PasswordFieldIos(
                                      label: l10n.createVaultRepeatLabel,
                                      focusNode: _repeatFocus,
                                      obscured: viewModel.obscureRepeat,
                                      onToggleObscured:
                                          viewModel.toggleObscureRepeat,
                                      onChanged: viewModel.setRepeat,
                                      textInputAction: TextInputAction.done,
                                    ),
                                  ],
                                ),
                                PrivacyNote(
                                  padding: const EdgeInsets.fromLTRB(
                                    32,
                                    8,
                                    32,
                                    16,
                                  ),
                                  style: text.footnote.copyWith(
                                    color: CupertinoColors.secondaryLabel
                                        .resolveFrom(
                                          context,
                                        ),
                                  ),
                                  linkColor: CupertinoTheme.of(
                                    context,
                                  ).primaryColor,
                                  onPressed: () => unawaited(
                                    viewModel.openPrivacyPolicy.execute(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  BottomBarIos(
                    child: ActionButtonIos(
                      onPressed:
                          viewModel.canCreate && !viewModel.create.running
                          ? _create
                          : null,
                      busy: viewModel.create.running,
                      label: l10n.createVaultAction,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
