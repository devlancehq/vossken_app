import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/clipboard/clipboard_repository.dart';
import '../../../data/repositories/item/item_repository.dart';
import '../../../data/repositories/key_file/key_file_repository.dart';
import '../../../data/repositories/wallet_word_list/wallet_word_list_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/item/field_draft.dart';
import '../../../domain/models/item/field_kind.dart';
import '../../../domain/models/item/field_value.dart';
import '../../../domain/models/item/key_encoding.dart';
import '../../../domain/models/password_strength/estimate_strength.dart';
import '../../../domain/models/password_strength/password_strength.dart';
import '../../../domain/use_cases/scan/scan_qr_use_case.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import 'totp_setup_viewmodel.dart';
import 'wallet_words_viewmodel.dart';

/// One field while it is added or edited.
class FieldEditViewModel extends ChangeNotifier {
  FieldEditViewModel({
    required this._autoLockRepository,
    required this._keyFileRepository,
    required ClipboardRepository clipboardRepository,
    required WalletWordListRepository wordListRepository,
    required ItemRepository itemRepository,
    required ScanQrUseCase scanQrUseCase,
    required this.kind,
    required this.defaultLabel,
    this._initial,
  }) : assert(!kind.isReadOnly),
       _label = _initial?.label ?? defaultLabel,
       _value = _textOf(_initial),
       _file = _fileOf(_initial),
       _hidden = _initial?.hidden ?? false {
    if (kind == FieldKind.password) _strength = estimateStrength(_value);
    pickFile = Command0(_pickFile);
    words = kind == FieldKind.walletWords
        ? (WalletWordsViewModel(
            clipboardRepository: clipboardRepository,
            wordListRepository: wordListRepository,
            initial: _value,
          )..addListener(_onWordsChanged))
        : null;
    totp = kind == FieldKind.totp
        ? (TotpSetupViewModel(
            itemRepository: itemRepository,
            scanQrUseCase: scanQrUseCase,
            clipboardRepository: clipboardRepository,
            initial: _initial?.value,
          )..addListener(notifyListeners))
        : null;
  }

  final AutoLockRepository _autoLockRepository;
  final KeyFileRepository _keyFileRepository;
  final FieldKind kind;

  /// The label of a field whose name is left empty.
  final String defaultLabel;

  /// Null for a new field.
  final FieldDraft? _initial;

  /// Takes a key from a file.
  late final Command0<void> pickFile;

  /// Only for wallet words.
  late final WalletWordsViewModel? words;

  /// Only for 2FA codes.
  late final TotpSetupViewModel? totp;

  bool _disposed = false;
  String _label;
  String _value;
  KeyValue? _file;
  AppError? _fileError;
  bool _hidden;
  bool _obscured = true;
  PasswordStrength _strength = PasswordStrength.none;

  bool get isNew => _initial == null;
  String get label => _label;
  String get value => totp?.key ?? _value;

  /// The file a key is from. Null if the key is typed or pasted.
  KeyValue? get file => _file;

  /// Why the last file wasn't taken, or why a typed key can't be saved.
  AppError? get keyError =>
      _fileError ?? (_isKeyTooLong ? AppError.fileTooLarge : null);

  /// Whether the user wants the value hidden. Only for kinds that aren't
  /// always hidden.
  bool get hidden => _hidden;

  /// Whether the form shows dots instead of the value.
  bool get obscured => _obscured;

  /// Only for passwords.
  PasswordStrength get strength => _strength;

  bool get _isKeyTooLong =>
      kind == FieldKind.key &&
      _file == null &&
      utf8.encode(_value).length > maxKeyBytes;

  bool get canSubmit {
    if (words case final words?) return words.isComplete;
    if (totp case final totp?) return totp.isComplete;
    if (_file != null) return true;
    return _value.trim().isNotEmpty && !_isKeyTooLong;
  }

  FieldDraft get draft => FieldDraft(
    kind: kind,
    id: _initial?.id,
    label: _label.trim().isEmpty ? defaultLabel : _label.trim(),
    value:
        totp?.value ??
        _file ??
        (kind == FieldKind.key
            ? FieldValue.key(value: _value)
            : FieldValue.text(words?.value ?? _value)),
    hidden: _hidden,
  );

  void setLabel(String value) {
    _label = value;
    _changed();
  }

  void setValue(String value) {
    if (totp case final totp?) {
      _autoLockRepository.activity();
      return totp.setKey(value);
    }
    _value = value;
    _fileError = null;
    if (kind == FieldKind.password) _strength = estimateStrength(value);
    _changed();
  }

  void setHidden(bool value) {
    _hidden = value;
    _changed();
  }

  void toggleObscured() {
    _obscured = !_obscured;
    _changed();
  }

  /// Goes back to a typed key.
  void removeFile() {
    _file = null;
    _fileError = null;
    _changed();
  }

  void _onWordsChanged() => _changed();

  void _changed() {
    // An on-screen keyboard sends no key events.
    _autoLockRepository.activity();
    notifyListeners();
  }

  Future<Result<void>> _pickFile() async {
    final result = await _autoLockRepository.whileSystemSheet(
      _keyFileRepository.pick,
    );
    if (_disposed) return const Result.ok(null);
    switch (result) {
      case Ok(value: null):
        break;
      case Ok(:final value?):
        _file = value;
        _value = '';
        _fileError = null;
      case Error(:final error):
        _fileError = error is AppException ? error.error : AppError.fileFailed;
    }
    _changed();
    return const Result.ok(null);
  }

  static bool _isFile(KeyValue key) =>
      key.fileName.isNotEmpty || key.encoding == KeyEncoding.base64;

  static KeyValue? _fileOf(FieldDraft? draft) => switch (draft?.value) {
    final KeyValue key when _isFile(key) => key,
    _ => null,
  };

  static String _textOf(FieldDraft? draft) => switch (draft?.value) {
    TextValue(:final text) => text,
    final KeyValue key when !_isFile(key) => key.value,
    _ => '',
  };

  @override
  void dispose() {
    _disposed = true;
    pickFile.dispose();
    words?.dispose();
    totp?.dispose();
    super.dispose();
  }
}
