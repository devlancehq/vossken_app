import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../domain/models/folder/folder.dart';
import '../../../l10n/l10n.dart';
import '../../core/ui/command_listener.dart';
import '../view_models/folder_name_viewmodel.dart';
import 'folder_text.dart';

/// What the dialogs for a folder's name have in common. Closes its route once
/// the folder is saved. [builder] draws the platform's look.
class FolderNameForm extends StatefulWidget {
  const FolderNameForm({
    super.key,
    this.folder,
    this.parentId,
    this.parentPath = const [],
    required this.builder,
  });

  /// The folder to rename. Null for a new one.
  final Folder? folder;

  /// Where a new folder is created. Null for the top level.
  final String? parentId;

  /// Folder names from the top down to [parentId].
  final List<String> parentPath;
  final Widget Function(BuildContext context, FolderNameFormState form)
  builder;

  @override
  State<FolderNameForm> createState() => FolderNameFormState();
}

class FolderNameFormState extends State<FolderNameForm> {
  late final FolderNameViewModel viewModel;
  late final TextEditingController name;
  final focus = FocusNode();

  @override
  void initState() {
    super.initState();
    viewModel = FolderNameViewModel(
      folderRepository: context.read(),
      autoLockRepository: context.read(),
      folder: widget.folder,
      parentId: widget.parentId,
    );
    // Typing replaces the old name.
    name = TextEditingController.fromValue(
      TextEditingValue(
        text: viewModel.name,
        selection: TextSelection(
          baseOffset: 0,
          extentOffset: viewModel.name.length,
        ),
      ),
    );
  }

  @override
  void dispose() {
    viewModel.dispose();
    name.dispose();
    focus.dispose();
    super.dispose();
  }

  String get title => viewModel.isNew
      ? context.l10n.newFolderTitle
      : context.l10n.folderRenameTitle;

  /// Where the new folder goes. Null when renaming.
  String? get place {
    if (!viewModel.isNew) return null;
    final l10n = context.l10n;
    return widget.parentPath.isEmpty
        ? l10n.folderAtTopLevel
        : l10n.newItemSavedInPath(widget.parentPath.join(' › '));
  }

  String? get error => viewModel.problem?.text(
    context.l10n,
    atTopLevel: viewModel.parentId == null,
  );

  String get submitLabel => viewModel.isNew
      ? context.l10n.folderCreateAction
      : context.l10n.saveAction;

  /// Null while there is no name or it is being saved.
  VoidCallback? get submit => viewModel.canSave && !viewModel.save.running
      ? () => unawaited(viewModel.save.execute())
      : null;

  /// For the keyboard's button, which would close the keyboard otherwise.
  void submitFromKeyboard() => submit?.call();

  void cancel() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    return CommandListener(
      command: viewModel.save,
      onOk: (context, _) => Navigator.of(context).pop(),
      onError: (context, _) => focus.requestFocus(),
      child: ListenableBuilder(
        listenable: Listenable.merge([viewModel, viewModel.save]),
        builder: (context, _) => widget.builder(context, this),
      ),
    );
  }
}
