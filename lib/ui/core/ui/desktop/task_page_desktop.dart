import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import 'back_button_desktop.dart';

/// A step or the result of a task, next to the sidebar.
class TaskPageDesktop extends StatelessWidget {
  const TaskPageDesktop({
    super.key,
    this.onBack,
    this.backLabel,
    required this.title,
    required this.text,
    required this.children,
  });

  /// Null if there is no way back.
  final VoidCallback? onBack;

  /// Names the page before. Defaults to the settings.
  final String? backLabel;
  final String title;
  final String? text;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final text = this.text;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 18,
            children: [
              if (onBack != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: BackButtonDesktop(
                    label: backLabel ?? context.l10n.settingsTitle,
                    onPressed: onBack!,
                  ),
                ),
              Semantics(
                header: true,
                liveRegion: onBack == null,
                child: Text(
                  title,
                  style: theme.textTheme.h3.copyWith(
                    fontSize: 28,
                    height: 36 / 28,
                    color: theme.colorScheme.foreground,
                  ),
                ),
              ),
              if (text != null) Text(text, style: theme.textTheme.muted),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
