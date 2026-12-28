import 'package:cupertino_ui/cupertino_ui.dart';

import '../../themes/ios_theme.dart';
import '../notice_card.dart';

/// [NoticeCard] in the look of a list section.
class NoticeCardIos extends StatelessWidget {
  const NoticeCardIos({
    super.key,
    required this.icon,
    required this.message,
    required this.actions,
  });

  final IconData icon;
  final String message;

  /// The buttons, the main one last.
  final List<({String label, VoidCallback onPressed})> actions;

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final text = theme.textTheme.subheadline;
    return NoticeCard(
      icon: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: CupertinoColors.systemFill.resolveFrom(context),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 22,
          color: CupertinoColors.label.resolveFrom(context),
        ),
      ),
      message: message,
      textStyle: text,
      color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(
        context,
      ),
      borderRadius: 10,
      actions: [
        for (final (:label, :onPressed) in actions)
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            minimumSize: const Size(44, 44),
            onPressed: onPressed,
            child: Text(
              label,
              style: text.copyWith(
                color: theme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}
