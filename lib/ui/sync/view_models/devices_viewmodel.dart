import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/sync/sync_repository.dart';
import '../../../domain/errors.dart';
import '../../../domain/models/sync/sync_device.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// The devices that sync the vault. Seeing the list makes them known.
class DevicesViewModel extends ChangeNotifier {
  DevicesViewModel({required this._syncRepository}) {
    load = Command0(_load);
    signOut = Command1(_signOut);
    remove = Command1(_remove);
    rename = Command1(_rename);
    unawaited(load.execute());
  }

  final SyncRepository _syncRepository;

  /// A failure shows up in [problem].
  late final Command0<void> load;

  /// Its argument is the ID of another device.
  late final Command1<void, String> signOut;

  /// Its argument is the ID of a signed-out device.
  late final Command1<void, String> remove;

  /// Its argument is the new name of this device.
  late final Command1<void, String> rename;

  bool _disposed = false;
  List<SyncDevice>? _devices;
  Exception? _problem;
  String? _signingOutId;

  /// Null until they are loaded. This device comes first, the ones that are
  /// signed out come last.
  List<SyncDevice>? get devices => _devices;

  /// Why the list couldn't be loaded.
  Exception? get problem => _problem;

  /// The device that is being signed out.
  String? get signingOutId => _signingOutId;

  /// How many can still sync.
  int get activeCount =>
      _devices?.where((device) => !device.revoked).length ?? 0;

  SyncDevice? get thisDevice =>
      _devices?.where((device) => device.thisDevice).firstOrNull;

  Future<Result<void>> _load() async {
    _problem = null;
    final result = await _syncRepository.devices();
    if (_disposed) return const Result.ok(null);
    switch (result) {
      case Ok(:final value):
        _setDevices(value);
        unawaited(_syncRepository.acknowledgeDevices());
      case Error(:final error):
        _problem = error;
        notifyListeners();
    }
    return const Result.ok(null);
  }

  Future<Result<void>> _signOut(String deviceId) async {
    _signingOutId = deviceId;
    notifyListeners();
    final result = await _syncRepository.revokeDevice(deviceId);
    _signingOutId = null;
    if (_disposed) return result;
    final devices = _devices ?? const [];
    switch (result) {
      case Ok():
        _setDevices([
          for (final device in devices)
            device.deviceId == deviceId
                ? device.copyWith(revoked: true)
                : device,
        ]);
      // It is gone already.
      case Error(error: VosskenException(error: VosskenError.notFound)):
        _setDevices([
          for (final device in devices)
            if (device.deviceId != deviceId) device,
        ]);
        return const Result.ok(null);
      case Error():
        notifyListeners();
    }
    return result;
  }

  Future<Result<void>> _remove(String deviceId) async {
    final result = await _syncRepository.removeDevice(deviceId);
    if (_disposed || result is Error<void>) return result;
    _setDevices([
      for (final device in _devices ?? const <SyncDevice>[])
        if (device.deviceId != deviceId) device,
    ]);
    return result;
  }

  Future<Result<void>> _rename(String name) async {
    final result = await _syncRepository.renameDevice(name);
    if (_disposed || result is Error<void>) return result;
    _setDevices([
      for (final device in _devices ?? const <SyncDevice>[])
        device.thisDevice ? device.copyWith(name: name.trim()) : device,
    ]);
    return result;
  }

  void _setDevices(List<SyncDevice> devices) {
    _devices = List.unmodifiable([
      ...devices.where((device) => !device.revoked),
      ...devices.where((device) => device.revoked),
    ]);
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    load.dispose();
    signOut.dispose();
    remove.dispose();
    rename.dispose();
    super.dispose();
  }
}
