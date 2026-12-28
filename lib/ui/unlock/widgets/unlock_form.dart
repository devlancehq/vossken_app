import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n.dart';
import '../../../routing/routes.dart';
import '../../core/biometric_text.dart';
import '../../core/screen_keyboard.dart';
import '../../core/ui/command_listener.dart';
import '../view_models/unlock_viewmodel.dart';

/// What the Unlock screens have in common: unlocking, where to go after it,
/// and which field to correct. [builder] draws the platform's look.
class UnlockForm extends StatefulWidget {
  const UnlockForm({
    super.key,
    required this.viewModel,
    required this.onError,
    required this.builder,
  });

  final UnlockViewModel viewModel;

  /// Shows a failure that no field can fix.
  final void Function(BuildContext context, Exception error) onError;
  final Widget Function(BuildContext context, UnlockFormState form) builder;

  @override
  State<UnlockForm> createState() => UnlockFormState();
}

class UnlockFormState extends State<UnlockForm> {
  final passwordFocus = FocusNode();
  final secretKeyFocus = FocusNode();

  bool get _isBusy =>
      widget.viewModel.unlock.running ||
      widget.viewModel.unlockWithBiometrics.running;

  bool get canUnlock => widget.viewModel.canUnlock && !_isBusy;

  /// Null while it can't be used. The button only shows with
  /// [UnlockViewModel.canUseBiometrics].
  VoidCallback? get unlockWithBiometrics => _isBusy
      ? null
      : () {
          FocusManager.instance.primaryFocus?.unfocus();
          unawaited(
            widget.viewModel.unlockWithBiometrics.execute(
              widget.viewModel.biometricKind.unlockPrompt(context.l10n),
            ),
          );
        };

  String get subtitle {
    final viewModel = widget.viewModel;
    return viewModel.canUseBiometrics
        ? context.l10n.unlockSubtitleBiometric(viewModel.biometricKind.name)
        : context.l10n.unlockSubtitle;
  }

  /// Under the password field.
  String? get passwordError => switch (widget.viewModel.problem) {
    UnlockProblem.wrongPassword =>
      hasScreenKeyboard
          ? context.l10n.unlockWrongPassword
          : context.l10n.unlockWrongPasswordDesktop,
    UnlockProblem.notChecked => context.l10n.unlockNotChecked,
    _ => null,
  };

  /// Says that a new password may be needed.
  String? get passwordNotice => widget.viewModel.mayHaveNewPassword
      ? context.l10n.unlockNewPassword
      : null;

  /// Why biometrics can't be used this time.
  String? get notice => widget.viewModel.biometricReason?.text(
    context.l10n,
    widget.viewModel.biometricKind,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  Future<void> _start() async {
    final viewModel = widget.viewModel;
    await Future.wait([viewModel.loadBiometrics(), viewModel.loadSync()]);
    // The keyboard would only be in the way of the biometric button.
    if (viewModel.canUseBiometrics && hasScreenKeyboard) return;
    if (!secretKeyFocus.hasFocus) _focus(passwordFocus);
  }

  void _focus(FocusNode node) {
    // The fields can take the focus again after the next frame.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) node.requestFocus();
      })
      ..ensureVisualUpdate();
  }

  /// Does nothing while [canUnlock] is false.
  void unlock() {
    if (!canUnlock) return;
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(widget.viewModel.unlock.execute());
  }

  void _onDone(BuildContext context, bool unlocked) {
    if (unlocked) return context.go(Routes.vault);
    final viewModel = widget.viewModel;
    _focus(
      viewModel.needsSecretKey &&
              viewModel.problem != UnlockProblem.wrongPasswordOrSecretKey &&
              viewModel.problem != UnlockProblem.notChecked
          ? secretKeyFocus
          : passwordFocus,
    );
  }

  void _onBiometricsDone(BuildContext context, bool unlocked) =>
      unlocked ? context.go(Routes.vault) : _focus(passwordFocus);

  @override
  void dispose() {
    passwordFocus.dispose();
    secretKeyFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    return ListenableBuilder(
      listenable: Listenable.merge([
        viewModel,
        viewModel.unlock,
        viewModel.unlockWithBiometrics,
      ]),
      builder: (context, _) => CommandListener(
        command: viewModel.unlock,
        onOk: _onDone,
        onError: widget.onError,
        child: CommandListener(
          command: viewModel.unlockWithBiometrics,
          onOk: _onBiometricsDone,
          onError: widget.onError,
          child: ExcludeFocus(
            excluding: _isBusy,
            child: AbsorbPointer(
              absorbing: _isBusy,
              child: Builder(
                builder: (context) => widget.builder(context, this),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
