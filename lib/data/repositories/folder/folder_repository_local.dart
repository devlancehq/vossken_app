import '../../../domain/models/folder/folder_tree.dart';
import '../../../domain/models/folder/record_counts.dart';
import '../../../utils/result.dart';
import '../../services/vault_session.dart';
import 'folder_mapper.dart';
import 'folder_repository.dart';

class FolderRepositoryLocal implements FolderRepository {
  FolderRepositoryLocal({required this._session});

  final VaultSession _session;

  @override
  Stream<void> get changes => _session.changes;

  @override
  Future<Result<FolderTree>> tree() => _session.runUnlocked(
    (core, vault) async => folderTreeFromJson(await core.listTree(vault)),
  );

  @override
  Future<Result<String>> add(String name, String? parentId) =>
      _session.runUnlocked(
        (core, vault) async => folderIdFromJson(
          await core.addFolder(vault, name, parentId: parentId),
        ),
        writes: true,
      );

  @override
  Future<Result<void>> rename(String id, String rev, String name) =>
      _session.runUnlocked(
        (core, vault) => core.renameFolder(vault, id, rev, name),
        writes: true,
      );

  @override
  Future<Result<void>> move(String id, String rev, String? parentId) =>
      _session.runUnlocked(
        (core, vault) => core.move(vault, id, rev, parentId: parentId),
        writes: true,
      );

  @override
  Future<Result<RecordCounts>> stats(String id) => _session.runUnlocked(
    (core, vault) async =>
        recordCountsFromJson(await core.folderStats(vault, id)),
  );

  @override
  Future<Result<RecordCounts>> delete(String id) => _session.runUnlocked(
    (core, vault) async =>
        recordCountsFromJson(await core.deleteFolder(vault, id)),
    writes: true,
  );
}
