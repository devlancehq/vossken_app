import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/services/emergency_kit_pdf_service.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/emergency_kit/emergency_kit_document.dart';
import 'package:vossken_app/utils/result.dart';

void main() {
  const document = EmergencyKitDocument(
    title: 'Emergency Kit',
    created: 'Made today',
    lead: 'Keep this page safe.',
    secretKeyLabel: 'Secret Key',
    secretKey: 'V1-TEST-KEY0-TEST-KEY1',
    notes: ['A note.'],
  );

  test('renders a PDF without the Secret Key in the metadata', () async {
    final service = EmergencyKitPdfService(
      loadAsset: (asset) async =>
          ByteData.sublistView(File(asset).readAsBytesSync()),
    );
    final result = await service.render(document);
    final pdf = latin1.decode((result as Ok<Uint8List>).value);

    expect(pdf, startsWith('%PDF-'));
    expect(pdf.trimRight(), endsWith('%%EOF'));
    expect(pdf, isNot(contains('V1-TEST')));
  });

  test('the fonts are in the asset bundle', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(
      await EmergencyKitPdfService(loadAsset: rootBundle.load)
          .render(document),
      isA<Ok<Uint8List>>(),
    );
  });

  test('a missing font is an error', () async {
    final service = EmergencyKitPdfService(
      loadAsset: (_) => throw FlutterError('missing'),
    );
    expect(
      await service.render(document),
      isA<Error<Uint8List>>().having(
        (result) => (result.error as AppException).error,
        'error',
        AppError.pdfFailed,
      ),
    );
  });
}
