import 'package:freezed_annotation/freezed_annotation.dart';

part 'not_imported_counts.freezed.dart';

/// What an import leaves out. [passkeys] and [attachments] belong to items
/// that are imported. [identities] and [other] are whole entries.
@freezed
abstract class NotImportedCounts with _$NotImportedCounts {
  const factory NotImportedCounts({
    @Default(0) int passkeys,
    @Default(0) int attachments,
    @Default(0) int identities,
    @Default(0) int other,
  }) = _NotImportedCounts;

  const NotImportedCounts._();

  bool get isEmpty => passkeys + attachments + identities + other == 0;
}
