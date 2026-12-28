import 'package:cupertino_ui/cupertino_ui.dart';

/// Round [CupertinoCheckbox] in the size iOS uses in lists.
class CheckboxIos extends StatelessWidget {
  const CheckboxIos({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return Transform.scale(
      scale: 22 / CupertinoCheckbox.width,
      child: CupertinoCheckbox(
        shape: const CircleBorder(),
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? CupertinoTheme.of(context).primaryColor
              : CupertinoColors.transparent,
        ),
        side: value
            ? BorderSide.none
            : BorderSide(
                color: CupertinoColors.tertiaryLabel.resolveFrom(context),
              ),
        value: value,
        onChanged: onChanged == null
            ? null
            : (value) => onChanged(value ?? false),
      ),
    );
  }
}
