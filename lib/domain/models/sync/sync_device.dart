import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_device.freezed.dart';

/// The longest device name, in characters.
const maxDeviceNameLength = 40;

/// A device that syncs this vault.
@freezed
abstract class SyncDevice with _$SyncDevice {
  const factory SyncDevice({
    required String deviceId,
    String? name,

    /// Such as `android`, `ios` or `macos`. Null if unknown.
    String? platform,

    /// UTC days. The server keeps no times.
    required DateTime createdDay,
    required DateTime lastSeenDay,

    /// Signed out of sync.
    @Default(false) bool revoked,
    @Default(false) bool thisDevice,
  }) = _SyncDevice;

  const SyncDevice._();

  bool get canSignOut => !thisDevice && !revoked;
}
