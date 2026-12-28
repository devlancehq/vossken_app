import 'package:freezed_annotation/freezed_annotation.dart';

import 'unlock_result.dart';

part 'unlock_outcome.freezed.dart';

/// How an unlock with the master password ended.
@freezed
sealed class UnlockOutcome with _$UnlockOutcome {
  const factory UnlockOutcome.unlocked(UnlockResult result) = Unlocked;

  /// The user has to enter the Secret Key.
  const factory UnlockOutcome.needsSecretKey(SecretKeyReason reason) =
      NeedsSecretKey;
}

enum SecretKeyReason {
  /// None is stored on this device.
  missing,

  /// The stored one can't be read or isn't valid.
  unusable,
}
