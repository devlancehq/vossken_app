import 'package:cupertino_ui/cupertino_ui.dart';

import '../../themes/ios_theme.dart';
import 'checkbox_ios.dart';

/// One of several options, with a check mark on the picked one.
class OptionTileIos extends StatelessWidget {
  const OptionTileIos({
    super.key,
    required this.label,
    this.details,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String? details;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final details = this.details;
    return MergeSemantics(
      child: Semantics(
        checked: selected,
        inMutuallyExclusiveGroup: true,
        child: CupertinoListTile(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          title: Text(label, maxLines: 2),
          subtitle: details == null
              ? null
              : Text(
                  details,
                  maxLines: 12,
                  style: CupertinoTheme.of(context).textTheme.subheadline
                      .copyWith(
                        color: CupertinoColors.secondaryLabel.resolveFrom(
                          context,
                        ),
                      ),
                ),
          trailing: Padding(
            padding: const EdgeInsetsDirectional.only(start: 12),
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: SizedBox.square(
                  dimension: 22,
                  child: OverflowBox(
                    maxWidth: 44,
                    maxHeight: 44,
                    child: CheckboxIos(value: selected, onChanged: (_) {}),
                  ),
                ),
              ),
            ),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
