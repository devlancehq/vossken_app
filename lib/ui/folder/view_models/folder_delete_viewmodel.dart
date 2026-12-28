import '../../../data/repositories/folder/folder_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/folder/folder_deletion.dart';
import '../../../domain/models/folder/record_counts.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// Deletes a folder with everything inside, after a look at what that is.
class FolderDeleteViewModel {
  FolderDeleteViewModel({required this._folderRepository}) {
    check = Command1(_check);
    delete = Command1(_folderRepository.delete);
  }

  final FolderRepository _folderRepository;

  /// What [delete] would remove, by the folder's id.
  late final Command1<FolderDeletion, String> check;
  late final Command1<RecordCounts, String> delete;

  Future<Result<FolderDeletion>> _check(String id) async {
    final RecordCounts counts;
    switch (await _folderRepository.stats(id)) {
      case Ok(:final value):
        counts = value;
      case Error(:final error):
        return Result.error(error);
    }
    switch (await _folderRepository.tree()) {
      case Ok(:final value):
        final folder = value.byId(id);
        if (folder == null) {
          return const Result.error(
            VosskenException(VosskenError.notFound, 'No such folder'),
          );
        }
        final ids = value.subtreeOf(id);
        return Result.ok(
          FolderDeletion(
            name: folder.name,
            folderNames: [
              for (final folder in value.folders)
                if (ids.contains(folder.id)) folder.name,
            ],
            items: counts.items,
          ),
        );
      case Error(:final error):
        return Result.error(error);
    }
  }

  void dispose() {
    check.dispose();
    delete.dispose();
  }
}
