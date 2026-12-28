import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/folder/folder.dart';
import '../../../../l10n/l10n.dart';
import '../../../core/ui/desktop/dialog_desktop.dart';
import '../../../core/ui/desktop/labeled_field_desktop.dart';
import '../folder_name_form.dart';

/// Renames [folder], or creates one in [parentId] when it is null.
Future<void> showFolderNameDialogDesktop(
  BuildContext context, {
  Folder? folder,
  String? parentId,
  List<String> parentPath = const [],
}) {
  return showDialogDesktop<void>(
    context: context,
    barrierLabel: context.l10n.cancelAction,
    builder: (context) => FolderNameForm(
      folder: folder,
      parentId: parentId,
      parentPath: parentPath,
      builder: (context, form) {
        final l10n = context.l10n;
        final place = form.place;
        final error = form.error;
        return ShadDialog(
          closeIcon: const SizedBox.shrink(),
          title: Text(form.title),
          description: place == null ? null : Text(place),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              LabeledFieldDesktop(
                label: l10n.folderNameLabel,
                error: error,
                child: MergeSemantics(
                  child: Semantics(
                    label: l10n.folderNameLabel,
                    child: ShadInput(
                      controller: form.name,
                      focusNode: form.focus,
                      autofocus: true,
                      onChanged: form.viewModel.setName,
                      onEditingComplete: form.submitFromKeyboard,
                      decoration: ShadDecoration(hasError: error != null),
                    ),
                  ),
                ),
              ),
              OverflowBar(
                alignment: MainAxisAlignment.end,
                overflowAlignment: OverflowBarAlignment.end,
                spacing: 8,
                overflowSpacing: 8,
                children: [
                  ShadButton.outline(
                    onPressed: form.cancel,
                    child: Text(l10n.cancelAction),
                  ),
                  ShadButton(
                    enabled: form.submit != null,
                    trailing: const Icon(LucideIcons.cornerDownLeft, size: 12),
                    onPressed: form.submit,
                    child: Text(form.submitLabel),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
}
