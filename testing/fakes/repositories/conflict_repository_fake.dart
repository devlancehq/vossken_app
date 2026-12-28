import 'dart:async';

import 'package:vossken_app/data/repositories/conflict/conflict_repository.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/conflict/conflict_choice.dart';
import 'package:vossken_app/domain/models/conflict/conflict_comparison.dart';
import 'package:vossken_app/domain/models/conflict/item_conflict.dart';
import 'package:vossken_app/domain/models/item/item_summary.dart';
import 'package:vossken_app/domain/models/item/vault_item.dart';
import 'package:vossken_app/utils/result.dart';

/// Conflicts in memory. Put them in with [seed].
class ConflictRepositoryFake implements ConflictRepository {
  ConflictRepositoryFake({List<String>? log}) : log = log ?? [];

  final List<String> log;

  /// The next call with this name fails with the error, once.
  final failNext = <String, Exception>{};

  /// The choices that were carried out, by copy ID.
  final choices = <String, ConflictChoice>{};
  final _changes = StreamController<void>.broadcast(sync: true);
  final _conflicts = <String, ConflictComparison>{};

  static const _notFound = VosskenException(VosskenError.notFound, 'Test');
  static const _conflict = VosskenException(VosskenError.conflict, 'Test');

  /// Adds or replaces [conflicts], as if a sync had found them.
  void seed(List<ConflictComparison> conflicts) {
    for (final conflict in conflicts) {
      _conflicts[conflict.copy.id] = conflict;
    }
    _changes.add(null);
  }

  /// As if it was settled on another device.
  void remove(String copyId) {
    _conflicts.remove(copyId);
    _changes.add(null);
  }

  @override
  Stream<void> get changes => _changes.stream;

  static ItemSummary _summary(VaultItem item) => ItemSummary(
    id: item.id,
    name: item.name,
    subtitle: '',
    unsupported: item.unsupported,
    rev: item.rev,
    icon: item.icon,
  );

  @override
  Future<Result<List<ItemConflict>>> list() async {
    log.add('listConflicts');
    final error = failNext.remove('listConflicts');
    if (error != null) return Result.error(error);
    return Result.ok([
      for (final conflict in _conflicts.values)
        ItemConflict(
          item: _summary(conflict.item),
          copy: _summary(conflict.copy),
          itemOrigin: conflict.itemOrigin,
          copyOrigin: conflict.copyOrigin,
        ),
    ]);
  }

  @override
  Future<Result<ConflictComparison>> compare(String copyId) async {
    log.add('getConflict');
    final error = failNext.remove('getConflict');
    if (error != null) return Result.error(error);
    final conflict = _conflicts[copyId];
    return conflict == null
        ? const Result.error(_notFound)
        : Result.ok(conflict);
  }

  @override
  Future<Result<void>> resolve(
    ConflictComparison comparison,
    ConflictChoice choice,
  ) async {
    log.add('resolveConflict');
    final error = failNext.remove('resolveConflict');
    if (error != null) return Result.error(error);
    final id = comparison.copy.id;
    final stored = _conflicts[id];
    if (stored == null) return const Result.error(_notFound);
    if (stored.item.rev != comparison.item.rev ||
        stored.copy.rev != comparison.copy.rev) {
      return const Result.error(_conflict);
    }
    choices[id] = choice;
    remove(id);
    return const Result.ok(null);
  }
}
