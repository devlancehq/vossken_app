import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/folder/folder.dart';
import '../../../../l10n/l10n.dart';
import '../folder_name_form.dart';

/// Renames [folder], or creates one in [parentId] when it is null.
Future<void> showFolderNameDialogAndroid(
  BuildContext context, {
  Folder? folder,
  String? parentId,
  List<String> parentPath = const [],
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => FolderNameForm(
      folder: folder,
      parentId: parentId,
      parentPath: parentPath,
      builder: (context, form) {
        final theme = Theme.of(context);
        final l10n = context.l10n;
        final place = form.place;
        return AlertDialog(
          title: Text(form.title),
          scrollable: true,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (place != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    place,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              Padding(
                // Room for the floating label.
                padding: const EdgeInsets.only(top: 8),
                child: TextField(
                  controller: form.name,
                  focusNode: form.focus,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  onChanged: form.viewModel.setName,
                  onEditingComplete: form.submitFromKeyboard,
                  decoration: InputDecoration(
                    labelText: l10n.folderNameLabel,
                    errorText: form.error,
                    errorMaxLines: 4,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: form.cancel, child: Text(l10n.cancelAction)),
            TextButton(
              onPressed: form.submit,
              child: Text(form.submitLabel),
            ),
          ],
        );
      },
    ),
  );
}
