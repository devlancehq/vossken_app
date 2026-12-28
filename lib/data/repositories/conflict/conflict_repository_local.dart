import '../../../domain/models/conflict/conflict_choice.dart';
import '../../../domain/models/conflict/conflict_comparison.dart';
import '../../../domain/models/conflict/item_conflict.dart';
import '../../../utils/result.dart';
import '../../services/vault_session.dart';
import 'conflict_mapper.dart';
import 'conflict_repository.dart';

class ConflictRepositoryLocal implements ConflictRepository {
  ConflictRepositoryLocal({required this._session});

  final VaultSession _session;

  @override
  Stream<void> get changes => _session.changes;

  @override
  Future<Result<List<ItemConflict>>> list() => _session.runUnlocked(
    (core, vault) async => conflictsFromJson(await core.listConflicts(vault)),
  );

  @override
  Future<Result<ConflictComparison>> compare(String copyId) =>
      _session.runUnlocked(
        (core, vault) async => conflictComparisonFromJson(
          await core.getConflict(vault, copyId),
        ),
      );

  @override
  Future<Result<void>> resolve(
    ConflictComparison comparison,
    ConflictChoice choice,
  ) => _session.runUnlocked(
    (core, vault) => core.resolveConflict(
      vault,
      comparison.copy.id,
      comparison.copy.rev,
      comparison.item.rev,
      choice.name,
    ),
    writes: true,
  );
}
