import 'package:cupertino_ui/cupertino_ui.dart';

import 'icon_list_tile_ios.dart';

/// Looks like [CupertinoListSection.insetGrouped] with [IconListTileIos]s in
/// it, for many rows. Only builds the visible ones.
class SliverListSectionIos extends StatelessWidget {
  const SliverListSectionIos({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.checkable = false,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  /// Whether the rows have a check mark.
  final bool checkable;

  static const _radius = Radius.circular(10);
  static const _dividerIndent = 14 + IconListTileIos.additionalDividerMargin;

  @override
  Widget build(BuildContext context) {
    final background = CupertinoColors.secondarySystemGroupedBackground
        .resolveFrom(context);
    final divider = CupertinoColors.separator.resolveFrom(context);
    final dividerHeight = 1 / MediaQuery.devicePixelRatioOf(context);
    return SliverList.builder(
      itemCount: itemCount,
      itemBuilder: (context, index) {
        final isLast = index == itemCount - 1;
        return ClipRRect(
          borderRadius: BorderRadius.vertical(
            top: index == 0 ? _radius : Radius.zero,
            bottom: isLast ? _radius : Radius.zero,
          ),
          child: ColoredBox(
            color: background,
            child: Column(
              children: [
                itemBuilder(context, index),
                if (!isLast)
                  Container(
                    height: dividerHeight,
                    margin: EdgeInsetsDirectional.only(
                      start:
                          _dividerIndent +
                          (checkable ? IconListTileIos.checkWidth : 0),
                    ),
                    color: divider,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
