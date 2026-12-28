import 'package:material_ui/material_ui.dart';

import '../../themes/android_theme.dart';

/// A page's main action, for [Scaffold.bottomNavigationBar].
class BottomButtonAndroid extends StatelessWidget {
  const BottomButtonAndroid({
    super.key,
    required this.label,
    this.isDestructive = false,
    this.isBusy = false,
    required this.onPressed,
  });

  final String label;
  final bool isDestructive;

  /// Shows a progress indicator instead of the label.
  final bool isBusy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = AndroidTheme.largeButton(context);
    // The scaffold leaves this bar behind the keyboard.
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: BottomAppBar(
        height: 80,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: FilledButton(
          style: isDestructive
              ? style.merge(
                  FilledButton.styleFrom(
                    backgroundColor: colors.error,
                    foregroundColor: colors.onError,
                  ),
                )
              : style,
          onPressed: onPressed,
          child: isBusy
              ? const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 3),
                )
              : Text(label),
        ),
      ),
    );
  }
}
