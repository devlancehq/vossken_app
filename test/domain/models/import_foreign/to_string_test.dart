import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/models/import_foreign/foreign_app.dart';
import 'package:vossken_app/domain/models/import_foreign/foreign_column.dart';
import 'package:vossken_app/domain/models/import_foreign/foreign_preview.dart';
import 'package:vossken_app/domain/models/import_foreign/picked_export.dart';

void main() {
  test('toString shows nothing from the file or its name', () {
    const column = ForeignColumn(name: 'private');
    const preview = ForeignPreview(
      fileSha256: 'private',
      app: ForeignApp.generic,
      passwordProtected: false,
      needsPassword: false,
      folderName: 'private',
      columns: [column],
    );
    const export = PickedExport(
      handle: 'private',
      name: 'private',
      canDelete: true,
    );
    expect('$column $preview $export', isNot(contains('private')));
  });
}
