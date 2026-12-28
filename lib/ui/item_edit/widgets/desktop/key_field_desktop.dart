import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/item/field_value.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/themes/desktop_theme.dart';
import '../../../core/ui/desktop/password_field_desktop.dart';
import '../field_form.dart';
import '../field_text.dart';

/// A key to type or paste, or the file it is from.
class KeyFieldDesktop extends StatelessWidget {
  const KeyFieldDesktop({super.key, required this.form});

  final FieldFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = form.kind;
    final viewModel = form.viewModel;
    final file = viewModel.file;
    final error = viewModel.keyError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (file == null)
          PasswordFieldDesktop(
            label: kind.titleDesktop(l10n),
            secretName: kind.inText(l10n),
            placeholder: l10n.fieldKeyHint,
            help: l10n.fieldKeyHelp,
            error: error == null ? null : keyErrorText(l10n, error),
            maxLines: 4,
            controller: form.value,
            focusNode: form.valueFocus,
            autofocus: true,
            keyboardType: kind.keyboard,
            textInputAction: TextInputAction.done,
            obscured: viewModel.obscured,
            onToggleObscured: form.toggleObscured,
            onChanged: viewModel.setValue,
            onSubmitted: (_) => form.submit(),
          )
        else ...[
          _FileCard(file: file, onChange: () => unawaited(form.pickFile())),
          const SizedBox(height: 8),
          Semantics(
            liveRegion: error != null,
            child: Text(
              error == null
                  ? l10n.fieldKeyFileHelpDesktop
                  : keyErrorText(l10n, error),
              style: DesktopTheme.captionStyle(context).copyWith(
                color: error == null
                    ? null
                    : ShadTheme.of(context).colorScheme.destructive,
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: ShadButton.outline(
              size: ShadButtonSize.sm,
              leading: Icon(
                file == null ? LucideIcons.fileUp : LucideIcons.clipboardPaste,
                size: 16,
              ),
              onPressed: file == null
                  ? () => unawaited(form.pickFile())
                  : form.removeFile,
              child: Text(
                file == null ? l10n.fieldKeyUseFile : l10n.fieldKeyUseText,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FileCard extends StatelessWidget {
  const _FileCard({required this.file, required this.onChange});

  final KeyValue file;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.card,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        spacing: 12,
        children: [
          Icon(LucideIcons.fileText, size: 20, color: colors.mutedForeground),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.small.copyWith(
                    color: colors.foreground,
                  ),
                ),
                Text(
                  formatSize(l10n, file.size),
                  style: DesktopTheme.captionStyle(context),
                ),
              ],
            ),
          ),
          ShadButton.outline(
            size: ShadButtonSize.sm,
            onPressed: onChange,
            child: Text(l10n.fieldKeyChangeFile),
          ),
        ],
      ),
    );
  }
}
