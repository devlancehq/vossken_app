import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/domain/use_cases/vault/password_change_use_case.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/repositories/biometric_repository_fake.dart';
import '../../../../testing/fakes/repositories/session_repository_fake.dart';

Matcher _appError(AppError error) => isA<Error<Object?>>().having(
  (result) => result.error,
  'error',
  isA<AppException>().having((e) => e.error, 'error', error),
);

void main() {
  late SessionRepositoryFake session;
  late BiometricRepositoryFake biometrics;
  late PasswordChangeUseCase useCase;
  late List<Uint8List> buffers;

  setUp(() {
    session = SessionRepositoryFake()..state = VaultState.unlocked;
    biometrics = BiometricRepositoryFake();
    useCase = PasswordChangeUseCase(
      sessionRepository: session,
      biometricRepository: biometrics,
    );
    buffers = [
      Uint8List.fromList([1]),
      Uint8List.fromList([2]),
      Uint8List.fromList([2]),
    ];
  });
  tearDown(() => expect(buffers, everyElement([0])));

  test('turns biometric unlock off', () async {
    final result = await useCase.change(buffers[0], buffers[1], buffers[2]);
    expect(result, isA<Ok<void>>());
    expect(biometrics.stored, isNull);
  });

  test('changes nothing when the new passwords differ', () async {
    buffers[2][0] = 3;
    expect(
      await useCase.change(buffers[0], buffers[1], buffers[2]),
      _appError(AppError.passwordsDontMatch),
    );
    expect(session.log, isEmpty);
  });

  test('keeps biometric unlock when the change failed', () async {
    session.failNext['changePassword'] = const VosskenException(
      VosskenError.wrongPassword,
      'Test',
    );
    await useCase.change(buffers[0], buffers[1], buffers[2]);
    expect(biometrics.stored, isNotNull);
  });
}
