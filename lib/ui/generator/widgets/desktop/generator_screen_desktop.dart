import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../view_models/generator_viewmodel.dart';
import '../generator_text.dart';
import '../generator_view.dart';
import 'generator_controls_desktop.dart';

/// The generator next to the sidebar.
class GeneratorScreenDesktop extends StatefulWidget {
  const GeneratorScreenDesktop({super.key, required this.viewModel});

  final GeneratorViewModel viewModel;

  @override
  State<GeneratorScreenDesktop> createState() =>
      _GeneratorScreenDesktopState();
}

class _GeneratorScreenDesktopState extends State<GeneratorScreenDesktop> {
  final _focus = FocusScopeNode(debugLabel: 'Generator');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The shortcuts work as soon as the section is open.
    if (!TickerMode.valuesOf(context).enabled) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    return GeneratorView(
      viewModel: widget.viewModel,
      onError: showErrorDesktop,
      onCopied: (context) => showMessageDesktop(
        context,
        l10n.fieldCopiedMessage(widget.viewModel.mode.resultName(l10n)),
      ),
      builder: (context) => CallbackShortcuts(
        bindings: generatorShortcuts(widget.viewModel),
        child: FocusScope(
          node: _focus,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.generatorTitleDesktop,
                        style: theme.textTheme.h3.copyWith(
                          fontSize: 28,
                          height: 36 / 28,
                          color: theme.colorScheme.foreground,
                        ),
                      ),
                    ),
                    Text(
                      l10n.generatorTextDesktop,
                      style: theme.textTheme.muted,
                    ),
                    GeneratorControlsDesktop.page(viewModel: widget.viewModel),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
