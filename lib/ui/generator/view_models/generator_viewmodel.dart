import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/clipboard/clipboard_repository.dart';
import '../../../data/repositories/generator/generator_repository.dart';
import '../../../data/repositories/screen_protection/screen_protection_repository.dart';
import '../../../data/repositories/settings/settings_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/generator/password_options.dart';
import '../../../domain/models/password_strength/estimate_strength.dart';
import '../../../domain/models/password_strength/password_strength.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// What can be turned on or off.
enum GeneratorOption {
  lower(GeneratorMode.random),
  upper(GeneratorMode.random),
  digits(GeneratorMode.random),
  symbols(GeneratorMode.random),
  noLookAlikes(GeneratorMode.random),
  capitalize(GeneratorMode.passphrase),
  addNumber(GeneratorMode.passphrase),
  hyphens(GeneratorMode.passphrase);

  const GeneratorOption(this.mode);

  /// The mode it belongs to.
  final GeneratorMode mode;

  static List<GeneratorOption> of(GeneratorMode mode) => [
    for (final option in values)
      if (option.mode == mode) option,
  ];
}

/// Makes passwords and remembers the options for the next time.
class GeneratorViewModel extends ChangeNotifier {
  GeneratorViewModel({
    required this._generatorRepository,
    required this._settingsRepository,
    required this._clipboardRepository,
    required this._screenProtectionRepository,
  }) : _options = _settingsRepository.settings.generator {
    generate = Command0(_generate);
    copy = Command0(_copy);
    _settingsRepository.addListener(_onSettingsChange);
    _screenProtectionRepository.addListener(notifyListeners);
    unawaited(generate.execute());
  }

  static const _saveDelay = Duration(milliseconds: 500);
  static const _copiedFor = Duration(seconds: 2);

  final GeneratorRepository _generatorRepository;
  final SettingsRepository _settingsRepository;
  final ClipboardRepository _clipboardRepository;
  final ScreenProtectionRepository _screenProtectionRepository;

  /// Replaces the password with a new one.
  late final Command0<void> generate;
  late final Command0<void> copy;

  PasswordOptions _options;
  String? _password;
  PasswordStrength _strength = PasswordStrength.none;
  bool _disposed = false;

  /// The options changed while a password was made.
  bool _stale = false;

  /// Runs while changed options aren't saved yet.
  Timer? _saveTimer;
  Timer? _copiedTimer;

  bool _isOnScreen = false;
  bool _isProtected = false;
  bool _isProtecting = false;
  AppError? _protectionError;

  GeneratorMode get mode => _options.mode;

  /// Null until the first one is made.
  String? get password => _password;

  /// The password, or null while it may not be shown.
  String? get visiblePassword =>
      _isProtected && hiddenReason == null ? _password : null;

  /// Why the password may not be shown.
  AppError? get hiddenReason => _screenProtectionRepository.isCaptured
      ? AppError.screenCaptured
      : _protectionError;

  PasswordStrength get strength => _strength;

  /// The password was copied a moment ago.
  bool get isCopied => _copiedTimer != null;

  /// How many characters or words the password has, depending on [mode].
  int get size => switch (mode) {
    GeneratorMode.random => _options.length,
    GeneratorMode.passphrase => _options.words,
  };

  int get minSize => switch (mode) {
    GeneratorMode.random => PasswordOptions.minLength,
    GeneratorMode.passphrase => PasswordOptions.minWords,
  };

  int get maxSize => switch (mode) {
    GeneratorMode.random => PasswordOptions.maxLength,
    GeneratorMode.passphrase => PasswordOptions.maxWords,
  };

  bool isOn(GeneratorOption option) => switch (option) {
    GeneratorOption.lower => _options.lower,
    GeneratorOption.upper => _options.upper,
    GeneratorOption.digits => _options.digits,
    GeneratorOption.symbols => _options.symbols,
    GeneratorOption.noLookAlikes => _options.noLookAlikes,
    GeneratorOption.capitalize => _options.capitalize,
    GeneratorOption.addNumber => _options.addNumber,
    GeneratorOption.hyphens => _options.hyphens,
  };

