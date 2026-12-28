import 'package:freezed_annotation/freezed_annotation.dart';

import 'import_counts.dart';
import 'not_imported_counts.dart';
import 'row_note.dart';

part 'foreign_import_result.freezed.dart';

/// A finished import from another app. Everything is in one new folder.
@freezed
abstract class ForeignImportResult with _$ForeignImportResult {
  const factory ForeignImportResult({
    required String folderId,
    required String folderName,
    required int added,
    @Default(ImportCounts()) ImportCounts counts,
    @Default(NotImportedCounts()) NotImportedCounts notImported,

    /// The first rows only. [skippedCount] is complete.
    @Default(<RowNote>[]) List<RowNote> skipped,
    @Default(0) int skippedCount,

    /// The first rows only. [warningCount] is complete.
    @Default(<RowNote>[]) List<RowNote> warnings,
    @Default(0) int warningCount,
  }) = _ForeignImportResult;

  const ForeignImportResult._();

  int get checked => added + skippedCount;
}
