import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/generator/password_options.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/themes/android_theme.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../view_models/generator_viewmodel.dart';
import '../generated_password.dart';
import '../generator_text.dart';

/// The password and its options.
class GeneratorControlsAndroid extends StatelessWidget {
  const GeneratorControlsAndroid({
    super.key,
    required this.viewModel,
    required this.gap,
  });

  final GeneratorViewModel viewModel;

  /// Space between the parts.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mode = viewModel.mode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [
        _Result(viewModel: viewModel),
        SegmentedButton<GeneratorMode>(
          segments: [
            for (final mode in GeneratorMode.values)
              ButtonSegment(value: mode, label: Text(mode.title(l10n))),
          ],
          selected: {mode},
          onSelectionChanged: (modes) => viewModel.setMode(modes.single),
        ),
        _SizeSlider(viewModel: viewModel),
        GroupedList(
          children: [
            for (final option in GeneratorOption.of(mode))
              SwitchListTile(
                key: ValueKey(option),
                title: Text(option.title(l10n)),
                subtitle: Text(option.details(l10n)),
                value: viewModel.isOn(option),
                onChanged: viewModel.canChange(option)
                    ? (on) => viewModel.setOption(option, on: on)
                    : null,
              ),
          ],
        ),
      ],
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.viewModel});

  final GeneratorViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final text = theme.textTheme.bodyLarge!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GeneratedPassword(
            viewModel: viewModel,
            lines: 4,
            style: text.copyWith(color: colors.primary),
            messageStyle: text.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          GeneratedPasswordStrength(
            strength: viewModel.strength,
            style: AndroidTheme.strengthMeterStyle(context),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: viewModel.copy.execute,
                icon: viewModel.isCopied
                    ? Icon(Icons.check, semanticLabel: l10n.fieldCopied)
                    : const Icon(Icons.copy),
                label: Text(l10n.copyAction),
              ),
              OutlinedButton.icon(
                onPressed: viewModel.generate.execute,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.generatorNew),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SizeSlider extends StatelessWidget {
  const _SizeSlider({required this.viewModel});

  final GeneratorViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final mode = viewModel.mode;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        spacing: 4,
        children: [
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 8,
              children: [
                Flexible(
                  child: Text(
                    mode.sizeTitle(l10n),
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
                Flexible(
                  child: Text(
                    mode.sizeText(l10n, viewModel.size),
                    textAlign: TextAlign.end,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          MergeSemantics(
            child: Semantics(
              label: mode.sizeTitle(l10n),
              child: Slider(
                key: ValueKey(mode),
                padding: EdgeInsets.zero,
                min: viewModel.minSize.toDouble(),
                max: viewModel.maxSize.toDouble(),
                divisions: viewModel.maxSize - viewModel.minSize,
                value: viewModel.size.toDouble(),
                semanticFormatterCallback: (value) =>
                    mode.sizeText(l10n, value.round()),
                onChanged: (value) => viewModel.setSize(value.round()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
