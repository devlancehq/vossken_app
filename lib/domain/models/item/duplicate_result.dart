import 'package:freezed_annotation/freezed_annotation.dart';

part 'duplicate_result.freezed.dart';

@freezed
abstract class DuplicateResult with _$DuplicateResult {
  const factory DuplicateResult({
    required String id,

    /// Passkeys are never copied.
    required int skippedPasskeys,

    /// Fields written by a newer version.
    required int skippedUnknown,
  }) = _DuplicateResult;

  const DuplicateResult._();

  bool get isComplete => skippedPasskeys == 0 && skippedUnknown == 0;
}
