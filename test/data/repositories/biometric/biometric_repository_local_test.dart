import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/biometric/biometric_repository_local.dart';
import 'package:vossken_app/data/services/file_service.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/biometric/biometric_gate.dart';
import 'package:vossken_app/domain/models/biometric/biometric_prompt.dart';
import 'package:vossken_app/domain/models/biometric/biometric_support.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_biolock/vossken_biolock.dart' as biolock;

import '../../../../testing/fakes/vault_path_service_fake.dart';
import '../../../../testing/fakes/vossken_biolock_fake.dart';

const _prompt = BiometricPrompt(
  title: 'title',
  subtitle: 'subtitle',
  reason: 'reason',
  cancel: 'cancel',
  fallback: 'fallback',
);
const _binding = 'vault-1';
const _off = BiometricGate.off();
const _ready = BiometricGate.ready();

void main() {
  late VosskenBiolockFake plugin;
  late VaultPathServiceFake paths;
  late File stateFile;
  late DateTime now;
  late BiometricRepositoryLocal repository;

  setUp(() async {
    final directory = Directory.systemTemp.createTempSync('biometric');
    addTearDown(() => directory.deleteSync(recursive: true));
    plugin = VosskenBiolockFake();
    paths = VaultPathServiceFake(directory.path);
    stateFile = File(paths.biometricStatePath);
    now = DateTime.utc(2026, 12, 4, 12);
    repository = BiometricRepositoryLocal(
      biolock: plugin,
      fileService: const FileService(),
      vaultPathService: paths,
      now: () => now,
    );
    addTearDown(repository.dispose);
    await repository.load();
  });

  Uint8List newKey() => Uint8List.fromList(List.filled(32, 9));

  Future<void> enable() async => expect(
    await repository.enable(newKey(), _binding, _prompt),
    isA<Ok<void>>(),
  );

  Future<void> expectPassword(
    BiometricReason reason, {
    String? because,
  }) async => expect(
    await repository.gate(),
    BiometricGate.passwordRequired(reason),
    reason: because,
  );

  test('is off until it is turned on, and then writes nothing', () async {
    expect(repository.isEnabled, isFalse);
    expect(
      repository.support,
      const BiometricSupport(
        availability: BiometricAvailability.available,
        kind: BiometricKind.fingerprint,
      ),
    );
    expect(await repository.gate(), _off);
    expect(await repository.recordPasswordUnlock(), isA<Ok<void>>());
    expect(stateFile.existsSync(), isFalse);
  });

  test('turning it on stores the key and zeroes the given one', () async {
    var notified = 0;
    repository.addListener(() => notified++);
    final key = newKey();
    await repository.enable(key, _binding, _prompt);

    expect(key, everyElement(0));
    expect(repository.isEnabled, isTrue);
    expect(notified, 1);
    expect(await repository.gate(), _ready);
    final unlocked = await repository.unlock(_binding, _prompt);
    expect((unlocked as Ok<Uint8List>).value, newKey());
    final prompt = plugin.prompts.last;
    expect(
      [
        prompt.title,
        prompt.subtitle,
        prompt.reason,
        prompt.cancel,
        prompt.fallback,
      ],
      ['title', 'subtitle', 'reason', 'cancel', 'fallback'],
    );
  });

  test('the state file has the format the core reads', () async {
    await enable();
    expect(jsonDecode(stateFile.readAsStringSync()), {
      'format': 1,
      'passwordUnlockMs': now.millisecondsSinceEpoch,
      'bootMs': plugin.bootMs,
      'lockout': false,
      'changed': false,
    });
  });

  test('cancelling the prompt keeps it off', () async {
    plugin.failNext['enable'] = biolock.BiolockErrorCode.cancelled;
    expect(
      await repository.enable(newKey(), _binding, _prompt),
      _error(AppError.biometricCancelled),
    );
    expect(repository.isEnabled, isFalse);
    expect(stateFile.existsSync(), isFalse);
  });

  test('without a state file the key is deleted again', () async {
    paths.fails = true;
    expect(
      await repository.enable(newKey(), _binding, _prompt),
      _error(AppError.storageUnavailable),
    );
    expect(plugin.stored, isEmpty);
    expect(repository.isEnabled, isFalse);
  });

  test('a restart needs the password, a drifting clock does not', () async {
    await enable();
    plugin.bootMs += 60000;
    expect(await repository.gate(), _ready);
    plugin.bootMs += 1;
    await expectPassword(BiometricReason.restart);
    await repository.recordPasswordUnlock();
    expect(await repository.gate(), _ready);
  });

  test('an unknown boot time needs the password', () async {
    await enable();
    plugin.failNext['bootTimeMillis'] = biolock.BiolockErrorCode.unknown;
    await expectPassword(BiometricReason.restart);

    plugin.failNext['bootTimeMillis'] = biolock.BiolockErrorCode.unknown;
    await repository.recordPasswordUnlock();
    await expectPassword(BiometricReason.restart);
  });

  test('needs the password after 14 days or a clock set back', () async {
    await enable();
    now = now.add(const Duration(days: 14));
    expect(await repository.gate(), _ready);
    now = now.add(const Duration(milliseconds: 1));
    await expectPassword(BiometricReason.passwordTooOld);

    await repository.recordPasswordUnlock();
    now = now.subtract(const Duration(minutes: 1));
    expect(await repository.gate(), _ready);
    now = now.subtract(const Duration(milliseconds: 1));
    await expectPassword(BiometricReason.passwordTooOld);
  });

  test('a lockout lasts until the password was used', () async {
    await enable();
    plugin.failNext['unlock'] = biolock.BiolockErrorCode.lockout;
    expect(
      await repository.unlock(_binding, _prompt),
      _error(AppError.biometricLockout),
    );
    expect(repository.isEnabled, isTrue);
    await expectPassword(BiometricReason.lockout);
    await repository.recordPasswordUnlock();
    expect(await repository.gate(), _ready);
  });

  for (final code in [
    biolock.BiolockErrorCode.invalidated,
    biolock.BiolockErrorCode.tampered,
    biolock.BiolockErrorCode.notEnabled,
  ]) {
    test('${code.name} deletes the key and says so once', () async {
      await enable();
      plugin.failNext['unlock'] = code;
      expect(
        await repository.unlock(_binding, _prompt),
        _error(AppError.biometricChanged),
      );
      expect(plugin.stored, isEmpty);
      expect(repository.isEnabled, isFalse);
      await expectPassword(BiometricReason.changed);
      await repository.recordPasswordUnlock();
      expect(await repository.gate(), _off);
    });
  }

  test('other unlock failures change nothing', () async {
    await enable();
    for (final (code, error) in [
      (biolock.BiolockErrorCode.cancelled, AppError.biometricCancelled),
      (biolock.BiolockErrorCode.unavailable, AppError.biometricUnavailable),
      (biolock.BiolockErrorCode.notEnrolled, AppError.biometricUnavailable),
      (biolock.BiolockErrorCode.unknown, AppError.biometricFailed),
    ]) {
      plugin.failNext['unlock'] = code;
      expect(await repository.unlock(_binding, _prompt), _error(error));
      expect(await repository.gate(), _ready);
    }
  });

  test('a key of another vault never opens', () async {
    await enable();
    expect(
      await repository.unlock('vault-2', _prompt),
      _error(AppError.biometricChanged),
    );
    expect(plugin.stored, isEmpty);
  });

  test('a key the vault refused is deleted', () async {
    await enable();
    expect(await repository.invalidate(), isA<Ok<void>>());
    expect(plugin.stored, isEmpty);
    await expectPassword(BiometricReason.changed);
  });

  test('a missing or broken state needs the password', () async {
    await enable();
    final good =
        jsonDecode(stateFile.readAsStringSync()) as Map<String, Object?>;
    for (final text in [
      '',
      'not json',
      ' ' * 1024 + jsonEncode(good),
      for (final json in <Object>[
        <Object?>[],
        {...good, 'format': 2},
        {...good, 'bootMs': '1'},
        {...good, 'passwordUnlockMs': 1.5},
        {...good, 'lockout': null},
        {...good, 'extra': 1},
        for (final key in good.keys) {...good}..remove(key),
      ])
        jsonEncode(json),
    ]) {
      stateFile.writeAsStringSync(text);
      await expectPassword(BiometricReason.unknown, because: text);
    }
    stateFile.deleteSync();
    await expectPassword(BiometricReason.unknown);
  });

  test('is off when nothing is enrolled or the key can not be read', () async {
    await enable();
    plugin.failNext['isEnabled'] = biolock.BiolockErrorCode.unknown;
    expect(await repository.gate(), _off);
    plugin.supportValue = const biolock.BiometricSupport(
      biolock.BiometricAvailability.notEnrolled,
      biolock.BiometricKind.faceId,
    );
    expect(await repository.gate(), _off);
    expect(repository.support.kind, BiometricKind.faceId);
  });

  test('turning it off deletes the key and state without a prompt', () async {
    await enable();
    final prompts = plugin.prompts.length;
    expect(await repository.disable(), isA<Ok<void>>());
    expect(plugin.prompts, hasLength(prompts));
    expect(plugin.stored, isEmpty);
    expect(stateFile.existsSync(), isFalse);
    expect(repository.isEnabled, isFalse);
    expect(await repository.disable(), isA<Ok<void>>());
  });

  test('stays on if the key can not be deleted', () async {
    await enable();
    plugin.failNext['disable'] = biolock.BiolockErrorCode.unknown;
    expect(await repository.disable(), _error(AppError.biometricFailed));
    expect(repository.isEnabled, isTrue);
    expect(stateFile.existsSync(), isTrue);
  });
}

Matcher _error(AppError error) => isA<Error<Object?>>().having(
  (result) => (result.error as AppException).error,
  'error',
  error,
);
