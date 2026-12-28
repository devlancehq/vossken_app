import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/conflict/conflict_repository.dart';
import '../../../domain/models/conflict/conflict_choice.dart';
import '../../../domain/models/conflict/item_conflict.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// What the user decided about an item.
typedef ConflictOutcome = ({String name, ConflictChoice choice});

/// The conflict copies to check, and the ones that were checked meanwhile.
class ConflictsViewModel extends ChangeNotifier {
  ConflictsViewModel({required this._conflictRepository}) {
    load = Command0(_load);
    _changes = _conflictRepository.changes.listen((_) => _reload());
    unawaited(load.execute());
  }

  final ConflictRepository _conflictRepository;
  late final StreamSubscription<void> _changes;

  /// A failure shows up in [problem].
  late final Command0<void> load;

  bool _disposed = false;

  /// Something changed while loading.
  bool _stale = false;
  List<ItemConflict>? _conflicts;
  Exception? _problem;
  final _outcomes = <ConflictOutcome>[];

  /// Null until they are loaded.
  List<ItemConflict>? get conflicts => _conflicts;

  /// Why the list couldn't be loaded.
  Exception? get problem => _problem;

  /// In the order they were decided.
  List<ConflictOutcome> get outcomes => List.unmodifiable(_outcomes);

  void addOutcome(ConflictOutcome outcome) {
    _outcomes.add(outcome);
    notifyListeners();
  }

  void _reload() {
    if (load.running) {
      _stale = true;
    } else {
      unawaited(load.execute());
    }
  }

  Future<Result<void>> _load() async {
    do {
      _stale = false;
      final result = await _conflictRepository.list();
      if (_disposed) return const Result.ok(null);
      if (_stale) continue;
      switch (result) {
        case Ok(:final value):
          _conflicts = value;
          _problem = null;
        case Error(:final error):
          _problem = error;
      }
      notifyListeners();
    } while (_stale);
    return const Result.ok(null);
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_changes.cancel());
    load.dispose();
    super.dispose();
  }
}
