import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/credentials/credentials_repository.dart';
import '../../../data/repositories/folder/folder_repository.dart';
import '../../../data/repositories/item/item_repository.dart';
import '../../../data/repositories/key_file/key_file_repository.dart';
import '../../../data/repositories/link/link_repository.dart';
import '../../../data/repositories/screen_protection/screen_protection_repository.dart';
import '../../../data/repositories/session/session_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/item/duplicate_result.dart';
import '../../../domain/models/item/field_kind.dart';
import '../../../domain/models/item/field_part_name.dart';
import '../../../domain/models/item/field_value.dart';
import '../../../domain/models/item/item_draft.dart';
import '../../../domain/models/item/item_field.dart';
import '../../../domain/models/item/key_encoding.dart';
import '../../../domain/models/item/vault_item.dart';
import '../../../domain/use_cases/item/item_copy_use_case.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// One saved item. Hidden values are read only while the user looks at them.
class ItemDetailsViewModel extends ChangeNotifier {
  ItemDetailsViewModel({
    required this.itemId,
    required this._itemRepository,
    required this._folderRepository,
    required this._itemCopyUseCase,
    required this._keyFileRepository,
    required this._linkRepository,
    required this._screenProtectionRepository,
    required this._sessionRepository,
    required this._autoLockRepository,
    required this._credentialsRepository,
  }) {
    load = Command0(_load);
    toggle = Command1(_toggle);
    copy = Command1(_copy);
    openLink = Command1(_openLink);
    saveFile = Command1(_saveFile);
    duplicate = Command1(_duplicate);
    delete = Command0(_delete);
    removeReadOnly = Command1(_removeReadOnly);
    _changes = [
      _itemRepository.changes.listen((_) => _reload()),
      _folderRepository.changes.listen((_) => _reload()),
    ];
    _screenProtectionRepository.addListener(_onCaptureChange);
    _sessionRepository.addListener(_onSessionChange);
    unawaited(load.execute());
  }

  /// How long wallet words stay visible.
  static const wordsVisibleFor = Duration(seconds: 60);

  static const _copiedFor = Duration(seconds: 2);

  final String itemId;
  final ItemRepository _itemRepository;
  final FolderRepository _folderRepository;
  final ItemCopyUseCase _itemCopyUseCase;
  final KeyFileRepository _keyFileRepository;
  final LinkRepository _linkRepository;
  final ScreenProtectionRepository _screenProtectionRepository;
  final SessionRepository _sessionRepository;
  final AutoLockRepository _autoLockRepository;
  final CredentialsRepository _credentialsRepository;
  late final List<StreamSubscription<void>> _changes;

  late final Command0<void> load;

  /// Shows or hides the value of a field.
  late final Command1<void, ItemField> toggle;
  late final Command1<void, ItemField> copy;

  /// Opens the link of a field in the browser.
  late final Command1<void, ItemField> openLink;

  /// Saves the key of a field as a file. False if the user cancelled.
  late final Command1<bool, ItemField> saveFile;

  /// Copies the item. The argument is the copy's name.
  late final Command1<DuplicateResult, String> duplicate;
  late final Command0<void> delete;

  /// Removes a passkey or linked app.
  late final Command1<void, ItemField> removeReadOnly;

  bool _disposed = false;

  /// Something changed while loading.
  bool _stale = false;
  VaultItem? _item;
  List<String> _folderPath = const [];
  bool _isGone = false;
  bool _isProtected = false;
  bool _isRevealing = false;

  /// The visible values of hidden fields, by field id.
  final _revealed = <String, String>{};

  /// When revealed wallet words hide again, by field id.
  final _hideAt = <String, DateTime>{};

  /// Which code of a revealed 2FA field is shown, by field id.
  final _shownPeriod = <String, int>{};
  Timer? _ticker;
  String? _copiedId;
  Timer? _copiedTimer;

  /// Null until it was read once.
  VaultItem? get item => _item;

  /// Folder names from the top. Empty at the top level.
  List<String> get folderPath => _folderPath;

  /// The item was deleted, here or on another device.
  bool get isGone => _isGone;

  /// The field that was copied a moment ago.
  bool isCopied(ItemField field) => field.id == _copiedId;

  bool isRevealed(ItemField field) => _revealed.containsKey(field.id);

  /// What the field shows, or null while it is hidden.
  String? valueOf(ItemField field) => switch (field.kind) {
    null => field.summary,
    FieldKind.passkey => field.passkeyAccount,
    FieldKind.key when field.isFile =>
      field.parts[FieldPartName.fileName]?.value ?? '',
    _ => _revealed[field.id] ?? field.mainPart?.value,
  };

