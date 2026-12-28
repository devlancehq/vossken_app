import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/session/session_mapper.dart';
import 'package:vossken_core/vossken_core.dart';

void main() {
  test('biometric binding', () {
    expect(
      biometricBindingFromStatus({'vaultId': 'v-1', 'deviceId': 'd-1'}),
      'vault:v-1|bio-unlock|d-1|v1',
    );
  });

  test('a binding that would be ambiguous is refused', () {
    for (final status in <Json>[
      {'deviceId': 'd'},
      {'vaultId': '', 'deviceId': 'd'},
      {'vaultId': 'v', 'deviceId': ''},
      {'vaultId': 'v|x', 'deviceId': 'd'},
      {'vaultId': 'v', 'deviceId': 'd|x'},
      {'vaultId': 'v', 'deviceId': 3},
    ]) {
      expect(
        () => biometricBindingFromStatus(status),
        throwsA(isA<VosskenException>()),
        reason: '$status',
      );
    }
  });

  test('damaged records', () {
    final result = unlockResultFromJson({
      'damaged': ['a'],
    });
    expect(result.damagedIds, ['a']);
    expect(result.hasDamaged, isTrue);
    expect(
      () => unlockResultFromJson({}),
      throwsA(isA<VosskenException>()),
    );
  });
}
