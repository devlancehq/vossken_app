import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/conflict/conflict_repository.dart';
import '../../../data/repositories/folder/folder_repository.dart';
import '../../../data/repositories/item/item_repository.dart';
import '../../../data/repositories/screen_protection/screen_protection_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/conflict/conflict_choice.dart';
import '../../../domain/models/conflict/conflict_comparison.dart';
import '../../../domain/models/item/field_kind.dart';
import '../../../domain/models/item/item_field.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// The hidden value of a field in both versions. Null where it is missing.
typedef RevealedPair = ({String? inItem, String? inCopy});

/// Both versions of an item, and the choice of what to keep. Hidden values
/// are read only while the user looks at them.
class ConflictViewModel extends ChangeNotifier {
  ConflictViewModel({
    required this.copyId,
    required this._conflictRepository,
    required this._itemRepository,
    required this._folderRepository,
    required this._screenProtectionRepository,
    required this._sessionRepository,
  }) {
    load = Command0(_load);
    toggle = Command1(_toggle);
    keep = Command0(_keep);
    _changes = _conflictRepository.changes.listen((_) => _reload());
    _screenProtectionRepository.addListener(_onCaptureChange);
    _sessionRepository.addListener(_onSessionChange);
    unawaited(load.execute());
  }

  /// How long wallet words stay visible.
  static const wordsVisibleFor = Duration(seconds: 60);

  final String copyId;
  final ConflictRepository _conflictRepository;
  final ItemRepository _itemRepository;
  final FolderRepository _folderRepository;
  final ScreenProtectionRepository _screenProtectionRepository;
  final SessionRepository _sessionRepository;
  late final StreamSubscription<void> _changes;

  /// A failure shows up in [problem].
  late final Command0<void> load;

  /// Shows or hides the values of a field in both versions.
  late final Command1<void, FieldComparison> toggle;

  /// Carries out the [choice]. Returns what was done.
  late final Command0<ConflictChoice> keep;

  bool _disposed = false;

  /// Something changed while loading.
  bool _stale = false;
  ConflictComparison? _comparison;
  Exception? _problem;
  bool _isGone = false;

  /// From when a choice is carried out, which ends the conflict.
  bool _isSettling = false;
  List<String> _itemPath = const [];
  List<String> _copyPath = const [];
  ConflictChoice _choice = ConflictChoice.current;
  bool _isProtected = false;
  bool _isRevealing = false;
  final _revealed = <String, RevealedPair>{};
  final _wordTimers = <String, Timer>{};

  /// Null until it is loaded.
  ConflictComparison? get comparison => _comparison;

  /// Why it couldn't be loaded.
  Exception? get problem => _problem;

  /// The conflict was settled elsewhere, or one of the versions was deleted.
  bool get isGone => _isGone;

  /// Folder names from the top. Empty at the top level.
  List<String> get itemPath => _itemPath;
  List<String> get copyPath => _copyPath;

  ConflictChoice get choice => _choice;

  void setChoice(ConflictChoice value) {
    if (value == _choice || keep.running) return;
    _choice = value;
    notifyListeners();
  }

  /// Whether both values can be shown to compare them.
  bool canReveal(FieldComparison field) =>
      !field.same && (_canReveal(field.inItem) || _canReveal(field.inCopy));

  static bool _canReveal(ItemField? field) {
    final part = field?.mainPart;
    return part != null &&
        part.hidden &&
        part.revealable &&
        !part.empty &&
        // Its codes say nothing about the difference.
        field!.kind != FieldKind.totp &&
        !field.isFile;
  }

  /// Null while the values are hidden.
  RevealedPair? revealed(FieldComparison field) => _revealed[_key(field)];

