import 'package:freezed_annotation/freezed_annotation.dart';

import 'export_result.dart';

part 'export_outcome.freezed.dart';

@freezed
sealed class ExportOutcome with _$ExportOutcome {
  const factory ExportOutcome.saved(ExportResult result) = ExportSaved;

  /// The user closed the picker. Nothing was saved.
  const factory ExportOutcome.cancelled() = ExportCancelled;
}
