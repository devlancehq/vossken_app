import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/password_strength/password_strength.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/biometric_icon.dart';
import '../../../core/ui/ios/action_button_ios.dart';
import '../../../core/ui/ios/bottom_bar_ios.dart';
import '../../../core/ui/ios/error_dialog_ios.dart';
import '../../../core/ui/ios/field_section_ios.dart';
import '../../../core/ui/ios/icon_list_tile_ios.dart';
import '../../../core/ui/ios/password_field_ios.dart';
import '../../../core/ui/password_strength_meter.dart';
import '../../view_models/password_change_viewmodel.dart';
import '../password_change_form.dart';
import 'settings_section_ios.dart';

class PasswordChangeScreenIos extends StatelessWidget {
  const PasswordChangeScreenIos({super.key, required this.viewModel});

  final PasswordChangeViewModel viewModel;

  @override
  Widget build(BuildContext context) => PasswordChangeForm(
    viewModel: viewModel,
    onError: showErrorIos,
    builder: (context, form) {
      final l10n = context.l10n;
      final viewModel = form.viewModel;
      return CupertinoPageScaffold(
        backgroundColor: CupertinoColors.systemGroupedBackground,
        navigationBar: CupertinoNavigationBar(
          // The tabs would fight over one shared transition.
          transitionBetweenRoutes: false,
          leading: CupertinoNavigationBarBackButton(
            previousPageTitle: l10n.settingsTitle,
            onPressed: () => form.cancel?.call(),
          ),
          middle: Text(l10n.passwordChangeAction),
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
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              FieldSectionIos(
                                label: l10n.passwordChangeCurrent,
                                error: form.currentError,
                                child: PasswordFieldIos(
                                  label: l10n.passwordChangeCurrent,
                                  focusNode: form.currentFocus,
                                  autofocus: true,
                                  obscured: viewModel.obscureCurrent,
                                  onToggleObscured:
                                      viewModel.toggleObscureCurrent,
                                  onChanged: viewModel.setCurrent,
                                  textInputAction: TextInputAction.next,
                                  onEditingComplete:
                                      form.nextFocus.requestFocus,
                                ),
                              ),
                              const SizedBox(height: 16),
                              FieldSectionIos(
                                label: l10n.passwordChangeNew,
                                error: form.nextError,
                                child: PasswordFieldIos(
                                  label: l10n.passwordChangeNew,
                                  focusNode: form.nextFocus,
                                  obscured: viewModel.obscureNext,
                                  onToggleObscured:
                                      viewModel.toggleObscureNext,
                                  onChanged: viewModel.setNext,
                                  textInputAction: TextInputAction.next,
                                  onEditingComplete:
                                      form.repeatFocus.requestFocus,
                                ),
                              ),
                              if (viewModel.strength !=
                                      PasswordStrength.none &&
                                  form.nextError == null)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    12,
                                    16,
                                    0,
                                  ),
                                  child: PasswordStrengthMeter(
                                    strength: viewModel.strength,
                                    style: IosTheme.strengthMeterStyle(
                                      context,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 16),
                              FieldSectionIos(
                                key: const ValueKey('repeat'),
                                label: l10n.passwordChangeRepeat,
                                error: form.repeatError,
                                child: PasswordFieldIos(
                                  label: l10n.passwordChangeRepeat,
                                  focusNode: form.repeatFocus,
                                  obscured: viewModel.obscureRepeat,
                                  onToggleObscured:
                                      viewModel.toggleObscureRepeat,
                                  onChanged: viewModel.setRepeat,
                                  textInputAction: TextInputAction.done,
                                  onEditingComplete: form.submitFromKeyboard,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        SettingsSectionIos(
                          title: l10n.passwordChangeNextTitle,
                          children: [
                            IconListTileIos(
                              icon: CupertinoIcons.cube_box,
                              title: l10n.passwordChangeItems,
                              subtitle: l10n.passwordChangeItemsText,
                            ),
                            IconListTileIos(
                              icon: CupertinoIcons.clock,
                              title: l10n.passwordChangeBackups,
                              subtitle: l10n.passwordChangeBackupsText,
                            ),
                            if (viewModel.turnsOffBiometrics)
                              IconListTileIos(
                                icon: biometricIcon(viewModel.biometricKind),
                                title: l10n.passwordChangeBiometrics(
                                  viewModel.biometricKind.name,
                                ),
                                subtitle: l10n.passwordChangeBiometricsText,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            BottomBarIos(
              child: ActionButtonIos(
                label: l10n.passwordChangeAction,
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