  /// Whether the field holds nothing.
  bool isEmpty(ItemField field) => field.mainPart?.empty ?? false;

  bool canReveal(ItemField field) {
    final part = field.mainPart;
    return part != null &&
        part.hidden &&
        part.revealable &&
        !part.empty &&
        !field.isFile;
  }

  bool canCopy(ItemField field) {
    final part = field.mainPart;
    return part != null &&
        part.copyable &&
        !part.empty &&
        // The text form of other files is of no use.
        field.key?.encoding != KeyEncoding.base64;
  }

  /// Whether the key can be saved as the file it came from.
  bool canSaveFile(ItemField field) => field.isFile;

  /// The web page of a URL field. Null if the browser can't open it.
  Uri? linkOf(ItemField field) {
    if (field.kind != FieldKind.url) return null;
    final text = field.mainPart?.value?.trim() ?? '';
    final link = Uri.tryParse(text.contains('://') ? text : 'https://$text');
    final isWeb =
        link != null &&
        (link.isScheme('http') || link.isScheme('https')) &&
        link.host.isNotEmpty;
    return isWeb ? link : null;
  }

  /// When a passkey last signed in on this device, if that is known.
  Future<DateTime?> passkeyLastUsed(ItemField field) async =>
      switch (await _credentialsRepository.passkeyLastUsed(itemId, field.id)) {
        Ok(:final value) => value,
        Error() => null,
      };

  /// Seconds until revealed wallet words hide again. Null for other fields.
  int? hidesIn(ItemField field) {
    final time = _hideAt[field.id];
    if (time == null) return null;
    final left = time.difference(clock.now()).inMilliseconds / 1000;
    return left.ceil().clamp(0, wordsVisibleFor.inSeconds);
  }

  /// Seconds until a 2FA code changes. Null for other fields.
  int? codeChangesIn(ItemField field) {
    final period = field.totp?.period;
    return period == null ? null : period - _epochSeconds % period;
  }

  static int get _epochSeconds => clock.now().millisecondsSinceEpoch ~/ 1000;

  void _reload() {
    if (load.running) {
      _stale = true;
    } else {
      unawaited(load.execute());
    }
  }

  Future<Result<void>> _load() async {
    Result<void> result;
    do {
      _stale = false;
      result = await _read();
    } while (_stale && !_disposed);
    return result;
  }

  Future<Result<void>> _read() async {
    final result = await _itemRepository.get(itemId);
    if (_disposed) return const Result.ok(null);
    final VaultItem item;
    switch (result) {
      case Ok(:final value):
        item = value;
      case Error(error: VosskenException(error: VosskenError.notFound)):
        _setGone();
        return const Result.ok(null);
      case Error(:final error):
        return Result.error(error);
    }
    final tree = await _folderRepository.tree();
    if (_disposed || _stale) return const Result.ok(null);
    if (tree case Ok(:final value)) _folderPath = value.pathOf(item.folderId);
    if (item.rev != _item?.rev) _hideAll();
    _item = item;
    _updateTicker();
    notifyListeners();
    return const Result.ok(null);
  }

  void _setGone() {
    if (_isGone) return;
    _isGone = true;
    _hideAll();
    notifyListeners();
  }

  Future<Result<void>> _toggle(ItemField field) async {
    if (isRevealed(field)) {
      _hide(field.id);
      notifyListeners();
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
      return await _reveal(field);
    } finally {
      _isRevealing = false;
      _releaseIfHidden();
      if (!_disposed) notifyListeners();
    }
  }

  /// A [refresh] only replaces a value that is still shown.
  Future<Result<void>> _reveal(ItemField field, {bool refresh = false}) async {
    final rev = _item?.rev;
    final period = field.totp?.period;
    final shownPeriod = period == null ? null : _epochSeconds ~/ period;
    final result = period == null
        ? await _itemRepository.reveal(itemId, field.id, field.mainPartName!)
        : switch (await _itemRepository.totpCode(itemId, field.id)) {
            Ok(:final value) => Result.ok(value.code),
            Error(:final error) => Result<String>.error(error),
          };
    if (_disposed ||
        _isGone ||
        _item?.rev != rev ||
        !_sessionRepository.isUnlocked ||
        refresh && !isRevealed(field)) {
      return const Result.ok(null);
    }
    if (_screenProtectionRepository.isCaptured) return _captured;
    switch (result) {
      case Error(:final error):
        _hide(field.id);
        return Result.error(error);
      case Ok(:final value):
        _revealed[field.id] = value;
        if (shownPeriod != null) _shownPeriod[field.id] = shownPeriod;
        if (field.kind == FieldKind.walletWords) {
          _hideAt[field.id] = clock.now().add(wordsVisibleFor);
        }
        _updateTicker();
        return const Result.ok(null);
    }
  }

