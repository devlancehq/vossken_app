import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../themes/colors.dart';

/// Warning at the top of a list. It can be closed if there is an [onDismiss].
class NoticeDesktop extends StatelessWidget {
  const NoticeDesktop({
    super.key,
    required this.message,
    this.onDismiss,
    this.actions = const [],
  });

  final String message;
  final VoidCallback? onDismiss;

  /// Small buttons below the message.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = context.vossken;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.card,
        border: Border.all(color: colors.warningFill),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              LucideIcons.triangleAlert,
              size: 16,
              color: colors.warning,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Text(
                  message,
                  style: theme.textTheme.muted.copyWith(color: colors.warning),
                ),
                if (actions.isNotEmpty)
                  Wrap(spacing: 8, runSpacing: 8, children: actions),
              ],
            ),
          ),
          if (onDismiss != null)
            Semantics(
              label: context.l10n.dismissAction,
              child: ShadIconButton.ghost(
                width: 24,
                height: 24,
                iconSize: 16,
                padding: EdgeInsets.zero,
                foregroundColor: colors.warning,
                icon: const Icon(LucideIcons.x),
                onPressed: onDismiss,
              ),
            ),
        ],
      ),
    );
  }
}
