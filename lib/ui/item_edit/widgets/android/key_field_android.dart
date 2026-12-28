import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/item/field_value.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/item_icons.dart';
import '../../../core/ui/android/grouped_list_android.dart';
import '../../../core/ui/android/visibility_button_android.dart';
import '../field_form.dart';
import '../field_text.dart';

/// A key to type or paste, or the file it is from.
class KeyFieldAndroid extends StatelessWidget {
  const KeyFieldAndroid({super.key, required this.form});

  final FieldFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final file = form.viewModel.file;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (file == null)
          _TextInput(form: form)
        else
          _FileCard(form: form, file: file),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => unawaited(form.pickFile()),
          icon: const Icon(Icons.upload_file),
          label: Text(
            file == null ? l10n.fieldKeyUseFile : l10n.fieldKeyChooseFile,
          ),
        ),
      ],
    );
  }
}

class _TextInput extends StatelessWidget {
  const _TextInput({required this.form});

  final FieldFormState form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = form.kind;
    final viewModel = form.viewModel;
    final error = viewModel.keyError;
    return TextField(
      controller: form.value,
      focusNode: form.valueFocus,
      autofocus: true,
      enableSuggestions: false,
      autocorrect: false,
      smartDashesType: SmartDashesType.disabled,
      smartQuotesType: SmartQuotesType.disabled,
      keyboardType: kind.keyboard,
      minLines: 1,
      maxLines: 4,
      textInputAction: TextInputAction.done,
      onChanged: viewModel.setValue,
      onSubmitted: (_) => form.submit(),
      decoration: InputDecoration(
        labelText: kind.title(l10n),
        hintText: l10n.fieldKeyHint,
        helperText: l10n.fieldKeyHelp,
        helperMaxLines: 3,
        errorText: error == null ? null : keyErrorText(l10n, error),
        errorMaxLines: 3,
        prefixIcon: Icon(kind.icon.android),
        suffixIcon: VisibilityButtonAndroid(
          label: kind.inText(l10n),
          obscured: viewModel.obscured,
          onPressed: form.toggleObscured,
        ),
      ),
    );
  }
}

class _FileCard extends StatelessWidget {
  const _FileCard({required this.form, required this.file});

  final FieldFormState form;
  final KeyValue file;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final error = form.viewModel.keyError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        GroupedList(
          children: [
            ListTile(
              contentPadding: const EdgeInsetsDirectional.only(
                start: 16,
                end: 4,
              ),
              leading: Icon(
                Icons.insert_drive_file_outlined,
                color: colors.primary,
              ),
              title: Text(
                l10n.fieldKeyFile,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              subtitle: Text(
                file.fileName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onSurface,
                ),
              ),
              trailing: IconButton(
                onPressed: form.removeFile,
                tooltip: l10n.fieldKeyRemoveFile,
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Semantics(
            liveRegion: error != null,
            child: Text(
              error == null
                  ? l10n.fieldKeyFileHelp(formatSize(l10n, file.size))
                  : keyErrorText(l10n, error),
              style: theme.textTheme.bodySmall?.copyWith(
                color: error == null ? colors.onSurfaceVariant : colors.error,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
