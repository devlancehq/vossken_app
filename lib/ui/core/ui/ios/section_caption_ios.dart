import 'package:cupertino_ui/cupertino_ui.dart';

import '../../themes/ios_theme.dart';

/// Small grey text for a [CupertinoListSection] header or footer, lined up
/// with the text inside the section's rows.
class SectionCaptionIos extends StatelessWidget {
  const SectionCaptionIos(this.text, {super.key, this.color, this.icon});

  final String text;

  /// Defaults to [CupertinoColors.secondaryLabel].
  final Color? color;

  /// Shown before the text.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color =
        this.color ?? CupertinoColors.secondaryLabel.resolveFrom(context);
    final caption = Text(
      text,
      style: CupertinoTheme.of(
        context,
      ).textTheme.footnote.copyWith(color: color),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: icon == null
          ? caption
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Icon(icon, size: 16, color: color),
                Expanded(child: caption),
              ],
            ),
    );
  }
}
