import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/backup/backup_info.dart';
import '../../../domain/models/backup/import_result.dart';
import '../../../l10n/l10n.dart';
import '../../../routing/routes.dart';
import '../../core/screen_keyboard.dart';
import '../../core/ui/command_listener.dart';
import '../../settings/widgets/settings_text.dart';
import '../view_models/restore_vault_viewmodel.dart';

/// What the platforms have in common when a backup is restored. [builder]
/// draws the platform's look.
class RestoreVaultForm extends StatefulWidget {
  const RestoreVaultForm({
    super.key,
    required this.viewModel,
    required this.onError,
    required this.builder,
  });

  final RestoreVaultViewModel viewModel;
  final void Function(BuildContext context, Exception error) onError;
  final Widget Function(BuildContext context, RestoreVaultFormState form)
  builder;

  @override
  State<RestoreVaultForm> createState() => RestoreVaultFormState();
}

class RestoreVaultFormState extends State<RestoreVaultForm> {
  final password = TextEditingController();
  final secretKey = TextEditingController();
  final passwordFocus = FocusNode();
  final secretKeyFocus = FocusNode();
  BackupInfo? _shownInfo;

  RestoreVaultViewModel get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    viewModel.addListener(_onChange);
  }

  @override
  void dispose() {
    viewModel.removeListener(_onChange);
    password.dispose();
    secretKey.dispose();
    passwordFocus.dispose();
    secretKeyFocus.dispose();
    super.dispose();
  }

  /// Another file has its own password.
  void _onChange() {
    if (identical(viewModel.info, _shownInfo)) return;
    _shownInfo = viewModel.info;
    password.clear();
    secretKey.clear();
  }

  bool get isRunning => viewModel.restore.running;

  /// Null while the picker is open.
  VoidCallback? get pick => viewModel.pick.running
      ? null
      : () => unawaited(viewModel.pick.execute());

  VoidCallback? get submit =>
      viewModel.canRestore && !isRunning && !viewModel.pick.running
      ? _submit
      : null;

  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(viewModel.restore.execute());
  }

  void _onRestored(BuildContext context, ImportResult? result) {
    if (result != null) {
      context.go(Routes.vaultRestored, extra: result);
      return;
    }
    // The keyboard would cover the message below the fields.
    if (viewModel.info == null || hasScreenKeyboard) return;
    // The fields can take the focus again after the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      (viewModel.problem == RestoreProblem.invalidSecretKey
              ? secretKeyFocus
              : passwordFocus)
          .requestFocus();
    });
  }

  String get fileDetails {
    final info = viewModel.info!;
    return '${backupDate(info.exportedAt)} · ${fileSize(info.bytes)}';
  }

  String? get fileError => switch (viewModel.problem) {
    RestoreProblem.unusableFile => context.l10n.backupImportFileUnusable,
    RestoreProblem.damagedFile => context.l10n.restoreVaultFileDamaged,
    _ => null,
  };

  String? get secretKeyError => switch (viewModel.problem) {
    RestoreProblem.wrongKeys => context.l10n.backupImportKeysWrong,
    RestoreProblem.invalidSecretKey => context.l10n.unlockInvalidSecretKey,
    _ => null,
  };

  @override
  Widget build(BuildContext context) => CommandListener(
    command: viewModel.pick,
    onError: widget.onError,
    child: CommandListener(
      command: viewModel.restore,
      onOk: _onRestored,
      onError: widget.onError,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          viewModel,
          viewModel.pick,
          viewModel.restore,
        ]),
        builder: (context, _) => PopScope(
          canPop: !isRunning,
          child: widget.builder(context, this),
        ),
      ),
    ),
  );
}
