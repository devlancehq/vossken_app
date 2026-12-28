import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../domain/models/folder/folder.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/themes/ios_theme.dart';
import '../folder_name_form.dart';

/// Renames [folder], or creates one in [parentId] when it is null.
Future<void> showFolderNameDialogIos(
  BuildContext context, {
  Folder? folder,
  String? parentId,
  List<String> parentPath = const [],
}) {
  return showCupertinoDialog<void>(
    context: context,
    builder: (context) => FolderNameForm(
      folder: folder,
      parentId: parentId,
      parentPath: parentPath,
      builder: (context, form) {
        final l10n = context.l10n;
        final place = form.place;
        final error = form.error;
        return CupertinoAlertDialog(
          title: Text(form.title),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (place != null) Text(place),
              const SizedBox(height: 16),
              MergeSemantics(
                child: Semantics(
                  label: l10n.folderNameLabel,
                  child: CupertinoTextField(
                    controller: form.name,
                    focusNode: form.focus,
                    autofocus: true,
                    placeholder: l10n.folderNameLabel,
                    padding: const EdgeInsets.all(8),
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    clearButtonMode: OverlayVisibilityMode.editing,
                    onChanged: form.viewModel.setName,
                    onEditingComplete: form.submitFromKeyboard,
                  ),
                ),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      error,
                      textAlign: TextAlign.start,
                      style: CupertinoTheme.of(context).textTheme.footnote
                          .copyWith(
                            color: CupertinoColors.destructiveRed.resolveFrom(
                              context,
                            ),
                          ),
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: form.cancel,
              child: Text(l10n.cancelAction),
            ),
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: form.submit,
              child: Text(form.submitLabel),
            ),
          ],
        );
      },
    ),
  );
}
