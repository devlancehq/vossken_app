import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/password_strength/password_strength.dart';
import '../../../../l10n/l10n.dart';
import '../../../../routing/routes.dart';
import '../../../core/themes/android_theme.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../../core/ui/android/visibility_button_android.dart';
import '../../../core/ui/command_listener.dart';
import '../../../core/ui/password_strength_meter.dart';
import '../../view_models/create_vault_viewmodel.dart';
import '../privacy_note.dart';

class CreateVaultScreenAndroid extends StatefulWidget {
  const CreateVaultScreenAndroid({super.key, required this.viewModel});

  final CreateVaultViewModel viewModel;

  @override
  State<CreateVaultScreenAndroid> createState() =>
      _CreateVaultScreenAndroidState();
}

class _CreateVaultScreenAndroidState extends State<CreateVaultScreenAndroid> {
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: Listenable.merge([viewModel, viewModel.create]),
      builder: (context, _) => CommandListener(
        command: viewModel.create,
        onOk: (context, _) => context.go(Routes.emergencyKit),
        onError: showErrorAndroid,
        child: CommandListener(
          command: viewModel.openPrivacyPolicy,
          onError: showErrorAndroid,
          child: PopScope(
            canPop: !viewModel.create.running,
            child: Scaffold(
              appBar: AppBar(),
              body: AbsorbPointer(
                absorbing: viewModel.create.running,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [
                          Text(
                            l10n.createVaultTitle,
                            style: text.headlineSmall?.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                          Text(
                            l10n.createVaultSubtitle,
                            style: text.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      autofocus: true,
                      obscureText: viewModel.obscurePassword,
                      enableSuggestions: false,
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      onChanged: viewModel.setPassword,
                      // The default would focus the visibility button first.
                      onEditingComplete: _repeatFocus.requestFocus,
                      decoration: InputDecoration(
                        labelText: l10n.createVaultPasswordLabel,
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: VisibilityButtonAndroid(
                          obscured: viewModel.obscurePassword,
                          onPressed: viewModel.toggleObscurePassword,
                        ),
                      ),
                    ),
                    if (viewModel.strength != PasswordStrength.none)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: PasswordStrengthMeter(
                          strength: viewModel.strength,
                          style: AndroidTheme.strengthMeterStyle(context),
                        ),
                      ),
                    const SizedBox(height: 16),
                    TextField(
                      key: const ValueKey('repeat'),
                      focusNode: _repeatFocus,
                      obscureText: viewModel.obscureRepeat,
                      enableSuggestions: false,
                      autocorrect: false,
                      textInputAction: TextInputAction.done,
                      onChanged: viewModel.setRepeat,
                      decoration: InputDecoration(
                        labelText: l10n.createVaultRepeatLabel,
                        prefixIcon: const Icon(Icons.lock_outline),
                        errorText: viewModel.repeatMismatch
                            ? l10n.createVaultMismatch
                            : null,
                        suffixIcon: VisibilityButtonAndroid(
                          obscured: viewModel.obscureRepeat,
                          onPressed: viewModel.toggleObscureRepeat,
                        ),
                      ),
                    ),
                    PrivacyNote(
                      padding: const EdgeInsets.all(16),
                      style: text.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      linkColor: colors.primary,
                      onPressed: () =>
                          unawaited(viewModel.openPrivacyPolicy.execute()),
                    ),
                  ],
                ),
              ),
              // The scaffold leaves this bar behind the keyboard.
              bottomNavigationBar: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: BottomAppBar(
                  height: 80,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: FilledButton(
                    style: AndroidTheme.largeButton(context),
                    onPressed: viewModel.canCreate && !viewModel.create.running
                        ? _create
                        : null,
                    child: viewModel.create.running
                        ? const SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(strokeWidth: 3),
                          )
                        : Text(l10n.createVaultAction),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