  static const _captured = Result<Never>.error(
    AppException(AppError.screenCaptured),
  );

  void _hide(String fieldId) {
    _revealed.remove(fieldId);
    _hideAt.remove(fieldId);
    _shownPeriod.remove(fieldId);
    _updateTicker();
    _releaseIfHidden();
  }

  void _hideAll() {
    _revealed.clear();
    _hideAt.clear();
    _shownPeriod.clear();
    _updateTicker();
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

  /// Runs only while something on the screen counts down.
  void _updateTicker() {
    final fields = _item?.fields ?? const <ItemField>[];
    final isNeeded =
        !_disposed &&
        !_isGone &&
        (_hideAt.isNotEmpty || fields.any((field) => field.totp != null));
    if (!isNeeded) {
      _ticker?.cancel();
      _ticker = null;
    } else {
      _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    }
  }

  void _tick() {
    final now = clock.now();
    for (final MapEntry(key: id, value: time) in _hideAt.entries.toList()) {
      if (!now.isBefore(time)) _hide(id);
    }
    for (final MapEntry(key: id, value: shown)
        in _shownPeriod.entries.toList()) {
      final field = _item?.field(id);
      final period = field?.totp?.period;
      if (field == null || period == null) continue;
      if (_epochSeconds ~/ period != shown) unawaited(_refreshCode(field));
    }
    notifyListeners();
  }

  Future<void> _refreshCode(ItemField field) async {
    // A failure hides the old code.
    await _reveal(field, refresh: true);
    if (!_disposed) notifyListeners();
  }

  Future<Result<void>> _copy(ItemField field) async {
    final result = field.kind == FieldKind.totp
        ? await _itemCopyUseCase.copyTotpCode(itemId, field.id)
        : await _itemCopyUseCase.copyPart(
            itemId,
            field.id,
            field.mainPartName!,
          );
    if (result is Ok<void> && !_disposed) {
      _copiedId = field.id;
      _copiedTimer?.cancel();
      _copiedTimer = Timer(_copiedFor, () {
        _copiedId = null;
        notifyListeners();
      });
      notifyListeners();
    }
    return result;
  }

  Future<Result<void>> _openLink(ItemField field) async {
    final link = linkOf(field);
    return link == null
        ? const Result.error(AppException(AppError.linkNotOpened))
        : _linkRepository.open(link);
  }

  Future<Result<bool>> _saveFile(ItemField field) async =>
      switch (await _itemRepository.reveal(
        itemId,
        field.id,
        FieldPartName.value,
      )) {
        Ok(:final value) => await _autoLockRepository.whileSystemSheet(
          () => _keyFileRepository.save(
            KeyValue(
              value: value,
              encoding: field.key?.encoding ?? KeyEncoding.text,
              fileName: field.parts[FieldPartName.fileName]?.value ?? '',
            ),
          ),
        ),
        Error(:final error) => Result.error(error),
      };

  Future<Result<DuplicateResult>> _duplicate(String name) =>
      _itemRepository.duplicate(itemId, name);

  Future<Result<void>> _delete() async {
    final item = _item;
    if (item == null) return const Result.ok(null);
    final result = await _itemRepository.delete(itemId, item.rev);
    if (result is Ok<void> && !_disposed) _setGone();
    return result;
  }

  Future<Result<void>> _removeReadOnly(ItemField field) async {
    final item = _item;
    // It can be gone already, after a change on another device.
    if (item?.field(field.id) == null) return const Result.ok(null);
    return _itemRepository.update(
      itemId,
      item!.rev,
      ItemDraft.removing(item, [field.id]),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _hideAll();
    _copiedTimer?.cancel();
    for (final subscription in _changes) {
      unawaited(subscription.cancel());
    }
    _screenProtectionRepository.removeListener(_onCaptureChange);
    _sessionRepository.removeListener(_onSessionChange);
    load.dispose();
    toggle.dispose();
    copy.dispose();
    openLink.dispose();
    saveFile.dispose();
    duplicate.dispose();
    delete.dispose();
    removeReadOnly.dispose();
    super.dispose();
  }
}
