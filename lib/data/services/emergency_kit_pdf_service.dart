import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/errors.dart';
import '../../domain/models/emergency_kit/emergency_kit_document.dart';
import '../../utils/result.dart';

/// Renders the Emergency Kit as a one-page A4 PDF. The Secret Key is only in the
/// page text, never in the metadata.
class EmergencyKitPdfService {
  EmergencyKitPdfService({Future<ByteData> Function(String asset)? loadAsset})
    : _loadAsset = loadAsset ?? rootBundle.load;

  final Future<ByteData> Function(String asset) _loadAsset;

  Future<Result<Uint8List>> render(EmergencyKitDocument document) async {
    try {
      final regular = pw.Font.ttf(
        await _loadAsset('assets/fonts/Geist-Regular.ttf'),
      );
      final semiBold = pw.Font.ttf(
        await _loadAsset('assets/fonts/Geist-SemiBold.ttf'),
      );
      final mono = pw.Font.ttf(
        await _loadAsset('assets/fonts/GeistMono-Medium.ttf'),
      );
      const ink = PdfColor.fromInt(0xFF171717);
      const muted = PdfColor.fromInt(0xFF666666);
      const line = PdfColor.fromInt(0xFFD9D9D9);
      final pdf = pw.Document(
        title: document.title,
        author: 'Vossken',
        creator: 'Vossken',
        producer: 'Vossken',
        theme: pw.ThemeData.withFont(base: regular, bold: semiBold),
      );
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(56),
          build: (context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                document.title,
                style: pw.TextStyle(font: semiBold, fontSize: 26, color: ink),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                document.created,
                style: const pw.TextStyle(fontSize: 11, color: muted),
              ),
              pw.SizedBox(height: 24),
              pw.Text(
                document.lead,
                style: const pw.TextStyle(
                  fontSize: 12,
                  color: ink,
                  lineSpacing: 3,
                ),
              ),
              pw.SizedBox(height: 28),
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: line),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      document.secretKeyLabel,
                      style: const pw.TextStyle(fontSize: 10, color: muted),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      document.secretKey,
                      style: pw.TextStyle(
                        font: mono,
                        fontSize: 17,
                        color: ink,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 28),
              for (final note in document.notes) ...[
                pw.Bullet(
                  text: note,
                  style: const pw.TextStyle(
                    fontSize: 11,
                    color: ink,
                    lineSpacing: 2,
                  ),
                  bulletSize: 4,
                  bulletMargin: const pw.EdgeInsets.only(top: 5, right: 10),
                  bulletColor: muted,
                ),
                pw.SizedBox(height: 6),
              ],
              pw.Spacer(),
              pw.Divider(color: line),
              pw.Text(
                'Vossken',
                style: pw.TextStyle(
                  font: semiBold,
                  fontSize: 10,
                  color: muted,
                ),
              ),
            ],
          ),
        ),
      );
      return Result.ok(await pdf.save());
    } catch (_) {
      // A missing font throws an Error, not an Exception.
      return const Result.error(AppException(AppError.pdfFailed));
    }
  }
}
