import 'package:cupertino_ui/cupertino_ui.dart';

/// Wide button for a screen's main actions.
class ActionButtonIos extends StatelessWidget {
  const ActionButtonIos({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.isDestructive = false,
  }) : _filled = true;

  /// Grey button for the less important action.
  const ActionButtonIos.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  }) : busy = false,
       isDestructive = false,
       _filled = false;

  final String label;
  final VoidCallback? onPressed;

  /// Shown before the label.
  final IconData? icon;

  /// Shows an activity indicator instead of the label.
  final bool busy;

  /// Red, for an action that deletes something.
  final bool isDestructive;
  final bool _filled;

  @override
  Widget build(BuildContext context) {
    const padding = EdgeInsets.symmetric(horizontal: 20, vertical: 14);
    const minimumSize = Size(44, 50);
    final color = onPressed == null
        ? CupertinoColors.tertiaryLabel.resolveFrom(context)
        : isDestructive
        ? CupertinoColors.white
        : null;
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        height: 22 / 17,
        color: color,
      ),
    );
    final Widget child;
    if (busy) {
      child = const CupertinoActivityIndicator();
    } else if (icon == null) {
      child = text;
    } else {
      child = Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Icon(icon, size: 22, color: color),
          Flexible(child: text),
        ],
      );
    }

    return _filled
        ? CupertinoButton.filled(
            color: isDestructive ? CupertinoColors.destructiveRed : null,
            padding: padding,
            minimumSize: minimumSize,
            onPressed: onPressed,
            child: child,
          )
        : CupertinoButton(
            color: CupertinoColors.tertiarySystemFill,
            foregroundColor: CupertinoTheme.of(context).primaryColor,
            padding: padding,
            minimumSize: minimumSize,
            onPressed: onPressed,
            child: child,
          );
  }
}
