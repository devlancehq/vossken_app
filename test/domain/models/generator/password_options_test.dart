import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/models/generator/password_options.dart';

void main() {
  test('limits', () {
    const options = PasswordOptions();
    expect(options.isValid, isTrue);
    expect(PasswordOptions.suggestion.isValid, isTrue);
    expect(options.copyWith(length: 7).isValid, isFalse);
    expect(options.copyWith(length: 65).isValid, isFalse);
    expect(options.copyWith(words: 2).isValid, isFalse);
    expect(options.copyWith(words: 11).isValid, isFalse);
    expect(
      options
          .copyWith(lower: false, upper: false, digits: false, symbols: false)
          .isValid,
      isFalse,
    );
  });
}
