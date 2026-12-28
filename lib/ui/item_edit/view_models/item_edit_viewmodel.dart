import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/credentials/credentials_repository.dart';
import '../../../data/repositories/folder/folder_repository.dart';
import '../../../data/repositories/item/item_repository.dart';
import '../../../data/repositories/screen_protection/screen_protection_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/item/field_draft.dart';
import '../../../domain/models/item/field_kind.dart';
import '../../../domain/models/item/field_part_name.dart';
import '../../../domain/models/item/field_value.dart';
import '../../../domain/models/item/item_draft.dart';
import '../../../domain/models/item/item_field.dart';
import '../../../domain/models/item/item_icon.dart';
import '../../../domain/models/item/key_encoding.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// A field of the form. The key stays the same when the field is edited or
/// moved. The word count is only for saved wallet words.
typedef EditedField = ({int key, FieldDraft draft, int? wordCount});

/// A new item, or the changes to a saved one.
///
/// Hidden values of a saved item stay in the vault. Only [openField] reads
/// one, and saving keeps those that didn't change.
class ItemEditViewModel extends ChangeNotifier {
  ItemEditViewModel({
    required this._itemRepository,
    required this._folderRepository,
    required this._autoLockRepository,
    required this._screenProtectionRepository,
    required this._credentialsRepository,
    this.itemId,
    this._folderId,
  }) : assert(itemId == null || _folderId == null) {
    load = Command0(_load);
    save = Command0(_save);
    _screenProtectionRepository.addListener(_onCaptureChange);
    unawaited(isNew ? _loadFolderPath() : load.execute());
    unawaited(_credentialsRepository.refresh());
  }

  final ItemRepository _itemRepository;
  final FolderRepository _folderRepository;
  final AutoLockRepository _autoLockRepository;
  final ScreenProtectionRepository _screenProtectionRepository;
  final CredentialsRepository _credentialsRepository;

  /// Null for a new item.
  final String? itemId;

  /// Reads the saved item. Not for a new one.
  late final Command0<void> load;

  /// Returns the item's id.
  late final Command0<String> save;

  bool _disposed = false;
  String? _folderId;
  String? _rev;
  String _name = '';
  String _savedName = '';
  List<FieldDraft> _savedFields = const [];
  EditedField? _opened;
  bool _isProtected = false;
  List<String> _folderPath = const [];
  final _fields = <EditedField>[];
  final _readOnlyFields = <ItemField>[];
  final _removedReadOnly = <String>[];
  int _nextKey = 0;

  bool get isNew => itemId == null;

  /// The system's version if it is too old for passkeys.
  String? get systemWithoutPasskeys {
    final status = _credentialsRepository.status;
    return status.passkeysSupported ? null : status.outdatedSystem;
  }

  /// Whether the form can be shown.
  bool get isLoaded => isNew || _rev != null;

  /// Where the item is saved. Null is the top level.
  String? get folderId => _folderId;

  /// Folder names from the top. Empty at the top level.
  List<String> get folderPath => _folderPath;

  /// In display order.
  late final List<EditedField> fields = UnmodifiableListView(_fields);

  /// The saved passkeys and linked apps. They can only be removed.
  late final List<ItemField> readOnlyFields = UnmodifiableListView(
    _readOnlyFields,
  );

  String get name => _name;

  /// The icon the item will have in lists.
  ItemIcon get icon => ItemIcon.forKinds([
    for (final field in _fields) field.draft.kind,
    for (final field in _readOnlyFields) ?field.kind,
  ]);

  List<FieldDraft> get _drafts => [for (final field in _fields) field.draft];

  bool get hasChanges =>
      _name.trim() != _savedName.trim() ||
      _removedReadOnly.isNotEmpty ||
      !listEquals(_drafts, _savedFields);

  bool get canSave => isLoaded && _name.trim().isNotEmpty && !save.running;

  /// Whether the open field shows a saved secret while the screen is recorded.
  bool get mustCloseField =>
      _isProtected && _screenProtectionRepository.isCaptured;

  /// Whether the field's value can be changed here.
  bool canEdit(EditedField field) =>
      !field.draft.kind.isReadOnly &&
      (field.draft.kind.isString || field.draft.value is! KeepValue);

  void setName(String value) {
    _name = value;
    _changed();
  }

  void addField(FieldDraft draft) {
    _fields.add((key: _nextKey++, draft: draft, wordCount: null));
    _changed();
  }

  /// The field with its value, to edit it. End with [closeField].
  Future<Result<FieldDraft>> openField(EditedField field) async {
    final draft = field.draft;
    if (!_isKept(draft.value)) return Result.ok(draft);
    if (_screenProtectionRepository.isCaptured) return _captured;
    if (await _screenProtectionRepository.protect() case Error(:final error)) {
      return Result.error(error);
    }
    _isProtected = true;
    final result = await _itemRepository.reveal(
      itemId!,
      draft.id!,
      _secretPart(draft.value),
    );
    if (_disposed || result is Error<String>) closeField();
    switch (result) {
      case Error(:final error):
        return Result.error(error);
      case Ok(:final value):
        final opened = draft.copyWith(
          value: switch (draft.value) {
            KeyValue(:final encoding, :final fileName) => FieldValue.key(
              value: value,
              encoding: encoding,
              fileName: fileName,
            ),
            final TotpValue totp => totp.copyWith(
              secret: value,
              keepParts: totp.keepParts.difference({FieldPartName.secret}),
            ),
            _ => FieldValue.text(value),
          },
        );
        if (!_disposed) {
          _opened = (key: field.key, draft: opened, wordCount: null);
        }
        return Result.ok(opened);
    }
  }

