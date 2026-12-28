import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/ui/desktop/selectable_row_desktop.dart';
import '../../../core/ui/desktop/shortcut_desktop.dart';
import '../../../core/ui/vossken_logo.dart';
import '../../../vault/view_models/vault_viewmodel.dart';
import '../app_section.dart';

class SidebarDesktop extends StatelessWidget {
  const SidebarDesktop({
    super.key,
    required this.viewModel,
    required this.section,
    required this.onOpenSection,
    required this.onSearch,
  });

  final VaultViewModel viewModel;
  final AppSection section;
  final ValueChanged<AppSection> onOpenSection;
  final VoidCallback onSearch;

  void _openFolder(String? id) {
    viewModel.openFolder(id);
    onOpenSection(AppSection.vault);
  }

  void _openAllItems() {
    viewModel.openAllItems();
    onOpenSection(AppSection.vault);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Container(
      width: 248,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: colors.background,
        border: BorderDirectional(end: BorderSide(color: colors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 12),
            child: Row(
              spacing: 10,
              children: [
                const ExcludeSemantics(
                  child: SizedBox(
                    width: 24,
                    child: Center(child: VosskenLogo(height: 24)),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Vossken',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.large.copyWith(
                      fontSize: 16,
                      height: 24 / 16,
                      color: colors.foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          _SearchBox(onPressed: onSearch),
          const SizedBox(height: 14),
          Expanded(
            child: ListenableBuilder(
              listenable: viewModel,
              builder: (context, _) => _tree(context),
            ),
          ),
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(vertical: 2),
            color: colors.border,
          ),
          _SidebarRow(
            icon: LucideIcons.rectangleEllipsis,
            label: l10n.generatorTitle,
            selected: section == AppSection.generator,
            onPressed: () => onOpenSection(AppSection.generator),
          ),
          const SizedBox(height: 2),
          _SidebarRow(
            icon: LucideIcons.settings,
            label: l10n.settingsTitle,
            selected: section == AppSection.settings,
            onPressed: () => onOpenSection(AppSection.settings),
          ),
        ],
      ),
    );
  }

  Widget _tree(BuildContext context) {
    final l10n = context.l10n;
    final inVault = section == AppSection.vault;
    final inAllItems = inVault && viewModel.showsAllItems;
    final openId = viewModel.folder?.id;
    final folders = viewModel.visibleFolders;
    final total = viewModel.loaded ? viewModel.totalItems : null;

    return CustomScrollView(
      slivers: [
        SliverList.list(
          children: [
            _SidebarRow(
              icon: LucideIcons.layers,
              label: l10n.allItemsTitle,
              count: total,
              selected: inAllItems,
              onPressed: _openAllItems,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 18, 8, 8),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.vaultFolders,
                  style: DesktopTheme.captionStyle(
                    context,
                  ).copyWith(fontWeight: FontWeight.w500),
                ),
              ),
            ),
            _SidebarRow(
              icon: LucideIcons.folderLock,
              label: l10n.vaultTitle,
              count: total,
              selected: inVault && !inAllItems && openId == null,
              level: 0,
              expanded: viewModel.subfolderCount(null) == 0
                  ? null
                  : viewModel.isExpanded(null),
              onToggle: () => viewModel.toggleExpanded(null),
              onPressed: () => _openFolder(null),
            ),
          ],
        ),
        SliverList.builder(
          itemCount: folders.length,
          itemBuilder: (context, index) {
            final folder = folders[index];
            final expanded = viewModel.subfolderCount(folder.id) == 0
                ? null
                : viewModel.isExpanded(folder.id);
            return Padding(
              padding: const EdgeInsets.only(top: 2),
              child: _SidebarRow(
                key: ValueKey(folder.id),
                icon: expanded ?? false
                    ? LucideIcons.folderOpen
                    : LucideIcons.folder,
                label: folder.name,
                count: folder.allItems,
                selected: inVault && openId == folder.id,
                level: viewModel.parentCount(folder) + 1,
                expanded: expanded,
                onToggle: () => viewModel.toggleExpanded(folder.id),
                onPressed: () => _openFolder(folder.id),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Looks like a text field, but opens the search.
class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final muted = theme.colorScheme.mutedForeground;
    return ShadButton.outline(
      height: MediaQuery.textScalerOf(context).scale(34),
      padding: const EdgeInsets.symmetric(horizontal: 11),
      expands: true,
      foregroundColor: muted,
      hoverForegroundColor: muted,
      textStyle: theme.textTheme.muted,
      leading: const Icon(LucideIcons.search, size: 16),
      trailing: KeyDesktop(commandShortcutLabel('K')),
      onPressed: onPressed,
      child: Text(context.l10n.searchAction, textAlign: TextAlign.start),
    );
  }
}

class _SidebarRow extends StatelessWidget {
  const _SidebarRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.count,
    this.selected = false,
    this.level,
    this.expanded,
    this.onToggle,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final int? count;
  final bool selected;

  /// How deep the row is in the folder tree. Null outside of it.
  final int? level;

  /// Null when there is nothing to expand.
  final bool? expanded;
  final VoidCallback? onToggle;

  /// Deeper folders keep this indent, so that their names stay readable.
  static const _deepestIndent = 5;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final level = this.level;
    final expanded = this.expanded;
    final count = this.count;
    final indent = level == null
        ? 0.0
        : 24 + 16.0 * level.clamp(0, _deepestIndent);

    final row = SelectableRowDesktop(
      selected: selected,
      padding: EdgeInsetsDirectional.only(start: 8 + indent, end: 8),
      onPressed: onPressed,
      child: Row(
        spacing: 8,
        children: [
          Icon(icon, size: 16, color: selected ? colors.primary : null),
          Expanded(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          if (count != null)
            Text('$count', style: DesktopTheme.captionStyle(context)),
        ],
      ),
    );
    if (expanded == null) return row;

    final l10n = context.l10n;
    return Stack(
      alignment: AlignmentDirectional.centerStart,
      children: [
        row,
        // Next to the row instead of in it, so both can be pressed.
        PositionedDirectional(
          start: indent - 20,
          child: Semantics(
            label:
                '${expanded ? l10n.collapseAction : l10n.expandAction} '
                '$label',
            child: ShadIconButton.ghost(
              width: 24,
              height: 24,
              iconSize: 16,
              padding: EdgeInsets.zero,
              foregroundColor: colors.foreground,
              icon: Icon(
                expanded ? LucideIcons.chevronDown : LucideIcons.chevronRight,
              ),
              onPressed: onToggle,
            ),
          ),
        ),
      ],
    );
  }
}
