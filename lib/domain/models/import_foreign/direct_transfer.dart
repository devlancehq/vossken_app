import 'package:freezed_annotation/freezed_annotation.dart';

part 'direct_transfer.freezed.dart';

/// Whether other apps can send their passwords straight to this one.
@freezed
abstract class DirectTransfer with _$DirectTransfer {
  const factory DirectTransfer({
    @Default(false) bool isAvailable,

    /// Such as 18.6. Empty if it isn't known.
    @Default('') String systemVersion,
  }) = _DirectTransfer;
}
