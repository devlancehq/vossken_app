import 'package:freezed_annotation/freezed_annotation.dart';

import 'column_kind.dart';

part 'foreign_column.freezed.dart';

/// A column of a picked CSV file.
///
/// In a file without a header row, [name] is a value from its first row, so
/// [toString] leaves it out.
@Freezed(toStringOverride: false)
abstract class ForeignColumn with _$ForeignColumn {
  const factory ForeignColumn({
    required String name,

    /// Null unless the file is a generic CSV.
    ColumnKind? kind,
    @Default(false) bool hide,
  }) = _ForeignColumn;

  const ForeignColumn._();

  @override
  String toString() => 'ForeignColumn(kind: $kind, hide: $hide)';
}
