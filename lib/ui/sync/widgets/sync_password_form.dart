import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../domain/errors.dart';
import '../../../l10n/l10n.dart';
import '../../../utils/result.dart';
import '../../core/error_text.dart';
import '../../core/ui/password_dialog_form.dart';
import '../view_models/sync_password_viewmodel.dart';

/// What the dialogs that go on with sync have in common. Closes its route with
/// true once sync goes on. [builder] draws the platform's look.
class SyncPasswordForm extends StatefulWidget {
  const SyncPasswordForm({
    super.key,
    required this.reason,
    required this.builder,
  });

  final SyncPasswordReason reason;
  final Widget Function(BuildContext context, PasswordDialogForm form) builder;

  @override
  State<SyncPasswordForm> createState() => _SyncPasswordFormState();
}

class _SyncPasswordFormState extends State<SyncPasswordForm>
    implements PasswordDialogForm {
  late final SyncPasswordViewModel viewModel;

  @override
  final focus = FocusNode();

  @override
  void initState() {
    super.initState();
    viewModel = SyncPasswordViewModel(
      reason: widget.reason,
      syncReloginUseCase: context.read(),
      syncRepository: context.read(),
      biometricRepository: context.read(),
      autoLockRepository: context.read(),
    );
  }

  @override
  void dispose() {
    viewModel.dispose();
    focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await viewModel.submit.execute();
    if (!mounted) return;
    if (viewModel.submit.result case Ok(value: true)) {
      Navigator.of(context).pop(true);
    } else {
      focus.requestFocus();
    }
  }

  @override
  String get title => switch (widget.reason) {
    SyncPasswordReason.loginNeeded => context.l10n.syncReloginTitle,
    SyncPasswordReason.signedOut => context.l10n.syncRejoinTitle,
  };

  @override
  String get text {
    final l10n = context.l10n;
    return switch (widget.reason) {
      SyncPasswordReason.loginNeeded => [
        l10n.syncReloginText,
        if (viewModel.endingBiometrics case final kind?)
          l10n.syncReloginBiometrics(kind.name),
      ].join(' '),
      SyncPasswordReason.signedOut => l10n.syncRejoinText,
    };
  }

  @override
  String get action => switch (widget.reason) {
    SyncPasswordReason.loginNeeded => context.l10n.continueAction,
    SyncPasswordReason.signedOut => context.l10n.syncJoinAgain,
  };

  @override
  bool get obscured => viewModel.obscurePassword;

  @override
  void toggleObscured() => viewModel.toggleObscurePassword();

  @override
  void setPassword(String value) => viewModel.setPassword(value);

  @override
  String? get error {
    final l10n = context.l10n;
    return switch (viewModel.problem) {
      null => null,
      VosskenException(error: VosskenError.wrongPassword) =>
        switch (widget.reason) {
          SyncPasswordReason.loginNeeded => l10n.syncReloginWrong,
          SyncPasswordReason.signedOut => l10n.masterPasswordWrong,
        },
      VosskenException(error: VosskenError.network) =>
        l10n.syncServerUnreachable,
      final problem => errorText(l10n, problem),
    };
  }

  @override
  bool get isBusy => viewModel.submit.running;

  @override
  VoidCallback? get submit =>
      viewModel.canSubmit && !isBusy ? () => unawaited(_submit()) : null;

  @override
  void submitFromKeyboard() => submit?.call();

  @override
  VoidCallback? get cancel =>
      isBusy ? null : () => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([viewModel, viewModel.submit]),
    builder: (context, _) => PopScope(
      canPop: !isBusy,
      child: widget.builder(context, this),
    ),
  );
}
