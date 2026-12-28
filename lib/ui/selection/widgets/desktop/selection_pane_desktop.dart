import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/ui/centered_scroll_view.dart';
import '../../../core/ui/desktop/shortcut_desktop.dart';
import '../../view_models/selection.dart';
import '../selection_actions.dart';
import '../selection_text.dart';

/// Takes the place of an item's details while entries are selected.
class SelectionPaneDesktop extends StatelessWidget {
  const SelectionPaneDesktop({
    super.key,
    required this.selection,
    required this.actions,
    required this.folderName,
  });

  final Selection selection;
  final SelectionActionsState actions;

  /// The folder that the entries are in. Null if they can be in several.
  final String? folderName;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final contents = countsText(
      l10n,
      folders: selection.folderCount,
      items: selection.itemCount,
    );
    return CenteredScrollView(
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              LucideIcons.squareCheck,
              size: 24,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.selectionCount(selection.count),
              textAlign: TextAlign.center,
              style: theme.textTheme.h3.copyWith(color: colors.foreground),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            switch (folderName) {
              final name? => l10n.selectionIn(contents, name),
              null => contents,
            },
            textAlign: TextAlign.center,
            style: theme.textTheme.muted,
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              ShadButton.outline(
                enabled: selection.canMove,
                leading: const Icon(LucideIcons.folderInput, size: 16),
                onPressed: () => unawaited(actions.moveSelected(selection)),
                child: Text(l10n.itemMoveActionDesktop),
              ),
              ShadButton.outline(
                foregroundColor: colors.destructive,
                hoverForegroundColor: colors.destructive,
                leading: const Icon(LucideIcons.trash2, size: 16),
                onPressed: () => unawaited(actions.deleteSelected(selection)),
                child: Text(l10n.deleteActionDesktop),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            l10n.selectionHintDesktop(
              commandShortcutLabel('').replaceAll('+', ''),
              commandShortcutLabel('A'),
            ),
            textAlign: TextAlign.center,
            style: DesktopTheme.captionStyle(context),
          ),
        ],
      ),
    );
  }
}
