import 'package:vossken_core/vossken_core.dart' show Json;

import '../../../domain/models/import_foreign/column_choice.dart';
import '../../../domain/models/import_foreign/column_kind.dart';
import '../../../domain/models/import_foreign/foreign_app.dart';
import '../../../domain/models/import_foreign/foreign_column.dart';
import '../../../domain/models/import_foreign/foreign_import_result.dart';
import '../../../domain/models/import_foreign/foreign_preview.dart';
import '../../../domain/models/import_foreign/import_counts.dart';
import '../../../domain/models/import_foreign/not_imported_counts.dart';
import '../../../domain/models/import_foreign/row_note.dart';
import '../../services/core_json.dart' as json;

String foreignFormat(ForeignApp app) => switch (app) {
  ForeignApp.chrome ||
  ForeignApp.brave ||
  ForeignApp.edge ||
  ForeignApp.google => 'chrome-csv',
  ForeignApp.firefox => 'firefox-csv',
  ForeignApp.safari => 'safari',
  ForeignApp.apple => 'apple-csv',
  ForeignApp.bitwarden => 'bitwarden-json',
  ForeignApp.generic => 'generic-csv',
};

/// The format of data that another app sent.
const receivedFormat = 'received';

String foreignDate(DateTime day) => day.toIso8601String().substring(0, 10);

Json foreignOptions(
  ForeignApp app,
  DateTime day,
  List<ColumnChoice>? columns,
) => {
  'date': foreignDate(day),
  // The apps that share the format of another one.
  if (app case ForeignApp.brave || ForeignApp.edge || ForeignApp.google)
    'app': app.name,
  if (columns != null)
    'columns': [
      for (final column in columns)
        {'kind': column.kind.name, 'hide': column.hide},
    ],
};

ForeignPreview foreignPreviewFromCore(
  Json data,
  ForeignApp app, {
  required String format,
}) => ForeignPreview(
  fileSha256: json.str(data, 'fileSha256'),
  app: json.str(data, 'format') == format ? app : json.malformed(),
  sender: json.optStr(data, 'app'),
  passwordProtected: json.boolean(data, 'passwordProtected'),
  needsPassword: json.boolean(data, 'needsPassword'),
  folderName: json.str(data, 'folderName'),
  counts: _counts(json.map(data['counts'])),
  notImported: _notImported(json.map(data['notImported'])),
  columns: List.unmodifiable([
    for (final column in json.list(data['columns'])) _column(json.map(column)),
  ]),
  skipped: _rows(data['skipped']),
  skippedCount: json.integer(data, 'skippedCount'),
  warnings: _rows(data['warnings']),
  warningCount: json.integer(data, 'warningCount'),
);

ForeignImportResult foreignImportResultFromCore(Json data) =>
    ForeignImportResult(
      folderId: json.str(data, 'folderId'),
      folderName: json.str(data, 'folderName'),
      added: json.integer(data, 'added'),
      counts: _counts(json.map(data['counts'])),
      notImported: _notImported(json.map(data['notImported'])),
      skipped: _rows(data['skipped']),
      skippedCount: json.integer(data, 'skippedCount'),
      warnings: _rows(data['warnings']),
      warningCount: json.integer(data, 'warningCount'),
    );

ForeignColumn _column(Json data) {
  final kind = json.optStr(data, 'kind');
  return ForeignColumn(
    name: json.str(data, 'name'),
    kind: kind == null
        ? null
        : ColumnKind.values.asNameMap()[kind] ?? json.malformed(),
    hide: json.optBool(data, 'hide'),
  );
}

List<RowNote> _rows(Object? data) => List.unmodifiable([
  for (final row in json.list(data)) _row(json.map(row)),
]);

RowNote _row(Json data) => RowNote(
  row: json.integer(data, 'row'),
  reason:
      RowReason.values.asNameMap()[json.str(data, 'reason')] ??
      RowReason.unknown,
);

ImportCounts _counts(Json data) => ImportCounts(
  items: json.integer(data, 'items'),
  logins: json.integer(data, 'logins'),
  cards: json.integer(data, 'cards'),
  notes: json.integer(data, 'notes'),
  privateKeys: json.integer(data, 'sshKeys'),
  folders: json.integer(data, 'folders'),
  passkeys: json.integer(data, 'passkeys'),
);

NotImportedCounts _notImported(Json data) => NotImportedCounts(
  passkeys: json.integer(data, 'passkeys'),
  attachments: json.integer(data, 'attachments'),
  identities: json.integer(data, 'identities'),
  other: json.integer(data, 'other'),
);
