import 'package:cupertino_ui/cupertino_ui.dart';

/// Icon button in a navigation bar.
class BarButtonIos extends StatelessWidget {
  const BarButtonIos({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: const Size.square(44),
      onPressed: onPressed,
      child: Icon(icon, size: 24, semanticLabel: label),
    );
  }
}
