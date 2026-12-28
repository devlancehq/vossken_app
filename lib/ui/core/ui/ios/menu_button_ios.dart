import 'package:cupertino_ui/cupertino_ui.dart';

import 'bar_button_ios.dart';

/// Button in a navigation bar that opens a menu.
class MenuButtonIos extends StatefulWidget {
  const MenuButtonIos({
    super.key,
    required this.icon,
    required this.label,
    required this.children,
  });

  final IconData icon;
  final String label;
  final List<Widget> children;

  @override
  State<MenuButtonIos> createState() => _MenuButtonIosState();
}

class _MenuButtonIosState extends State<MenuButtonIos> {
  Key _menuKey = UniqueKey();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Animations stop while another page covers this one. A menu that is
    // still closing then would stay open and take the taps on that page.
    if (!TickerMode.valuesOf(context).enabled) _menuKey = UniqueKey();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoMenuAnchor(
      key: _menuKey,
      useRootOverlay: true,
      consumeOutsideTaps: true,
      menuChildren: widget.children,
      builder: (context, controller, _) => BarButtonIos(
        icon: widget.icon,
        label: widget.label,
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
