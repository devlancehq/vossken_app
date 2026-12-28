import 'package:freezed_annotation/freezed_annotation.dart';

import 'column_kind.dart';

part 'column_choice.freezed.dart';

/// What one column of a generic CSV file becomes.
@freezed
abstract class ColumnChoice with _$ColumnChoice {
  const factory ColumnChoice({
    required ColumnKind kind,

    /// Only used by [ColumnKind.text].
    @Default(false) bool hide,
  }) = _ColumnChoice;
}
