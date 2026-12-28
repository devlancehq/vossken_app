import 'package:flutter/widgets.dart';

import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// Reacts once to each outcome of [command], for example with a navigation
/// or a message.
class CommandListener<T> extends StatefulWidget {
  const CommandListener({
    super.key,
    required this.command,
    this.onOk,
    this.onError,
    required this.child,
  });

  final Command<T> command;
  final void Function(BuildContext context, T value)? onOk;
  final void Function(BuildContext context, Exception error)? onError;
  final Widget child;

  @override
  State<CommandListener<T>> createState() => _CommandListenerState<T>();
}

class _CommandListenerState<T> extends State<CommandListener<T>> {
  @override
  void initState() {
    super.initState();
    widget.command.addListener(_onChange);
  }

  @override
  void didUpdateWidget(CommandListener<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.command == oldWidget.command) return;
    oldWidget.command.removeListener(_onChange);
    widget.command.addListener(_onChange);
  }

  @override
  void dispose() {
    widget.command.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    final result = widget.command.result;
    if (result == null) return;
    widget.command.clearResult();
    switch (result) {
      case Ok(:final value):
        widget.onOk?.call(context, value);
      case Error(:final error):
        widget.onError?.call(context, error);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
