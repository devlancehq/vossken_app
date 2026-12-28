import 'package:freezed_annotation/freezed_annotation.dart';

part 'password_options.freezed.dart';

enum GeneratorMode { random, passphrase }

/// What the generator makes. The values of the mode that isn't used are kept,
/// so switching back restores them.
@freezed
abstract class PasswordOptions with _$PasswordOptions {
  const factory PasswordOptions({
    @Default(GeneratorMode.random) GeneratorMode mode,
    @Default(20) int length,
    @Default(true) bool lower,
    @Default(true) bool upper,
    @Default(true) bool digits,
    @Default(true) bool symbols,
    @Default(false) bool noLookAlikes,
    @Default(5) int words,
    @Default(true) bool capitalize,
    @Default(true) bool addNumber,
    @Default(true) bool hyphens,
  }) = _PasswordOptions;

  const PasswordOptions._();

  static const minLength = 8;
  static const maxLength = 64;
  static const minWords = 3;
  static const maxWords = 10;

  /// The passphrase suggested for a master password.
  static const suggestion = PasswordOptions(mode: GeneratorMode.passphrase);

  bool get hasCharacterSet => lower || upper || digits || symbols;

  /// Whether both modes can be used with these values.
  bool get isValid =>
      length >= minLength &&
      length <= maxLength &&
      hasCharacterSet &&
      words >= minWords &&
      words <= maxWords;
}
