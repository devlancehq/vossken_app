import 'package:material_ui/material_ui.dart';

import '../letters_or_icon.dart';

/// Material 3 grouped list: [ListTile]s in a rounded group, separated by
/// small gaps, with small inner corners.
class GroupedList extends StatelessWidget {
  const GroupedList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => _Group(
    borderRadius: BorderRadius.circular(_radius),
    child: Column(spacing: _gap, children: children),
  );
}

/// [GroupedList] for many rows. Only builds the visible ones.
class SliverGroupedList extends StatelessWidget {
  const SliverGroupedList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) => SliverList.separated(
    itemCount: itemCount,
    separatorBuilder: (_, _) => const SizedBox(height: _gap),
    itemBuilder: (context, index) => _Group(
      borderRadius: BorderRadius.vertical(
        top: index == 0 ? const Radius.circular(_radius) : Radius.zero,
        bottom: index == itemCount - 1
            ? const Radius.circular(_radius)
            : Radius.zero,
      ),
      child: itemBuilder(context, index),
    ),
  );
}

const _radius = 16.0;
const _gap = 2.0;

/// The look of the rows, with [borderRadius] as the outer corners.
class _Group extends StatelessWidget {
  const _Group({required this.borderRadius, required this.child});

  final BorderRadius borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListTileTheme.merge(
      tileColor: colors.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      minVerticalPadding: 12,
      minTileHeight: 64,
      child: Material(
        type: MaterialType.transparency,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

/// Title above a [GroupedList].
class GroupedListHeader extends StatelessWidget {
  const GroupedListHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

/// Round icon or letters used as the leading widget of a [GroupedList] tile.
class GroupedListIcon extends StatelessWidget {
  const GroupedListIcon(
    this.icon, {
    super.key,
    this.letters,
    this.backgroundColor,
    this.foregroundColor,
  });

  final IconData icon;

  /// Shown instead of the icon.
  final String? letters;

  /// Defaults to [ColorScheme.secondaryContainer].
  final Color? backgroundColor;

  /// Defaults to [ColorScheme.onSecondaryContainer].
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return CircleAvatar(
      radius: 20,
      backgroundColor: backgroundColor ?? colors.secondaryContainer,
      child: LettersOrIcon(
        letters: letters,
        style: theme.textTheme.titleMedium?.copyWith(letterSpacing: 0),
        icon: icon,
        iconSize: 24,
        color: foregroundColor ?? colors.onSecondaryContainer,
      ),
    );
  }
}
