import 'package:freezed_annotation/freezed_annotation.dart';

part 'version_origin.freezed.dart';

/// Where and when a version of an item was written.
@freezed
abstract class VersionOrigin with _$VersionOrigin {
  const factory VersionOrigin({
    /// Null if the device is unknown.
    String? deviceName,
    required bool thisDevice,
    required DateTime at,
  }) = _VersionOrigin;
}
