import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/generator/password_options.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/themes/ios_theme.dart';
import '../../../core/ui/ios/small_button_ios.dart';
import '../../view_models/generator_viewmodel.dart';
import '../generated_password.dart';
import '../generator_text.dart';

/// The password and its options.
class GeneratorControlsIos extends StatelessWidget {
  const GeneratorControlsIos({super.key, required this.viewModel});

  final GeneratorViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final l10n = context.l10n;
    final mode = viewModel.mode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        _Result(viewModel: viewModel),
        CupertinoSlidingSegmentedControl<GeneratorMode>(
          groupValue: mode,
          onValueChanged: (mode) {
            if (mode != null) viewModel.setMode(mode);
          },
          children: {
            for (final mode in GeneratorMode.values)
              mode: Text(mode.title(l10n), textAlign: TextAlign.center),
          },
        ),
        _SizeSlider(viewModel: viewModel),
        CupertinoListSection.insetGrouped(
          margin: EdgeInsets.zero,
          topMargin: 0,
          additionalDividerMargin: 0,
          dividerMargin: 16,
          children: [
            for (final option in GeneratorOption.of(mode))
              MergeSemantics(
                key: ValueKey(option),
                child: CupertinoListTile(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  title: Text(option.title(l10n), maxLines: 3),
                  subtitle: Text(
                    option.details(l10n),
                    maxLines: 3,
                    style: theme.textTheme.subheadline.copyWith(
                      color: CupertinoColors.secondaryLabel.resolveFrom(
                        context,
                      ),
                    ),
                  ),
                  trailing: CupertinoSwitch(
                    value: viewModel.isOn(option),
                    onChanged: viewModel.canChange(option)
                        ? (on) => viewModel.setOption(option, on: on)
                        : null,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.padding,
    required this.radius,
    required this.child,
  });

  final EdgeInsets padding;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(
        context,
      ),
      borderRadius: BorderRadius.circular(radius),
    ),
    child: child,
  );
}

class _Result extends StatelessWidget {
  const _Result({required this.viewModel});

  final GeneratorViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = CupertinoTheme.of(
      context,
    ).textTheme.textStyle.copyWith(height: 24 / 17);
    return _Card(
      padding: const EdgeInsets.all(16),
      radius: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          GeneratedPassword(
            viewModel: viewModel,
            lines: 4,
            style: text.copyWith(
              color: CupertinoTheme.of(context).primaryColor,
            ),
            messageStyle: text.copyWith(
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
          ),
          GeneratedPasswordStrength(
            strength: viewModel.strength,
            style: IosTheme.strengthMeterStyle(context),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Semantics(
                value: viewModel.isCopied ? l10n.fieldCopied : null,
                child: SmallButtonIos.tinted(
                  icon: viewModel.isCopied
                      ? CupertinoIcons.checkmark
                      : CupertinoIcons.doc_on_doc,
                  label: l10n.copyAction,
                  onPressed: viewModel.copy.execute,
                  height: 40,
                ),
              ),
              SmallButtonIos(
                icon: CupertinoIcons.arrow_clockwise,
                label: l10n.generatorNew,
                onPressed: viewModel.generate.execute,
                height: 40,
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
    final text = CupertinoTheme.of(context).textTheme;
    final l10n = context.l10n;
    final mode = viewModel.mode;
    return _Card(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      radius: 10,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 8,
            children: [
              Flexible(
                child: Text(mode.sizeTitle(l10n), style: text.textStyle),
              ),
              Flexible(
                child: Text(
                  mode.sizeText(l10n, viewModel.size),
                  textAlign: TextAlign.end,
                  style: text.subheadline.copyWith(
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
              ),
            ],
          ),
          MergeSemantics(
            child: Semantics(
              label: mode.sizeTitle(l10n),
              child: CupertinoSlider(
                key: ValueKey(mode),
                min: viewModel.minSize.toDouble(),
                max: viewModel.maxSize.toDouble(),
                divisions: viewModel.maxSize - viewModel.minSize,
                value: viewModel.size.toDouble(),
                onChanged: (value) => viewModel.setSize(value.round()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
