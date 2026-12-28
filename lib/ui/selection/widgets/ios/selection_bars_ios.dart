import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../core/ui/ios/tab_bar_cover_ios.dart';
import '../../view_models/selection.dart';
import '../selection_actions.dart';

/// Left in the navigation bar while entries are selected.
class SelectAllButtonIos extends StatelessWidget {
  const SelectAllButtonIos({super.key, required this.selection});

  final Selection selection;

  @override
  Widget build(BuildContext context) => TextBarButtonIos(
    label: selection.hasAll
        ? context.l10n.selectionNone
        : context.l10n.selectionAll,
    onPressed: selection.toggleAll,
  );
}

/// Text button in a navigation bar.
class TextBarButtonIos extends StatelessWidget {
  const TextBarButtonIos({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => CupertinoButton(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    onPressed: onPressed,
    child: Text(label, maxLines: 1),
  );
}

/// Covers the tab bar while entries are selected.
class SelectionToolbarIos extends StatefulWidget {
  const SelectionToolbarIos({
    super.key,
    required this.selection,
    required this.actions,
    required this.child,
  });

  /// The page, which keeps its state when the toolbar comes and goes.
  final Widget child;
  final Selection selection;
  final SelectionActionsState actions;

  @override
  State<SelectionToolbarIos> createState() => _SelectionToolbarIosState();
}

class _SelectionToolbarIosState extends State<SelectionToolbarIos> {
  final _portal = OverlayPortalController();
  ValueNotifier<bool>? _isTabBarCovered;

  @override
  void initState() {
    super.initState();
    _isTabBarCovered = TabBarCoverIos.maybeOf(context);
    widget.selection.addListener(_update);
    _update();
  }

  @override
  void didUpdateWidget(SelectionToolbarIos oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selection == oldWidget.selection) return;
    oldWidget.selection.removeListener(_update);
    widget.selection.addListener(_update);
    // The portal can't change while the page is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _update();
    });
  }

  @override
  void dispose() {
    widget.selection.removeListener(_update);
    if (_portal.isShowing) {
      final isTabBarCovered = _isTabBarCovered;
      // The tab bar can't change while the page is taken away.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => isTabBarCovered?.value = false,
      );
    }
    super.dispose();
  }

  /// An empty overlay can make VoiceOver lose the whole page, so there is
  /// only one while entries are selected.
  void _update() {
    final isActive = widget.selection.isActive;
    if (isActive == _portal.isShowing) return;
    isActive ? _portal.show() : _portal.hide();
    _isTabBarCovered?.value = isActive;
  }

  @override
  Widget build(BuildContext context) {
    // The page's padding includes the tab bar.
    final height = MediaQuery.paddingOf(context).bottom;
    return OverlayPortal(
      overlayLocation: OverlayChildLocation.rootOverlay,
      controller: _portal,
      overlayChildBuilder: (context) => Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        height: height,
        child: _toolbar(context),
      ),
      child: widget.child,
    );
  }

  Widget _toolbar(BuildContext context) {
    final l10n = context.l10n;
    final selection = widget.selection;
    final theme = CupertinoTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(
          context,
        ),
        border: Border(
          top: BorderSide(
            color: CupertinoColors.separator.resolveFrom(context),
            width: 0,
          ),
        ),
      ),
      // As in the tab bar, the labels keep their size.
      child: MediaQuery.withNoTextScaling(
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: 50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ToolbarButton(
                  icon: CupertinoIcons.folder,
                  label: l10n.itemMoveAction,
                  color: theme.primaryColor,
                  onPressed: selection.canMove
                      ? () => unawaited(widget.actions.moveSelected(selection))
                      : null,
                ),
                _ToolbarButton(
                  icon: CupertinoIcons.trash,
                  label: l10n.deleteAction,
                  color: CupertinoColors.destructiveRed.resolveFrom(context),
                  onPressed: selection.count == 0
                      ? null
                      : () => unawaited(
                          widget.actions.deleteSelected(selection),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = onPressed == null
        ? CupertinoColors.tertiaryLabel.resolveFrom(context)
        : this.color;
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      onPressed: onPressed,
      child: Row(
        spacing: 6,
        children: [
          Icon(icon, size: 22, color: color),
          Text(label, style: TextStyle(color: color)),
        ],
      ),
    );
  }
}