  /// False for the last kind of character that is on.
  bool canChange(GeneratorOption option) =>
      _with(option, on: !isOn(option)).isValid;

  void setMode(GeneratorMode mode) => _change(_options.copyWith(mode: mode));

  void setSize(int size) {
    final value = size.clamp(minSize, maxSize);
    _change(switch (mode) {
      GeneratorMode.random => _options.copyWith(length: value),
      GeneratorMode.passphrase => _options.copyWith(words: value),
    });
  }

  void setOption(GeneratorOption option, {required bool on}) =>
      _change(_with(option, on: on));

  PasswordOptions _with(GeneratorOption option, {required bool on}) =>
      switch (option) {
        GeneratorOption.lower => _options.copyWith(lower: on),
        GeneratorOption.upper => _options.copyWith(upper: on),
        GeneratorOption.digits => _options.copyWith(digits: on),
        GeneratorOption.symbols => _options.copyWith(symbols: on),
        GeneratorOption.noLookAlikes => _options.copyWith(noLookAlikes: on),
        GeneratorOption.capitalize => _options.copyWith(capitalize: on),
        GeneratorOption.addNumber => _options.copyWith(addNumber: on),
        GeneratorOption.hyphens => _options.copyWith(hyphens: on),
      };

  void _change(PasswordOptions options) {
    if (options == _options || !options.isValid) return;
    // Dragging a slider changes the options many times.
    _saveTimer?.cancel();
    _saveTimer = Timer(_saveDelay, _save);
    _use(options);
  }

  void _use(PasswordOptions options) {
    _options = options;
    notifyListeners();
    if (generate.running) {
      _stale = true;
    } else {
      unawaited(generate.execute());
    }
  }

  void _save() {
    _saveTimer?.cancel();
    _saveTimer = null;
    unawaited(_settingsRepository.setGenerator(_options));
  }

  /// Follows changes made elsewhere, unless there are newer ones here.
  void _onSettingsChange() {
    final saved = _settingsRepository.settings.generator;
    if (_saveTimer == null && saved != _options) _use(saved);
  }

  Future<Result<void>> _generate() async {
    Result<String> result;
    do {
      _stale = false;
      result = await _generatorRepository.generate(_options);
      if (_disposed) return const Result.ok(null);
    } while (_stale);
    switch (result) {
      case Ok(:final value):
        _password = value;
        _strength = estimateStrength(value);
        _clearCopied();
        notifyListeners();
        return const Result.ok(null);
      case Error(:final error):
        return Result.error(error);
    }
  }

  Future<Result<void>> _copy() async {
    final password = _password;
    if (password == null) return const Result.ok(null);
    final result = await _clipboardRepository.copySensitive(
      utf8.encode(password),
    );
    if (result is Ok<void> && !_disposed && password == _password) {
      _copiedTimer?.cancel();
      _copiedTimer = Timer(_copiedFor, () {
        _clearCopied();
        notifyListeners();
      });
      notifyListeners();
    }
    return result;
  }

  void _clearCopied() {
    _copiedTimer?.cancel();
    _copiedTimer = null;
  }

  /// Tells whether the user can see the generator. The screen is only
  /// protected while they can.
  Future<void> setOnScreen(bool value) async {
    _isOnScreen = value;
    if (_isProtecting || value == _isProtected) return;
    _isProtecting = true;
    while (_isOnScreen != _isProtected) {
      if (_isProtected) {
        _isProtected = false;
        await _screenProtectionRepository.release();
        continue;
      }
      final result = await _screenProtectionRepository.protect();
      if (result case Error(:final error)) {
        _protectionError = error is AppException
            ? error.error
            : AppError.screenProtectionFailed;
        break;
      }
      _protectionError = null;
      _isProtected = true;
    }
    _isProtecting = false;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    if (_saveTimer != null) _save();
    _disposed = true;
    _password = null;
    _clearCopied();
    _settingsRepository.removeListener(_onSettingsChange);
    _screenProtectionRepository.removeListener(notifyListeners);
    unawaited(setOnScreen(false));
    generate.dispose();
    copy.dispose();
    super.dispose();
  }
}
