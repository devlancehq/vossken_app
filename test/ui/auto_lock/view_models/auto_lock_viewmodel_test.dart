import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  late AppFakes fakes;

  setUp(() => fakes = AppFakes()..lockedVault());

  test('runs only while the vault is unlocked', () {
    addTearDown(fakes.autoLockViewModel().dispose);
    expect(fakes.autoLock.isRunning, isFalse);

    fakes.session.state = VaultState.unlocked;
    expect(fakes.autoLock.isRunning, isTrue);

    fakes.session.state = VaultState.locked;
    expect(fakes.autoLock.isRunning, isFalse);
  });

  test('starts at once if the vault is already unlocked', () {
    fakes.unlock();
    addTearDown(fakes.autoLockViewModel().dispose);
    expect(fakes.autoLock.isRunning, isTrue);
  });

  test('stops following the vault once disposed', () {
    fakes.autoLockViewModel().dispose();
    fakes.session.state = VaultState.unlocked;
    expect(fakes.autoLock.isRunning, isFalse);
  });
}
