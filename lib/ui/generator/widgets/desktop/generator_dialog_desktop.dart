import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';
import '../../../core/ui/desktop/error_toast_desktop.dart';
import '../../view_models/generator_viewmodel.dart';
import '../generator_provider.dart';
import '../generator_text.dart';
import '../generator_view.dart';
import 'generator_controls_desktop.dart';

/// Ends with the password to use, or null.
Future<String?> showGeneratorDialogDesktop(BuildContext context) {
  return showDialogDesktop<String>(
    context: context,
    barrierLabel: context.l10n.cancelAction,
    builder: (context) => GeneratorProvider(
      builder: (context, viewModel) =>
          GeneratorDialogDesktop(viewModel: viewModel),
    ),
  );
}

class GeneratorDialogDesktop extends StatelessWidget {
  const GeneratorDialogDesktop({super.key, required this.viewModel});

  final GeneratorViewModel viewModel;

  void _use(BuildContext context) {
    if (viewModel.password case final password?) {
      Navigator.of(context).pop(password);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GeneratorView(
      viewModel: viewModel,
      onError: showErrorDesktop,
      builder: (context) => CallbackShortcuts(
        bindings: {
          ...generatorShortcuts(viewModel),
          const SingleActivator(LogicalKeyboardKey.enter): () => _use(context),
        },
        child: Focus(
          autofocus: true,
          skipTraversal: true,
          child: ShadDialog(
            closeIcon: const SizedBox.shrink(),
            title: Text(l10n.fieldGenerateAction),
            actionsPinned: true,
            actionsAxis: Axis.horizontal,
            actions: [
              Flexible(
                child: OverflowBar(
                  alignment: MainAxisAlignment.end,
                  overflowAlignment: OverflowBarAlignment.end,
                  spacing: 8,
                  overflowSpacing: 8,
                  children: [
                    ShadButton.outline(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.cancelAction),
                    ),
                    ShadButton(
                      enabled: viewModel.password != null,
                      trailing: const Icon(
                        LucideIcons.cornerDownLeft,
                        size: 12,
                      ),
                      onPressed: () => _use(context),
                      child: Text(viewModel.mode.useAction(l10n)),
                    ),
                  ],
                ),
              ),
            ],
            child: GeneratorControlsDesktop.dialog(viewModel: viewModel),
          ),
        ),
      ),
    );
  }
}
