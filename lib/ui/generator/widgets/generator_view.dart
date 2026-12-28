import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/ui/command_listener.dart';
import '../view_models/generator_viewmodel.dart';

/// What the generator has in common on every platform: it knows whether it is
/// seen and reports errors. [builder] draws the platform's look.
class GeneratorView extends StatefulWidget {
  const GeneratorView({
    super.key,
    required this.viewModel,
    required this.onError,
    this.onCopied,
    required this.builder,
  });

  final GeneratorViewModel viewModel;
  final void Function(BuildContext context, Exception error) onError;

  /// For more feedback than the button gives.
  final void Function(BuildContext context)? onCopied;
  final WidgetBuilder builder;

  @override
  State<GeneratorView> createState() => _GeneratorViewState();
}

class _GeneratorViewState extends State<GeneratorView> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Animations stop while another section or page is shown.
    unawaited(
      widget.viewModel.setOnScreen(TickerMode.valuesOf(context).enabled),
    );
  }

  @override
  Widget build(BuildContext context) => CommandListener(
    command: widget.viewModel.generate,
    onError: widget.onError,
    child: CommandListener(
      command: widget.viewModel.copy,
      onOk: (context, _) => widget.onCopied?.call(context),
      onError: widget.onError,
      child: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) => widget.builder(context),
      ),
    ),
  );
}
