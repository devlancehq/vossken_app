import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/folder/folder_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/folder/folder.dart';
import '../../../domain/models/folder/folder_tree.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// Why a folder can't be saved with its name.
sealed class FolderNameProblem {
  const FolderNameProblem();
}

/// [name] is the folder that already has it.
class FolderNameTaken extends FolderNameProblem {
  const FolderNameTaken(this.name);

  final String name;
}

class FolderNameTooLong extends FolderNameProblem {
  const FolderNameTooLong();
}

/// Not about the name itself.
class FolderNotSaved extends FolderNameProblem {
  const FolderNotSaved(this.error);

  final Exception error;
}

/// The name of a new folder in [parentId], or a new name for [folder].
class FolderNameViewModel extends ChangeNotifier {
  FolderNameViewModel({
    required this._folderRepository,
    required this._autoLockRepository,
    this.folder,
    String? parentId,
  }) : assert(folder == null || parentId == null),
       parentId = folder?.parentId ?? parentId,
       _name = folder?.name ?? '' {
    save = Command0(_save);
  }

  /// The most the core allows, in UTF-8.
  static const _maxBytes = 255;

  final FolderRepository _folderRepository;
  final AutoLockRepository _autoLockRepository;

  /// Null for a new folder.
  final Folder? folder;

  /// Null for the top level.
  final String? parentId;

  late final Command0<void> save;

  bool _disposed = false;
  String _name;
  FolderNameProblem? _problem;

  bool get isNew => folder == null;
  String get name => _name;

  /// Of the last try. Null again once the name changes.
  FolderNameProblem? get problem => _problem;

  bool get canSave => _name.trim().isNotEmpty;

  void setName(String name) {
    _autoLockRepository.activity();
    if (name == _name) return;
    _name = name;
    _problem = null;
    notifyListeners();
  }

  Future<Result<void>> _save() async {
    final name = _name.trim();
    final Result<void> result;
    if (folder case final folder?) {
      if (name == folder.name) return const Result.ok(null);
      result = await _rename(folder.id, name);
    } else {
      result = await _folderRepository.add(name, parentId);
    }
    if (result case Error(:final error)) {
      final problem = await _problemOf(error, name);
      if (!_disposed) {
        _problem = problem;
        notifyListeners();
      }
    }
    return result;
  }

  Future<Result<void>> _rename(String id, String name) async {
    // The folder may have changed since it was shown.
    switch (await _folderRepository.tree()) {
      case Ok(:final value):
        final current = value.byId(id);
        return current == null
            ? const Result.error(
                VosskenException(VosskenError.notFound, 'No such folder'),
              )
            : _folderRepository.rename(id, current.rev, name);
      case Error(:final error):
        return Result.error(error);
    }
  }

  Future<FolderNameProblem> _problemOf(Exception error, String name) async {
    if (error case VosskenException(error: VosskenError.invalidArgument)) {
      if (utf8.encode(name).length > _maxBytes) {
        return const FolderNameTooLong();
      }
      final tree = switch (await _folderRepository.tree()) {
        Ok(:final value) => value,
        Error() => FolderTree.empty,
      };
      for (final sibling in tree.childrenOf(parentId)) {
        if (sibling.id != folder?.id &&
            sibling.name.toLowerCase() == name.toLowerCase()) {
          return FolderNameTaken(sibling.name);
        }
      }
      return FolderNameTaken(name);
    }
    return FolderNotSaved(error);
  }

  @override
  void dispose() {
    _disposed = true;
    save.dispose();
    super.dispose();
  }
}