  static String _key(FieldComparison field) =>
      '${field.inItem?.id}/${field.inCopy?.id}';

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
      await _read();
    } while (_stale && !_disposed);
    return const Result.ok(null);
  }

  Future<void> _read() async {
    final result = await _conflictRepository.compare(copyId);
    if (_disposed || _isGone) return;
    switch (result) {
      case Ok(:final value):
        final tree = await _folderRepository.tree();
        if (_disposed || _stale) return;
        if (tree case Ok(value: final folders)) {
          _itemPath = folders.pathOf(value.item.folderId);
          _copyPath = folders.pathOf(value.copy.folderId);
        }
        final old = _comparison;
        if (value.item.rev != old?.item.rev ||
            value.copy.rev != old?.copy.rev) {
          _hideAll();
        }
        _comparison = value;
        _problem = null;
      case Error(error: VosskenException(error: VosskenError.notFound)):
        if (_isSettling) return;
        _isGone = true;
        _hideAll();
      case Error(:final error):
        _problem = error;
    }
    notifyListeners();
  }

  Future<Result<ConflictChoice>> _keep() async {
    final comparison = _comparison;
    if (comparison == null) {
      return const Result.error(
        VosskenException(VosskenError.notFound, 'Not loaded'),
      );
    }
    final choice = _choice;
    _isSettling = true;
    final result = await _conflictRepository.resolve(comparison, choice);
    if (result case Error(:final error)) {
      _isSettling = false;
      if (!_disposed) _reload();
      return Result.error(error);
    }
    _hideAll();
    return Result.ok(choice);
  }

  Future<Result<void>> _toggle(FieldComparison field) async {
    final key = _key(field);
    if (_revealed.containsKey(key)) {
      _hide(key);
      return const Result.ok(null);
    }
    if (_screenProtectionRepository.isCaptured) return _captured;
    _isRevealing = true;
    try {
      if (!_isProtected) {
        final protected = await _screenProtectionRepository.protect();
        if (protected is Error<void>) return protected;
        _isProtected = true;
      }
      return await _reveal(key, field);
    } finally {
      _isRevealing = false;
      _releaseIfHidden();
      if (!_disposed) notifyListeners();
    }
  }

  Future<Result<void>> _reveal(String key, FieldComparison field) async {
    final comparison = _comparison;
    if (comparison == null) return const Result.ok(null);
    final inItem = await _valueOf(comparison.item.id, field.inItem);
    if (inItem case Error(:final error)) return Result.error(error);
    final inCopy = await _valueOf(comparison.copy.id, field.inCopy);
    if (inCopy case Error(:final error)) return Result.error(error);
    if (_disposed ||
        _isGone ||
        _comparison?.item.rev != comparison.item.rev ||
        _comparison?.copy.rev != comparison.copy.rev ||
        !_sessionRepository.isUnlocked) {
      return const Result.ok(null);
    }
    if (_screenProtectionRepository.isCaptured) return _captured;
    _revealed[key] = (
      inItem: (inItem as Ok<String?>).value,
      inCopy: (inCopy as Ok<String?>).value,
    );
    if (field.field.kind == FieldKind.walletWords) {
      _wordTimers[key] = Timer(wordsVisibleFor, () => _hide(key));
    }
    return const Result.ok(null);
  }

  Future<Result<String?>> _valueOf(String itemId, ItemField? field) async =>
      _canReveal(field)
      ? await _itemRepository.reveal(itemId, field!.id, field.mainPartName!)
      : Result.ok(field?.mainPart?.value);

  static const _captured = Result<Never>.error(
    AppException(AppError.screenCaptured),
  );

  void _hide(String key) {
    _wordTimers.remove(key)?.cancel();
    _revealed.remove(key);
    _releaseIfHidden();
    notifyListeners();
  }

  void _hideAll() {
    for (final timer in _wordTimers.values) {
      timer.cancel();
    }
    _wordTimers.clear();
    _revealed.clear();
    _releaseIfHidden();
  }

  /// The screen is only protected while it shows something hidden.
  void _releaseIfHidden() {
    if (!_isProtected || _isRevealing || _revealed.isNotEmpty) return;
    _isProtected = false;
    unawaited(_screenProtectionRepository.release());
  }

  void _onCaptureChange() {
    if (!_screenProtectionRepository.isCaptured || _revealed.isEmpty) return;
    _hideAll();
    notifyListeners();
  }

  void _onSessionChange() {
    if (_sessionRepository.isUnlocked) return;
    _hideAll();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _hideAll();
    unawaited(_changes.cancel());
    _screenProtectionRepository.removeListener(_onCaptureChange);
    _sessionRepository.removeListener(_onSessionChange);
    load.dispose();
    toggle.dispose();
    keep.dispose();
    super.dispose();
  }
}
