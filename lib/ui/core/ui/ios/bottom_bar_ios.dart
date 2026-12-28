import 'package:cupertino_ui/cupertino_ui.dart';

/// Holds a screen's main action at the bottom, on the page background and
/// above the home indicator.
class BottomBarIos extends StatelessWidget {
  const BottomBarIos({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: child,
      ),
    );
  }
}
