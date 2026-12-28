import '../../../domain/models/conflict/conflict_choice.dart';
import '../../../domain/models/conflict/conflict_comparison.dart';
import '../../../domain/models/conflict/item_conflict.dart';
import '../../../utils/result.dart';

/// Items that were changed in two places. The version that didn't win is kept
/// as a conflict copy.
abstract class ConflictRepository {
  /// Fires when items or folders changed, so open lists reload.
  Stream<void> get changes;

  /// By the item's name.
  Future<Result<List<ItemConflict>>> list();

  /// Both versions of the conflict with this copy, without hidden values.
  Future<Result<ConflictComparison>> compare(String copyId);

  /// Keeps what the user chose. If one of the versions has changed since
  /// [comparison], it fails with a conflict and nothing is written.
  Future<Result<void>> resolve(
    ConflictComparison comparison,
    ConflictChoice choice,
  );
}
