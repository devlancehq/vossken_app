import 'package:freezed_annotation/freezed_annotation.dart';

import 'sync_server.dart';

part 'sync_status.freezed.dart';

/// What the vault file says about sync.
@freezed
abstract class SyncStatus with _$SyncStatus {
  const factory SyncStatus({
    required bool on,

    /// Empty while sync is off.
    @Default('') String origin,
    @Default('') String pin,

    /// Local edits that still have to be sent.
    @Default(0) int pending,

    /// Records from the server that didn't open and were set aside.
    @Default(0) int quarantined,

    /// The server refused this device's login and nothing synced since.
    @Default(false) bool loginNeeded,

    /// Another device signed this one out.
    @Default(false) bool signedOut,

    /// Devices the user hasn't acknowledged yet.
    @Default(0) int newDevices,
  }) = _SyncStatus;

  const SyncStatus._();

  static const off = SyncStatus(on: false);

  String get host => SyncServer.hostOf(origin);
}
