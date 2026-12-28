import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../domain/errors.dart';
import '../../../domain/models/scan/scan_prompt.dart';
import '../../../l10n/l10n.dart';
import '../../core/screen_keyboard.dart';
import '../../core/ui/command_listener.dart';
import '../view_models/join_vault_viewmodel.dart';
import '../view_models/sync_setup_viewmodel.dart';

/// What the platforms have in common when this device connects with a server,
/// to turn sync on or to join a vault. The page goes from the server's details
/// to the master password. [builder] draws the platform's look.
class SyncSetupForm extends StatefulWidget {
  const SyncSetupForm({
    super.key,
    required this.viewModel,
    required this.onDone,
    required this.onError,
    required this.builder,
  });

  final SyncSetupViewModel viewModel;

  /// Sync is on.
  final void Function(BuildContext context) onDone;
  final void Function(BuildContext context, Exception error) onError;
  final Widget Function(BuildContext context, SyncSetupFormState form) builder;

  @override
  State<SyncSetupForm> createState() => SyncSetupFormState();
}

/// Leaves room for a long error between a field and the keyboard.
const syncFieldScrollPadding = EdgeInsets.fromLTRB(20, 20, 20, 120);

class SyncSetupFormState extends State<SyncSetupForm> {
  final address = TextEditingController();
  final pin = TextEditingController();
  final invite = TextEditingController();
  final vaultId = TextEditingController();
  final password = TextEditingController();
  final secretKey = TextEditingController();
  final deviceName = TextEditingController();
  final addressFocus = FocusNode();
  final pinFocus = FocusNode();
  final inviteFocus = FocusNode();
  final vaultIdFocus = FocusNode();
  final passwordFocus = FocusNode();
  final secretKeyFocus = FocusNode();
  final deviceNameFocus = FocusNode();

