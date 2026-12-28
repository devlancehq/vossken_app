import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/generator/password_options.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/ui/desktop/shortcut_desktop.dart';
import '../../../core/ui/desktop/slider_desktop.dart';
import '../../view_models/generator_viewmodel.dart';
import '../generated_password.dart';
import '../generator_text.dart';

/// The shortcuts of the buttons in [GeneratorControlsDesktop].
Map<ShortcutActivator, VoidCallback> generatorShortcuts(
  GeneratorViewModel viewModel,
) => {
  commandShortcut(LogicalKeyboardKey.keyR): viewModel.generate.execute,
  commandShortcut(LogicalKeyboardKey.keyC): viewModel.copy.execute,
};

/// The password and its options.
class GeneratorControlsDesktop extends StatelessWidget {
  /// For the page, where copying is the main action.
  const GeneratorControlsDesktop.page({super.key, required this.viewModel})
    : _isPage = true;

  /// For a dialog. Keeps its height when the options change.
  const GeneratorControlsDesktop.dialog({super.key, required this.viewModel})
    : _isPage = false;

  final GeneratorViewModel viewModel;
  final bool _isPage;

  @override
  Widget build(BuildContext context) {
    final mode = viewModel.mode;
    final options = _Options(viewModel: viewModel, mode: mode);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Result(viewModel: viewModel, isPage: _isPage),
        SizedBox(height: _isPage ? 20 : 22),
        GeneratedPasswordStrength(
          strength: viewModel.strength,
          style: DesktopTheme.strengthMeterStyle(context),
        ),
        const SizedBox(height: 16),
        _ModeTabs(viewModel: viewModel),
        const SizedBox(height: 12),
        if (_isPage)
          options
        else
          Stack(
            children: [
              // The longest options, for their height.
              Visibility(
                visible: false,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: _Options(
                  viewModel: viewModel,
                  mode: GeneratorMode.random,
                ),
              ),
              Positioned(top: 0, left: 0, right: 0, child: options),
            ],
          ),
      ],
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.viewModel, required this.isPage});

  final GeneratorViewModel viewModel;
  final bool isPage;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final text = theme.textTheme.p.copyWith(
      fontSize: isPage ? 18 : 16,
      height: isPage ? 26 / 18 : 24 / 16,
      color: colors.foreground,
    );
    final copyIcon = Icon(
      viewModel.isCopied ? LucideIcons.check : LucideIcons.copy,
      size: 16,
      semanticLabel: viewModel.isCopied ? l10n.fieldCopied : null,
    );
    final copyKeys = commandShortcutLabel('C');
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.background,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          GeneratedPassword(
            viewModel: viewModel,
            lines: isPage ? 2 : 3,
            style: text.copyWith(color: theme.colorScheme.primary),
            messageStyle: theme.textTheme.muted,
          ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              _Fitted(
                ShadButton.outline(
                  leading: const Icon(LucideIcons.refreshCw, size: 16),
                  trailing: ShortcutHintDesktop(commandShortcutLabel('R')),
                  onPressed: viewModel.generate.execute,
                  child: Text(l10n.generatorNew),
                ),
              ),
              if (isPage)
                _Fitted(
                  ShadButton(
                    leading: copyIcon,
                    trailing: ShortcutHintDesktop.onPrimary(copyKeys),
                    onPressed: viewModel.copy.execute,
                    child: Text(l10n.copyAction),
                  ),
                )
              else
                _Fitted(
                  ShadButton.outline(
                    leading: copyIcon,
                    trailing: ShortcutHintDesktop(copyKeys),
                    onPressed: viewModel.copy.execute,
                    child: Text(l10n.copyAction),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Makes a button smaller when large text doesn't fit.
class _Fitted extends StatelessWidget {
  const _Fitted(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: child);
}

class _ModeTabs extends StatelessWidget {
  const _ModeTabs({required this.viewModel});

  final GeneratorViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const modes = GeneratorMode.values;
    return LayoutBuilder(
      builder: (context, constraints) => ShadTabs<GeneratorMode>(
        value: viewModel.mode,
        gap: 0,
        onChanged: viewModel.setMode,
        tabs: [
          for (final mode in modes)
            ShadTab(
              value: mode,
              height: MediaQuery.textScalerOf(context).scale(32),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth / modes.length - 32,
                ),
                child: _Fitted(Text(mode.title(l10n))),
              ),
            ),
        ],
      ),
    );
  }
}

class _Options extends StatelessWidget {
  const _Options({required this.viewModel, required this.mode});

  final GeneratorViewModel viewModel;
  final GeneratorMode mode;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Another mode has its own range.
          _SizeRow(key: ValueKey(mode), viewModel: viewModel),
          for (final option in GeneratorOption.of(mode))
            DecoratedBox(
              key: ValueKey(option),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.border)),
              ),
              child: _OptionRow(viewModel: viewModel, option: option),
            ),
        ],
      ),
    );
  }
}

class _SizeRow extends StatelessWidget {
  const _SizeRow({super.key, required this.viewModel});

  final GeneratorViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    final mode = viewModel.mode;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
      child: Column(
        spacing: 2,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 8,
            children: [
              Flexible(
                child: Text(
                  mode.sizeTitle(l10n),
                  style: theme.textTheme.muted.copyWith(
                    color: theme.colorScheme.foreground,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  mode.sizeText(l10n, viewModel.size),
                  textAlign: TextAlign.end,
                  style: DesktopTheme.captionStyle(context),
                ),
              ),
            ],
          ),
          SliderDesktop(
            min: viewModel.minSize,
            max: viewModel.maxSize,
            value: viewModel.size,
            label: mode.sizeTitle(l10n),
            formatValue: (value) => mode.sizeText(l10n, value),
            onChanged: viewModel.setSize,
          ),
        ],
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.viewModel, required this.option});

  final GeneratorViewModel viewModel;
  final GeneratorOption option;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    final isOn = viewModel.isOn(option);
    final canChange = viewModel.canChange(option);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: MouseRegion(
                cursor: canChange
                    ? SystemMouseCursors.click
                    : MouseCursor.defer,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: canChange
                      ? () => viewModel.setOption(option, on: !isOn)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          option.title(l10n),
                          style: theme.textTheme.muted.copyWith(
                            color: theme.colorScheme.foreground,
                          ),
                        ),
                        Text(
                          option.details(l10n),
                          style: DesktopTheme.captionStyle(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            ShadSwitch(
              value: isOn,
              enabled: canChange,
              onChanged: (on) => viewModel.setOption(option, on: on),
            ),
          ],
        ),
      ),
    );
  }
}
