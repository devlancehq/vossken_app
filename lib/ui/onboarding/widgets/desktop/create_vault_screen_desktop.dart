import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/password_strength/password_strength.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/ui/command_listener.dart';
import '../../../core/ui/desktop/back_button_desktop.dart';
import '../../../core/ui/desktop/centered_page_desktop.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../../core/ui/desktop/password_field_desktop.dart';
import '../../../core/ui/password_strength_meter.dart';
import '../../view_models/create_vault_viewmodel.dart';
import '../privacy_note.dart';
import 'onboarding_header_desktop.dart';

class CreateVaultScreenDesktop extends StatefulWidget {
  const CreateVaultScreenDesktop({super.key, required this.viewModel});

  final CreateVaultViewModel viewModel;

  @override
  State<CreateVaultScreenDesktop> createState() =>
      _CreateVaultScreenDesktopState();
}

class _CreateVaultScreenDesktopState extends State<CreateVaultScreenDesktop> {
  final _repeatFocus = FocusNode();

  @override
  void dispose() {
    _repeatFocus.dispose();
    super.dispose();
  }

  void _create() {
    final viewModel = widget.viewModel;
    if (!viewModel.canCreate || viewModel.create.running) return;
    unawaited(viewModel.create.execute());
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: Listenable.merge([viewModel, viewModel.create]),
      builder: (context, _) {
        final running = viewModel.create.running;
        return CommandListener(
          command: viewModel.create,
          onOk: (context, _) => context.go(Routes.emergencyKit),
          onError: showErrorDesktop,
          child: CommandListener(
            command: viewModel.openPrivacyPolicy,
            onError: showErrorDesktop,
            child: PopScope(
              canPop: !running,
              child: ExcludeFocus(
                excluding: running,
                child: AbsorbPointer(
                  absorbing: running,
                  child: CenteredPageDesktop(
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: BackButtonDesktop(onPressed: context.pop),
                      ),
                      OnboardingHeaderDesktop(
                        title: l10n.createVaultTitle,
                        subtitle: l10n.createVaultSubtitleDesktop,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PasswordFieldDesktop(
                            label: l10n.createVaultPasswordLabel,
                            autofocus: true,
                            obscured: viewModel.obscurePassword,
                            textInputAction: TextInputAction.next,
                            onChanged: viewModel.setPassword,
                            // The default would focus the button that shows
                            // the password first.
                            onEditingComplete: _repeatFocus.requestFocus,
                            onToggleObscured: viewModel.toggleObscurePassword,
                          ),
                          if (viewModel.strength != PasswordStrength.none)
                            Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: PasswordStrengthMeter(
                                strength: viewModel.strength,
                                style: DesktopTheme.strengthMeterStyle(
                                  context,
                                ),
                              ),
                            ),
                        ],
                      ),
                      PasswordFieldDesktop(
                        key: const ValueKey('repeat'),
                        label: l10n.createVaultRepeatLabel,
                        focusNode: _repeatFocus,
                        obscured: viewModel.obscureRepeat,
                        textInputAction: TextInputAction.done,
                        onChanged: viewModel.setRepeat,
                        onSubmitted: (_) => _create(),
                        onToggleObscured: viewModel.toggleObscureRepeat,
                        error: viewModel.repeatMismatch
                            ? l10n.createVaultMismatch
                            : null,
                      ),
                      PrivacyNote(
                        style: ShadTheme.of(context).textTheme.muted,
                        linkColor: ShadTheme.of(context).colorScheme.primary,
                        onPressed: () =>
                            unawaited(viewModel.openPrivacyPolicy.execute()),
                      ),
                      ShadButton(
                        enabled: viewModel.canCreate && !running,
                        onPressed: _create,
                        leading: running
                            ? SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: ShadTheme.of(
                                    context,
                                  ).colorScheme.primaryForeground,
                                ),
                              )
                            : null,
                        child: Text(l10n.createVaultAction),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