  SyncSetupViewModel get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _fill();
    viewModel.addListener(_fill);
  }

  @override
  void dispose() {
    viewModel.removeListener(_fill);
    for (final controller in [
      address,
      pin,
      invite,
      vaultId,
      password,
      secretKey,
      deviceName,
    ]) {
      controller.dispose();
    }
    for (final focus in [
      addressFocus,
      pinFocus,
      inviteFocus,
      vaultIdFocus,
      passwordFocus,
      secretKeyFocus,
      deviceNameFocus,
    ]) {
      focus.dispose();
    }
    super.dispose();
  }

  /// A link fills in several fields at once.
  void _fill() {
    void set(TextEditingController controller, String text) {
      if (controller.text != text) controller.text = text;
    }

    set(address, viewModel.address);
    set(pin, viewModel.pin);
    set(invite, viewModel.invite);
    set(deviceName, viewModel.deviceName);
    if (viewModel.step == SyncSetupStep.server) password.clear();
  }

  bool get _isJoin => viewModel is JoinVaultViewModel;

  String get serverTitle => _isJoin
      ? context.l10n.joinVaultServerTitle
      : context.l10n.syncSetupServerTitle;

  String get serverLead => _isJoin
      ? context.l10n.joinVaultServerLead
      : context.l10n.syncSetupServerLead;

  VoidCallback? get check => viewModel.isBusy || !viewModel.canCheck
      ? null
      : () => unawaited(_check());

  VoidCallback? get finish => viewModel.isBusy || !viewModel.canFinish
      ? null
      : () => unawaited(_finish());

  VoidCallback? get scan => viewModel.isBusy ? null : () => unawaited(_scan());

  VoidCallback? get pasteLink => viewModel.isBusy
      ? null
      : () {
          FocusManager.instance.primaryFocus?.unfocus();
          unawaited(viewModel.pasteLink.execute());
        };

  Future<void> _scan() {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = context.l10n;
    return viewModel.scan.execute(
      ScanPrompt(
        title: l10n.scanTitle,
        hint: l10n.syncSetupScanHint,
        details: _isJoin
            ? l10n.joinVaultScanDetails
            : l10n.syncSetupScanDetails,
        close: l10n.cancelAction,
        instead: l10n.syncSetupScanInstead,
        torch: l10n.scanTorch,
        hidden: l10n.errorScreenCaptured,
      ),
    );
  }

  Future<void> _check() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await viewModel.check.execute();
    _focusProblem();
  }

  Future<void> _finish() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await viewModel.finish.execute();
    _focusProblem();
  }

  void _focusProblem() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final focus = switch (viewModel.problem) {
      SyncSetupProblem.invalidAddress => addressFocus,
      SyncSetupProblem.invalidPin || SyncSetupProblem.wrongPin => pinFocus,
      SyncSetupProblem.invalidInvite ||
      SyncSetupProblem.refusedInvite ||
      SyncSetupProblem.missingInvite => inviteFocus,
      SyncSetupProblem.wrongPassword => passwordFocus,
      SyncSetupProblem.invalidVaultId => vaultIdFocus,
      SyncSetupProblem.invalidSecretKey => secretKeyFocus,
      // The keyboard would cover the message below the fields.
      SyncSetupProblem.wrongKeys when !hasScreenKeyboard => passwordFocus,
      _ => null,
    };
    focus?.requestFocus();
  });

  String? get linkError {
    final l10n = context.l10n;
    return switch (viewModel.linkError) {
      null => null,
      AppError.invalidServerLink ||
      AppError.scanNotServerCode ||
      AppError.scanTooLarge => l10n.syncSetupLinkInvalid,
      AppError.scanCameraDenied => l10n.syncSetupCameraDenied,
      AppError.scanUnavailable => l10n.syncSetupCameraUnavailable,
      AppError.screenCaptured => l10n.errorScreenCaptured,
      _ => l10n.syncSetupScanFailed,
    };
  }

  String? get _serverProblem {
    final l10n = context.l10n;
    return switch (viewModel.problem) {
      SyncSetupProblem.invalidAddress => l10n.syncSetupInvalidAddress,
      SyncSetupProblem.unreachable => l10n.syncSetupUnreachable,
      SyncSetupProblem.unsupportedServer => l10n.syncSetupUnsupported,
      SyncSetupProblem.serverFailed => l10n.syncSetupServerFailed,
      SyncSetupProblem.tooManyAttempts => l10n.syncSetupTooMany,
      SyncSetupProblem.vaultTaken => l10n.syncSetupVaultTaken,
      _ => null,
    };
  }

  String? get addressError => _serverProblem;

  /// Shown above the fields of the last step.
  String? get finishError => _serverProblem;

  String? get pinError => switch (viewModel.problem) {
    SyncSetupProblem.invalidPin => context.l10n.syncSetupInvalidPin,
    SyncSetupProblem.wrongPin => context.l10n.syncSetupWrongPin,
    _ => null,
  };

  String? get inviteError => switch (viewModel.problem) {
    SyncSetupProblem.invalidInvite => context.l10n.syncSetupInvalidInvite,
    SyncSetupProblem.refusedInvite => context.l10n.syncSetupRefusedInvite,
    SyncSetupProblem.missingInvite => context.l10n.syncSetupMissingInvite,
    _ => null,
  };

  String? get passwordError =>
      viewModel.problem == SyncSetupProblem.wrongPassword
      ? context.l10n.masterPasswordWrong
      : null;

  String? get vaultIdError =>
      viewModel.problem == SyncSetupProblem.invalidVaultId
      ? context.l10n.joinVaultIdInvalid
      : null;

  String? get secretKeyError => switch (viewModel.problem) {
    SyncSetupProblem.wrongKeys => context.l10n.joinVaultKeysWrong,
    SyncSetupProblem.invalidSecretKey => context.l10n.unlockInvalidSecretKey,
    _ => null,
  };

  @override
  Widget build(BuildContext context) => CommandListener(
    command: viewModel.finish,
    onOk: (context, isDone) {
      if (isDone) widget.onDone(context);
    },
    onError: widget.onError,
    child: [viewModel.scan, viewModel.pasteLink, viewModel.check].fold(
      ListenableBuilder(
        listenable: Listenable.merge([
          viewModel,
          viewModel.check,
          viewModel.finish,
        ]),
        builder: (context, _) => PopScope(
          canPop: !viewModel.canGoBack && !viewModel.isBusy,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) viewModel.back();
          },
          child: AbsorbPointer(
            absorbing: viewModel.isBusy,
            child: KeyedSubtree(
              // Each step starts at its top.
              key: ValueKey(viewModel.step),
              child: widget.builder(context, this),
            ),
          ),
        ),
      ),
      (child, command) => CommandListener<void>(
        command: command,
        onError: widget.onError,
        child: child,
      ),
    ),
  );
}
