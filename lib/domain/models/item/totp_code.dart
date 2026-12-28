import 'package:freezed_annotation/freezed_annotation.dart';

part 'totp_code.freezed.dart';

@Freezed(toStringOverride: false)
abstract class TotpCode with _$TotpCode {
  const factory TotpCode({
    required String code,

    /// Seconds until the code changes.
    required int remaining,
  }) = _TotpCode;
}
