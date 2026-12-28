import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/ui/command_listener.dart';
import '../view_models/settings_viewmodel.dart';

/// Follows the settings and tells when a change fails.
class SettingsView extends StatefulWidget {
  const SettingsView({
    super.key,
    required this.viewModel,
    required this.onError,
    required this.builder,
  });

  final SettingsViewModel viewModel;
  final void Function(BuildContext context, Exception error) onError;
  final WidgetBuilder builder;

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _load();
    _lifecycle = AppLifecycleListener(onResume: _load);
  }

  void _load() => unawaited(widget.viewModel.loadSystemSettings());

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.viewModel.commands.fold(
    ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) => widget.builder(context),
    ),
    (child, command) => CommandListener<void>(
      command: command,
      onError: widget.onError,
      child: child,
    ),
  );
}
