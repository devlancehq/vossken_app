import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

import '../../../data/repositories/clipboard/clipboard_repository.dart';
import '../../../data/repositories/item/item_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/item/field_value.dart';
import '../../../domain/models/scan/scan_prompt.dart';
import '../../../domain/use_cases/scan/scan_qr_use_case.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// The setup key of a 2FA field while it is scanned, pasted or typed, with the
/// code it makes now.
class TotpSetupViewModel extends ChangeNotifier {
  TotpSetupViewModel({
    required this._itemRepository,
    required this._scanQrUseCase,
    required this._clipboardRepository,
    FieldValue? initial,
  }) : _settings = initial is TotpValue ? initial : const TotpValue(),
       _key = switch (initial) {
         TotpValue(:final secret) => secret,
         OtpAuthValue(:final uri) => uri,
         _ => '',
       } {
    scan = Command1((prompt) => _scan(() => _scanQrUseCase.scanTotp(prompt)));
    scanScreen = Command0(() => _scan(_scanQrUseCase.scanTotpOnScreen));
    scanImage = Command0(() => _scan(_scanQrUseCase.scanTotpInImage));
    copyCode = Command0(_copyCode);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    unawaited(_check());
  }

  /// How long a key can be wrong before the form says so. It is wrong most of
  /// the time while it is typed.
  static const patience = Duration(seconds: 1);
  static const _copiedFor = Duration(seconds: 2);

  final ItemRepository _itemRepository;
  final ScanQrUseCase _scanQrUseCase;
  final ClipboardRepository _clipboardRepository;

  /// The settings of the saved key. A link brings its own.
  final TotpValue _settings;

  /// Scans with the camera. A scanned code replaces the key.
  late final Command1<void, ScanPrompt> scan;

  /// Scans a window or a screen the user picks.
  late final Command0<void> scanScreen;

  /// Scans an image file the user picks.
  late final Command0<void> scanImage;
  late final Command0<void> copyCode;

  late final Timer _ticker;
  Timer? _patienceTimer;
  Timer? _copiedTimer;
  bool _disposed = false;
  String _key;
  int _checkId = 0;
  bool _isChecked = false;
  bool _showsWrongKey = false;
  String? _code;
  int _codeEnds = 0;
  AppError? _scanError;
  bool _codeObscured = true;

  /// What was scanned or typed: the setup key, or a link that holds it.
  String get key => _key;

  /// What is saved.
  FieldValue get value {
    final key = _key.trim();
    return key.toLowerCase().startsWith('otpauth:')
        ? FieldValue.otpAuth(key)
        : _settings.copyWith(secret: key);
  }

  /// The code the key makes now. Null while the key is empty or wrong.
  String? get code => _code;

  /// Seconds until the code changes.
  int get codeChangesIn => (_codeEnds - _epochSeconds).clamp(0, period);

  /// How long each code is valid, in seconds.
  int get period => switch (value) {
    final OtpAuthValue link => link.period,
    _ => _settings.period,
  };

  bool get codeObscured => _codeObscured;
  bool get isCodeCopied => _copiedTimer?.isActive ?? false;

  /// Whether the key makes codes.
  bool get isComplete => _isChecked && _code != null;

  /// Whether to tell the user that the key is wrong.
  bool get showsWrongKey =>
      _showsWrongKey && _isChecked && _code == null && _key.trim().isNotEmpty;

  /// Why the last scan brought no key.
  AppError? get scanError => _scanError;

  static int get _epochSeconds => clock.now().millisecondsSinceEpoch ~/ 1000;

  void setKey(String key) {
    if (key == _key) return;
    _key = key;
    _scanError = null;
    _isChecked = false;
    _showsWrongKey = false;
    _patienceTimer?.cancel();
    _patienceTimer = Timer(patience, showWrongKey);
    notifyListeners();
    unawaited(_check());
  }

  /// Tells the user at once if the key is wrong.
  void showWrongKey() {
    _showsWrongKey = true;
    notifyListeners();
  }

  void toggleCodeObscured() {
    _codeObscured = !_codeObscured;
    notifyListeners();
  }

  Future<void> _check() async {
    final id = ++_checkId;
    String? code;
    var remaining = 0;
    if (_key.trim().isNotEmpty) {
      final input = switch (value) {
        OtpAuthValue(:final uri) => uri,
        final TotpValue totp => totp.link,
        _ => '',
      };
      final result = await _itemRepository.totpPreview(utf8.encode(input));
      // The key changed in the meantime.
      if (_disposed || id != _checkId) return;
      if (result case Ok(:final value)) {
        code = value.code;
        remaining = value.remaining;
      }
    }
    _code = code;
    _codeEnds = _epochSeconds + remaining;
    _isChecked = true;
    notifyListeners();
  }

  void _tick() {
    if (_code == null) return;
    if (_epochSeconds >= _codeEnds) {
      unawaited(_check());
    } else {
      notifyListeners();
    }
  }

  Future<Result<void>> _scan(Future<Result<String?>> Function() scan) async {
    _scanError = null;
    notifyListeners();
    final result = await scan();
    if (_disposed) return const Result.ok(null);
    switch (result) {
      case Ok(value: null):
        break;
      case Ok(:final value?):
        setKey(value);
      case Error(:final error):
        _scanError = error is AppException ? error.error : AppError.scanFailed;
        notifyListeners();
    }
    return const Result.ok(null);
  }

  Future<Result<void>> _copyCode() async {
    final code = _code;
    if (code == null) return const Result.ok(null);
    final result = await _clipboardRepository.copySensitive(utf8.encode(code));
    if (result is Ok<void> && !_disposed) {
      _copiedTimer?.cancel();
      _copiedTimer = Timer(_copiedFor, notifyListeners);
      notifyListeners();
    }
    return result;
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker.cancel();
    _patienceTimer?.cancel();
    _copiedTimer?.cancel();
    scan.dispose();
    scanScreen.dispose();
    scanImage.dispose();
    copyCode.dispose();
    super.dispose();
  }
}
