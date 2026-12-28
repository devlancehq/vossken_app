import 'package:freezed_annotation/freezed_annotation.dart';

part 'export_result.freezed.dart';

@freezed
abstract class ExportResult with _$ExportResult {
  const factory ExportResult({
    required int records,

    /// Records that don't open and are missing from the backup.
    required List<String> damagedIds,
  }) = _ExportResult;
}
