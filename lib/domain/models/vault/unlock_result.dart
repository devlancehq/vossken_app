import 'package:freezed_annotation/freezed_annotation.dart';

part 'unlock_result.freezed.dart';

@freezed
abstract class UnlockResult with _$UnlockResult {
  const factory UnlockResult({
    /// Records that couldn't be opened. The rest of the vault works.
    required List<String> damagedIds,
  }) = _UnlockResult;

  const UnlockResult._();

  bool get hasDamaged => damagedIds.isNotEmpty;
}
