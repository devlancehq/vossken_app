import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../themes/colors.dart';
import '../password_dialog_form.dart';
import 'password_field_desktop.dart';

/// Asks for the master password.
class PasswordDialogDesktop extends StatelessWidget {
  const PasswordDialogDesktop({
    super.key,
    required this.form,
    this.isDestructive = false,
    this.warning,
    this.help,
    this.note,
    this.otherAction,
  });

  final PasswordDialogForm form;

  /// Whether the button deletes something.
  final bool isDestructive;

  /// Shown in red above the field.
  final String? warning;

  /// Shown below the field while there is no error.
  final String? help;

  /// Something to know, shown above the buttons.
  final String? note;

  /// A button away from the others.
  final Widget? otherAction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final warning = this.warning;
    final note = this.note;
    final otherAction = this.otherAction;
    final noteColors = context.vossken;
    final buttons = OverflowBar(
      // Takes the whole width with an alignment.
      alignment: otherAction == null ? MainAxisAlignment.end : null,
      overflowAlignment: OverflowBarAlignment.end,
      spacing: 8,
      overflowSpacing: 8,
      children: [
        ShadButton.outline(
          enabled: form.cancel != null,
          onPressed: form.cancel,
          child: Text(l10n.cancelAction),
        ),
        ShadButton.raw(
          variant: isDestructive
              ? ShadButtonVariant.destructive
              : ShadButtonVariant.primary,
          enabled: form.submit != null,
          leading: form.isBusy
              ? SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: isDestructive
                        ? colors.destructiveForeground
                        : colors.primaryForeground,
                  ),
                )
              : null,
          trailing: form.isBusy || isDestructive
              ? null
              : const Icon(LucideIcons.cornerDownLeft, size: 12),
          onPressed: form.submit,
          child: Flexible(
            child: Text(form.action, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
    );
    return ShadDialog(
      closeIcon: const SizedBox.shrink(),
      title: isDestructive
          ? Row(
              spacing: 12,
              children: [
                Icon(LucideIcons.trash2, size: 20, color: colors.destructive),
                Expanded(child: Text(form.title)),
              ],
            )
          : Text(form.title),
      description: Text(form.text),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          if (warning != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: colors.destructive.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                warning,
                style: theme.textTheme.small.copyWith(
                  color: colors.destructive,
                ),
              ),
            ),
          AbsorbPointer(
            absorbing: form.isBusy,
            child: PasswordFieldDesktop(
              label: l10n.createVaultPasswordLabel,
              focusNode: form.focus,
              autofocus: true,
              obscured: form.obscured,
              onChanged: form.setPassword,
              onEditingComplete: form.submitFromKeyboard,
              onToggleObscured: form.toggleObscured,
              error: form.error,
              help: help,
            ),
          ),
          if (note != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                border: Border.all(color: noteColors.warningFill),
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
                      color: noteColors.warning,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      note,
                      style: theme.textTheme.muted.copyWith(
                        color: noteColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (otherAction == null)
            buttons
          else
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 8,
              children: [otherAction, buttons],
            ),
        ],
      ),
    );
  }
}
