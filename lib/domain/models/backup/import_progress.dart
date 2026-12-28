import 'package:freezed_annotation/freezed_annotation.dart';

part 'import_progress.freezed.dart';

enum ImportStep { idle, opening, checking, writing }

@freezed
abstract class ImportProgress with _$ImportProgress {
  const factory ImportProgress({
    required ImportStep step,
    required int done,
    required int total,
  }) = _ImportProgress;

  static const idle = ImportProgress(step: ImportStep.idle, done: 0, total: 0);
}
