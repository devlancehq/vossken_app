import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/sync/sync_repository.dart';
import 'package:vossken_app/domain/models/sync/sync_device.dart';
import 'package:vossken_app/domain/models/sync/sync_phase.dart';
import 'package:vossken_app/domain/models/sync/sync_result.dart';
import 'package:vossken_app/domain/models/sync/sync_server.dart';
import 'package:vossken_app/domain/models/sync/sync_status.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/utils/bytes.dart';
import 'package:vossken_app/utils/result.dart';

import 'session_repository_fake.dart';

class SyncRepositoryFake extends Fake
    with ChangeNotifier
    implements SyncRepository {
  SyncRepositoryFake(this._session, {List<String>? log}) : log = log ?? [];

  final SessionRepositoryFake _session;
  final List<String> log;

  /// The next call with this name fails with the error, once.
  final failNext = <String, Exception>{};

  /// Whether a failed [join] or [relogin] still leaves the vault unlocked, as
  /// when only its login couldn't be stored.
  bool unlocksOnFailure = false;

  @override
  SyncStatus status = SyncStatus.off;

  @override
  SyncPhase phase = SyncPhase.off;

  @override
  DateTime? lastSyncedAt;

  @override
  Exception? problem;

  @override
  SyncResult? lastResult;

  bool? foreground;

  /// The invite that the last [enable] got.
  String? invite;
  String? deviceName;
  bool? deletedFromServer;

  static const onStatus = SyncStatus(
    on: true,
    origin: 'https://vault.example.com',
  );

  /// Shows sync as on, in [phase].
  void show(
    SyncPhase phase, {
    SyncStatus status = onStatus,
    Exception? problem,
    DateTime? lastSyncedAt,
    SyncResult? lastResult,
  }) {
    this.phase = phase;
    this.status = status;
    this.problem = problem;
    this.lastSyncedAt = lastSyncedAt;
    this.lastResult = lastResult;
    notifyListeners();
  }

  @override
  void setForeground(bool foreground) => this.foreground = foreground;

  @override
  Future<Result<SyncResult>> syncNow() async =>
      _end('syncNow', () => const SyncResult());

  @override
  Future<Result<SyncServer>> checkServer(String url, String pin) async =>
      _end('checkServer', () => SyncServer(origin: url, pin: pin, api: 1));

  @override
  Future<Result<void>> disable({required bool deleteFromServer}) async {
    final result = _end('disableSync', () {});
    if (result is Ok<void>) {
      deletedFromServer = deleteFromServer;
      show(SyncPhase.off, status: SyncStatus.off);
    }
    return result;
  }

  @override
  Future<Result<String>> defaultDeviceName() async =>
      const Result.ok('Test phone');

  Result<T> _end<T>(
    String name,
    T Function() body, [
    List<Uint8List> secrets = const [],
  ]) {
    log.add(name);
    secrets.forEach(wipe);
    final error = failNext.remove(name);
    return error == null ? Result.ok(body()) : Result.error(error);
  }

  @override
  Future<Result<SyncStatus>> refreshStatus() async =>
      _end('refreshStatus', () => status);

  @override
  Future<Result<void>> enable(
    SyncServer server,
    Uint8List invite, {
    String deviceName = '',
  }) async {
    this.invite = String.fromCharCodes(invite);
    this.deviceName = deviceName;
    final result = _end('enableSync', () {}, [invite]);
    if (result is Ok<void>) {
      show(
        SyncPhase.syncing,
        status: SyncStatus(on: true, origin: server.origin, pin: server.pin),
      );
    }
    return result;
  }

  @override
  Future<Result<void>> join(
    SyncServer server,
    String vaultId,
    Uint8List password,
    Uint8List secretKey, {
    String deviceName = '',
  }) async {
    _session.password = [...password];
    if (unlocksOnFailure || !failNext.containsKey('join')) {
      _session.state = VaultState.unlocked;
    }
    return _end('join', () {}, [password, secretKey]);
  }

  @override
  Future<Result<List<String>>> relogin(
    Uint8List password, {
    Uint8List? secretKey,
  }) async {
    if (unlocksOnFailure || !failNext.containsKey('relogin')) {
      _session.state = VaultState.unlocked;
    }
    final result = _end('relogin', () => const ['d1'], [password, ?secretKey]);
    if (result is Ok<List<String>> && phase == SyncPhase.loginNeeded) {
      show(SyncPhase.idle, status: status.copyWith(loginNeeded: false));
    }
    return result;
  }

  @override
  Future<Result<void>> forget() async => _end('forgetSync', () {});

  /// The pin that the last [setPin] got.
  String? pin;

  @override
  Future<Result<void>> setPin(String pin) async {
    this.pin = pin;
    final result = _end('setPin', () {});
    if (result is Ok<void>) show(SyncPhase.idle, status: status);
    return result;
  }

  @override
  Future<Result<void>> rejoin(Uint8List password) async {
    final result = _end('rejoin', () {}, [password]);
    if (result is Ok<void>) show(SyncPhase.idle);
    return result;
  }

  List<SyncDevice> deviceList = [
    SyncDevice(
      deviceId: 'one',
      name: 'Test phone',
      platform: 'android',
      createdDay: DateTime.utc(2026),
      lastSeenDay: DateTime.utc(2026),
      thisDevice: true,
    ),
    SyncDevice(
      deviceId: 'two',
      name: 'Old laptop',
      platform: 'macos',
      createdDay: DateTime.utc(2026),
      lastSeenDay: DateTime.utc(2026),
    ),
  ];

  @override
  Future<Result<List<SyncDevice>>> devices() async =>
      _end('devices', () => deviceList);

  /// The device that the last [revokeDevice] got.
  String? revoked;

  @override
  Future<Result<void>> revokeDevice(String deviceId) async {
    revoked = deviceId;
    return _end('revokeDevice', () {});
  }

  @override
  Future<Result<void>> removeDevice(String deviceId) async =>
      _end('removeDevice', () {});

  @override
  Future<Result<void>> signOutThisDevice() async =>
      _end('signOutThisDevice', () {});

  @override
  Future<Result<void>> renameDevice(String name) async {
    deviceName = name;
    return _end('renameDevice', () {});
  }

  @override
  Future<Result<void>> acknowledgeDevices() async {
    final result = _end('acknowledgeDevices', () {});
    if (result is Ok<void>) {
      status = status.copyWith(newDevices: 0);
      notifyListeners();
    }
    return result;
  }
}
