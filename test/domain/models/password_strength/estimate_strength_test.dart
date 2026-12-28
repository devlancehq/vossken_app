import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/models/password_strength/estimate_strength.dart';
import 'package:vossken_app/domain/models/password_strength/password_strength.dart';

void main() {
  const examples = {
    PasswordStrength.none: [''],
    PasswordStrength.tooShort: [
      'a',
      'Aa1!Aa1!Z',
      '😀😀😀😀😀😀😀😀😀',
      'a\u0308bcdefghi',
    ],
    PasswordStrength.weak: [
      'aaaaaaaaaaaa',
      'abcdefghijkl',
      '1234567890',
      '0987654321',
      'qwertyuiop12',
      'Password123!',
      r'P@$$w0rd2024',
      'sunset fox',
      'Tr0ub4dor&3x',
      'congratulations',
      'sunset sunset sunset sunset sunset',
      '12.05.1990',
    ],
    PasswordStrength.fair: [
      'sunset fox river',
      'Sunset-fox-7',
      'größe straße höhle',
    ],
    PasswordStrength.good: [
      'sunset fox river lantern',
      'Sunset-Fox-River-Lantern',
      'SunsetFoxRiverLantern',
    ],
    PasswordStrength.strong: [
      'sunset fox river lantern copper',
      'k9#Vq2!xLw7Z',
    ],
  };
  for (final MapEntry(key: strength, value: passwords) in examples.entries) {
    for (final password in passwords) {
      test('"$password" is ${strength.name}', () {
        expect(estimateStrength(password), strength);
      });
    }
  }

  test('random passwords are strong', () {
    final random = Random(1);
    for (var i = 0; i < 500; i++) {
      final password = String.fromCharCodes([
        for (var j = 0; j < 20; j++) 0x21 + random.nextInt(94),
      ]);
      expect(
        estimateStrength(password),
        PasswordStrength.strong,
        reason: password,
      );
    }
  });

  test('a very long password stays fast', () {
    final watch = Stopwatch()..start();
    estimateStrength('a' * 100000);
    estimateStrength('sunset fox river ' * 5000);
    expect(watch.elapsed, lessThan(const Duration(seconds: 1)));
  });
}
