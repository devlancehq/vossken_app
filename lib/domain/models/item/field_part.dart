import 'package:freezed_annotation/freezed_annotation.dart';

part 'field_part.freezed.dart';

/// One part of a stored field and how it may be used.
///
/// A visible value can still be private, so it is never printed.
@Freezed(toStringOverride: false)
abstract class FieldPart with _$FieldPart {
  const factory FieldPart({
    required bool hidden,

    /// Whether a hidden value can be shown on request.
    required bool revealable,
    required bool copyable,

    /// Null while the part is hidden.
    String? value,

    /// The part holds no value, hidden or not.
    @Default(false) bool empty,
  }) = _FieldPart;
}