  /// Forgets the value that [openField] read.
  void closeField() {
    _opened = null;
    if (!_isProtected) return;
    _isProtected = false;
    unawaited(_screenProtectionRepository.release());
  }

  void updateField(int key, FieldDraft draft) {
    final index = _indexOf(key);
    if (index < 0) return;
    final field = _fields[index];
    // A secret that didn't change stays in the vault.
    final isKept =
        _opened?.key == key &&
        _opened?.draft.value == draft.value &&
        (draft.kind.isAlwaysHidden || draft.hidden);
    _fields[index] = (
      key: key,
      draft: isKept ? draft.copyWith(value: field.draft.value) : draft,
      wordCount: field.wordCount,
    );
    _changed();
  }

  void removeField(int key) {
    _fields.removeWhere((f) => f.key == key);
    _changed();
  }

  void removeReadOnly(String id) {
    _readOnlyFields.removeWhere((field) => field.id == id);
    _removedReadOnly.add(id);
    _changed();
  }

  /// Puts the field at [from] where [to] is once the field is taken out.
  void moveField(int from, int to) {
    _fields.insert(to, _fields.removeAt(from));
    _changed();
  }

  static const _captured = Result<Never>.error(
    AppException(AppError.screenCaptured),
  );

  static bool _isKept(FieldValue value) => switch (value) {
    KeepValue() => true,
    KeyValue(:final keepParts) ||
    TotpValue(:final keepParts) => keepParts.contains(_secretPart(value)),
    _ => false,
  };

  static FieldPartName _secretPart(FieldValue value) =>
      value is TotpValue ? FieldPartName.secret : FieldPartName.value;

  void _onCaptureChange() {
    if (mustCloseField) notifyListeners();
  }

  int _indexOf(int key) => _fields.indexWhere((f) => f.key == key);

  void _changed() {
    // An on-screen keyboard sends no key events.
    _autoLockRepository.activity();
    notifyListeners();
  }

  Future<Result<void>> _load() async {
    final result = await _itemRepository.get(itemId!);
    if (_disposed) return const Result.ok(null);
    switch (result) {
      case Error(:final error):
        return Result.error(error);
      case Ok(value: final item):
        _rev = item.rev;
        _folderId = item.folderId;
        _name = _savedName = item.name;
        for (final field in item.fields) {
          if (field.kind?.isReadOnly ?? false) _readOnlyFields.add(field);
          // Saving leaves read-only fields where they are.
          if (field.readOnly || field.unknown) continue;
          if (_draftOf(field) case final draft?) {
            _fields.add((
              key: _nextKey++,
              draft: draft,
              wordCount: field.wordCount,
            ));
          }
        }
        _savedFields = _drafts;
        notifyListeners();
        await _loadFolderPath();
        return const Result.ok(null);
    }
  }

  static FieldDraft? _draftOf(ItemField field) {
    final kind = field.kind;
    if (kind == null) return null;
    final value = field.parts[FieldPartName.value]?.value;
    return FieldDraft(
      id: field.id,
      kind: kind,
      label: field.label,
      hidden: kind.hasHiddenSwitch && field.hidden,
      value: switch (kind) {
        FieldKind.key => FieldValue.key(
          encoding: field.key?.encoding ?? KeyEncoding.text,
          fileName: field.parts[FieldPartName.fileName]?.value ?? '',
          keepParts: const {FieldPartName.value},
        ),
        FieldKind.totp when field.totp != null => FieldValue.totp(
          algorithm: field.totp!.algorithm,
          digits: field.totp!.digits,
          period: field.totp!.period,
          keepParts: const {
            FieldPartName.secret,
            FieldPartName.issuer,
            FieldPartName.account,
          },
        ),
        _ when kind.isString && value != null => FieldValue.text(value),
        _ => const FieldValue.keep(),
      },
    );
  }

  Future<void> _loadFolderPath() async {
    if (folderId == null) return;
    final result = await _folderRepository.tree();
    if (_disposed) return;
    if (result case Ok(:final value)) {
      _folderPath = value.pathOf(folderId);
      notifyListeners();
    }
  }

  Future<Result<String>> _save() async {
    final draft = ItemDraft(
      name: _name.trim(),
      folderId: folderId,
      fields: _drafts,
      removeReadOnly: _removedReadOnly,
    );
    final id = itemId;
    if (id == null) return _itemRepository.add(draft);
    if (!hasChanges) return Result.ok(id);
    return switch (await _itemRepository.update(id, _rev!, draft)) {
      Ok() => Result.ok(id),
      Error(:final error) => Result.error(error),
    };
  }

  @override
  void dispose() {
    _disposed = true;
    closeField();
    _screenProtectionRepository.removeListener(_onCaptureChange);
    load.dispose();
    save.dispose();
    super.dispose();
  }
}
