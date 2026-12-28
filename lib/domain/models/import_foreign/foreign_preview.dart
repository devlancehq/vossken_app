import 'package:freezed_annotation/freezed_annotation.dart';

import 'foreign_app.dart';
import 'foreign_column.dart';
import 'import_counts.dart';
import 'not_imported_counts.dart';
import 'row_note.dart';

part 'foreign_preview.freezed.dart';

/// What was found in another app's export. Never holds a value from the file,
/// except where [ForeignColumn] says so.
@Freezed(toStringOverride: false)
abstract class ForeignPreview with _$ForeignPreview {
  const factory ForeignPreview({
    /// The import is refused if the file no longer matches this.
    required String fileSha256,
    required ForeignApp app,

    /// The name of the app that sent the data. Null for a file.
    String? sender,
    required bool passwordProtected,

    /// The file's password is needed first. Nothing else is known yet.
    required bool needsPassword,

    /// The folder the import will create.
    required String folderName,
    @Default(ImportCounts()) ImportCounts counts,
    @Default(NotImportedCounts()) NotImportedCounts notImported,
    @Default(<ForeignColumn>[]) List<ForeignColumn> columns,

    /// The first rows only. [skippedCount] is complete.
    @Default(<RowNote>[]) List<RowNote> skipped,
    @Default(0) int skippedCount,

    /// The first rows only. [warningCount] is complete.
    @Default(<RowNote>[]) List<RowNote> warnings,
    @Default(0) int warningCount,
  }) = _ForeignPreview;

  const ForeignPreview._();

  @override
  String toString() =>
      'ForeignPreview(app: $app, needsPassword: $needsPassword, '
      'items: ${counts.items})';
}
