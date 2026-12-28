import 'package:freezed_annotation/freezed_annotation.dart';

import 'field_kind.dart';
import 'field_value.dart';

part 'field_draft.freezed.dart';

@Freezed(toStringOverride: false)
abstract class FieldDraft with _$FieldDraft {
  const factory FieldDraft({
    required FieldKind kind,
    required String label,
    required FieldValue value,

    /// Null for a new field.
    String? id,

    /// Only used by kinds with a hidden switch.
    @Default(false) bool hidden,
  }) = _FieldDraft;
}
