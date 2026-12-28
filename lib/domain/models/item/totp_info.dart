import 'package:freezed_annotation/freezed_annotation.dart';

import 'totp_algorithm.dart';

part 'totp_info.freezed.dart';

/// The settings of a stored 2FA field, without its secret.
@freezed
abstract class TotpInfo with _$TotpInfo {
  const factory TotpInfo({
    required TotpAlgorithm algorithm,
    required int digits,

    /// In seconds.
    required int period,
  }) = _TotpInfo;
}
