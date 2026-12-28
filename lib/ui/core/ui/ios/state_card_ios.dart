import 'package:cupertino_ui/cupertino_ui.dart';

import '../../themes/ios_theme.dart';

/// How something is doing, at the top of its page.
class StateCardIos extends StatelessWidget {
  const StateCardIos({
    super.key,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.title,
    required this.text,
    this.action,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final String title;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(
          context,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: background,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34, color: foreground),
            ),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: theme.title2.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.subheadline.copyWith(
                color: IosTheme.supportingText.resolveFrom(context),
              ),
            ),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
