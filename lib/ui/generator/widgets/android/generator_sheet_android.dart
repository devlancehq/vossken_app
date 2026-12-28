import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/android/error_snack_bar_android.dart';
import '../../view_models/generator_viewmodel.dart';
import '../generator_provider.dart';
import '../generator_text.dart';
import '../generator_view.dart';
import 'generator_controls_android.dart';

/// Ends with the password to use, or null.
Future<String?> showGeneratorSheetAndroid(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => GeneratorProvider(
      builder: (context, viewModel) =>
          GeneratorSheetAndroid(viewModel: viewModel),
    ),
  );
}

class GeneratorSheetAndroid extends StatelessWidget {
  const GeneratorSheetAndroid({super.key, required this.viewModel});

  final GeneratorViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return GeneratorView(
      viewModel: viewModel,
      onError: showErrorAndroid,
      builder: (context) => SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, end: 24),
              child: Row(
                spacing: 4,
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: l10n.backAction,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Expanded(
                    child: Text(
                      l10n.fieldGenerateAction,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
            ),
            // The sheet keeps its height when the options change.
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: GeneratorControlsAndroid(viewModel: viewModel, gap: 12),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton(
                  onPressed: viewModel.password == null
                      ? null
                      : () => Navigator.of(context).pop(viewModel.password),
                  child: Text(viewModel.mode.useAction(l10n)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
