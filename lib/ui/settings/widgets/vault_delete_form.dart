import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../utils/result.dart';
import '../../core/ui/password_dialog_form.dart';
import '../view_models/vault_delete_viewmodel.dart';

/// What the dialogs that delete the vault have in common. [builder] draws the
/// platform's look.
class VaultDeleteForm extends StatefulWidget {
  const VaultDeleteForm({
    super.key,
    required this.title,
    required this.text,
    required this.onError,
    required this.builder,
  });

  final String title;
  final String text;

  /// Gets a context that stays when the vault locks and closes the dialog.
  final void Function(BuildContext context, Exception error) onError;
  final Widget Function(BuildContext context, PasswordDialogForm form) builder;

  @override
  State<VaultDeleteForm> createState() => _VaultDeleteFormState();
}

class _VaultDeleteFormState extends State<VaultDeleteForm>
    implements PasswordDialogForm {
  late final VaultDeleteViewModel viewModel;

  @override
  final focus = FocusNode();

  @override
  void initState() {
    super.initState();
    viewModel = VaultDeleteViewModel(
      vaultDeleteUseCase: context.read(),
      autoLockRepository: context.read(),
    );
  }

  @override
  void dispose() {
    viewModel.dispose();
    focus.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final navigator = Navigator.of(context, rootNavigator: true);
    final onError = widget.onError;
    await viewModel.delete.execute();
    final failure = viewModel.failure;
    if (failure == null) {
      if (!mounted) return;
      if (viewModel.delete.result case Ok(value: false)) focus.requestFocus();
      return;
    }
    if (mounted) Navigator.of(context).pop();
    // The router may still be on its way to another screen.
    await WidgetsBinding.instance.endOfFrame;
    if (navigator.mounted) onError(navigator.context, failure);
  }

  @override
  String get title => widget.title;

  @override
  String get text => widget.text;

  @override
  String get action => context.l10n.vaultDeleteAction;

  @override
  bool get obscured => viewModel.obscurePassword;

  @override
  void toggleObscured() => viewModel.toggleObscurePassword();

  @override
  void setPassword(String value) => viewModel.setPassword(value);

  @override
  String? get error =>
      viewModel.isPasswordWrong ? context.l10n.masterPasswordWrong : null;

  @override
  bool get isBusy => viewModel.delete.running;

  @override
  VoidCallback? get submit =>
      viewModel.canDelete && !isBusy ? () => unawaited(_delete()) : null;

  /// Only the button deletes. Return is pressed out of habit after a password.
  @override
  void submitFromKeyboard() => focus.unfocus();

  @override
  VoidCallback? get cancel =>
      isBusy ? null : () => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([viewModel, viewModel.delete]),
    builder: (context, _) => PopScope(
      canPop: !isBusy,
      child: widget.builder(context, this),
    ),
  );
}
