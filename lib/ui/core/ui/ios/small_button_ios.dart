import 'package:cupertino_ui/cupertino_ui.dart';

import '../../themes/ios_theme.dart';

/// Small button with an icon, for actions next to a screen's main one.
class SmallButtonIos extends StatelessWidget {
  /// On a grey background.
  const SmallButtonIos({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.height = 34,
  }) : _look = _Look.grey;

  /// On a background in the brand colour.
  const SmallButtonIos.tinted({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.height = 34,
  }) : _look = _Look.tinted;

  /// Without a background.
  const SmallButtonIos.plain({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.height = 34,
  }) : _look = _Look.plain;

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  /// Grows with large text.
  final double height;

  final _Look _look;

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    const padding = EdgeInsets.symmetric(horizontal: 12, vertical: 7);
    final minimumSize = Size(44, height);
    const borderRadius = BorderRadius.all(Radius.circular(8));
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Icon(icon, size: 18),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.subheadline.copyWith(
              color: theme.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
    if (_look == _Look.plain) {
      return CupertinoButton(
        padding: padding,
        minimumSize: minimumSize,
        borderRadius: borderRadius,
        onPressed: onPressed,
        child: child,
      );
    }
    return CupertinoButton.tinted(
      color: _look == _Look.grey ? CupertinoColors.systemGrey : null,
      foregroundColor: theme.primaryColor,
      padding: padding,
      minimumSize: minimumSize,
      borderRadius: borderRadius,
      onPressed: onPressed,
      child: child,
    );
  }
}

enum _Look { grey, tinted, plain }
