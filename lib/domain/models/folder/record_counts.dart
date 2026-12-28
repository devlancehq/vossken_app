import 'package:freezed_annotation/freezed_annotation.dart';

part 'record_counts.freezed.dart';

/// How many records a move or a delete affects.
@freezed
abstract class RecordCounts with _$RecordCounts {
  const factory RecordCounts({
    required int folders,
    required int items,
  }) = _RecordCounts;
}
