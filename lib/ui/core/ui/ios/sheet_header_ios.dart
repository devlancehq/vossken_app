import 'package:cupertino_ui/cupertino_ui.dart';

/// Title of a sheet between its buttons.
class SheetHeaderIos extends StatelessWidget {
  const SheetHeaderIos({
    super.key,
    required this.leading,
    required this.title,
    this.trailing,
  });

  final Widget leading;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: NavigationToolbar(
        // Containers keep the title and the buttons apart for screen readers.
        leading: Semantics(container: true, child: leading),
        middle: Semantics(
          container: true,
          header: true,
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: CupertinoTheme.of(context).textTheme.navTitleTextStyle,
          ),
        ),
        trailing: trailing == null
            ? null
            : Semantics(container: true, child: trailing),
      ),
    );
  }
}

/// Text button of a navigation bar or a [SheetHeaderIos].
class BarTextButtonIos extends StatelessWidget {
  const BarTextButtonIos({
    super.key,
    required this.label,
    required this.onPressed,
  }) : _isMain = false;

  /// The bold action on the trailing side.
  const BarTextButtonIos.main({
    super.key,
    required this.label,
    required this.onPressed,
  }) : _isMain = true;

  final String label;
  final VoidCallback? onPressed;
  final bool _isMain;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      onPressed: onPressed,
      child: Text(
        label,
        maxLines: 1,
        style: _isMain ? const TextStyle(fontWeight: FontWeight.w600) : null,
      ),
    );
  }
}
