import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/ui/command_listener.dart';
import '../view_models/passkeys_viewmodel.dart';

/// What the passkeys page has in common on every platform: it follows the
/// system settings when the user comes back. [builder] draws the platform's
/// look.
class PasskeysView extends StatefulWidget {
  const PasskeysView({
    super.key,
    required this.viewModel,
    required this.onError,
    required this.builder,
  });

  final PasskeysViewModel viewModel;
  final void Function(BuildContext context, Exception error) onError;
  final WidgetBuilder builder;

  @override
  State<PasskeysView> createState() => _PasskeysViewState();
}

class _PasskeysViewState extends State<PasskeysView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _refresh();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  void _refresh() => unawaited(widget.viewModel.refresh());

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CommandListener<void>(
    command: widget.viewModel.openSystemSettings,
    onError: widget.onError,
    child: CommandListener<void>(
      command: widget.viewModel.setSuggestAccounts,
      onError: widget.onError,
      child: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) => widget.builder(context),
      ),
    ),
  );
}
