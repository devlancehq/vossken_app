import '../../../domain/models/folder/folder_tree.dart';
import '../../../domain/models/folder/record_counts.dart';
import '../../../utils/result.dart';

/// The folders of the unlocked vault. `rev` works as it does for items.
abstract class FolderRepository {
  /// Fires when items or folders changed, so open lists reload.
  Stream<void> get changes;

  Future<Result<FolderTree>> tree();

  /// Adds a folder in [parentId], or at the top level when it is null, and
  /// returns its id. Names are unique in their parent, whatever their case.
  Future<Result<String>> add(String name, String? parentId);

  Future<Result<void>> rename(String id, String rev, String name);

  /// Moves the folder into [parentId], or to the top level when it is null.
  Future<Result<void>> move(String id, String rev, String? parentId);

  /// What [delete] would remove, the folder itself included.
  Future<Result<RecordCounts>> stats(String id);

  /// Deletes the folder and everything inside. All or nothing.
  Future<Result<RecordCounts>> delete(String id);
}
