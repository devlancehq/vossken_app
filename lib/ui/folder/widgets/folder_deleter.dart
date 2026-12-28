import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../domain/models/folder/folder.dart';
import '../../../domain/models/folder/folder_deletion.dart';
import '../../../utils/result.dart';
import '../view_models/folder_delete_viewmodel.dart';

/// Asks before it deletes a folder. [builder] gets the action for a menu.
class FolderDeleter extends StatefulWidget {
  const FolderDeleter({
    super.key,
    required this.confirm,
    required this.onError,
    required this.builder,
  });

  /// True if the folder can be deleted.
  final Future<bool?> Function(BuildContext context, FolderDeletion deletion)
  confirm;
  final void Function(BuildContext context, Exception error) onError;
  final Widget Function(
    BuildContext context,
    Future<void> Function(Folder folder) delete,
  )
  builder;

  @override
  State<FolderDeleter> createState() => _FolderDeleterState();
}

class _FolderDeleterState extends State<FolderDeleter> {
  late final FolderDeleteViewModel _viewModel;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _viewModel = FolderDeleteViewModel(folderRepository: context.read());
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _delete(Folder folder) async {
    if (_busy) return;
    _busy = true;
    try {
      await _viewModel.check.execute(folder.id);
      if (!mounted) return;
      switch (_viewModel.check.result) {
        case Ok(value: final deletion):
          if (await widget.confirm(context, deletion) != true) return;
        case Error(:final error):
          return widget.onError(context, error);
        case null:
          return;
      }
      if (!mounted) return;
      await _viewModel.delete.execute(folder.id);
      if (!mounted) return;
      if (_viewModel.delete.result case Error(:final error)) {
        widget.onError(context, error);
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _delete);
}
