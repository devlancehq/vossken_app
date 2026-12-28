import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/emergency_kit/emergency_kit_repository_local.dart';
import 'package:vossken_app/data/services/emergency_kit_pdf_service.dart';
import 'package:vossken_app/data/services/file_service.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/emergency_kit/emergency_kit_document.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_files/vossken_files.dart';

import '../../../../testing/fakes/vault_path_service_fake.dart';

void main() {
  const document = EmergencyKitDocument(
    title: 'Emergency Kit',
    created: 'Made today',
    lead: 'Keep it safe.',
    secretKeyLabel: 'Secret Key',
    secretKey: 'V1-TEST',
    notes: [],
  );
  late VaultPathServiceFake paths;
  late _FilesFake files;
  late _PdfServiceFake pdfService;
  late EmergencyKitRepositoryLocal repository;

  setUp(() {
    final directory = Directory.systemTemp.createTempSync('emergency_kit');
    addTearDown(() => directory.deleteSync(recursive: true));
    paths = VaultPathServiceFake(directory.path);
    files = _FilesFake();
    pdfService = _PdfServiceFake();
    repository = EmergencyKitRepositoryLocal(
      pdfService: pdfService,
      fileService: const FileService(),
      vaultPathService: paths,
      files: files,
    );
  });

  Future<Result<bool>> save() =>
      repository.savePdf(document, suggestedName: 'Kit.pdf');

  void expectNothingLeft() {
    final cache = Directory(paths.cachePath);
    if (cache.existsSync()) expect(cache.listSync(), isEmpty);
  }

  for (final saved in [true, false]) {
    test(saved ? 'saves a copy' : 'the user cancels', () async {
      files.answer = () => saved;
      expect(
        await save(),
        isA<Ok<bool>>().having((ok) => ok.value, 'value', saved),
      );
      expect(files.content, [1, 2, 3]);
      expect(files.name, 'Kit.pdf');
      expect(files.mimeType, 'application/pdf');
      expect(pdfService.pdf, everyElement(0));
      expectNothingLeft();
    });
  }

  for (final (code, error) in [
    (FilesErrorCode.unavailable, AppError.filePickerUnavailable),
    (FilesErrorCode.busy, AppError.filePickerUnavailable),
    (FilesErrorCode.tooLarge, AppError.fileTooLarge),
    (FilesErrorCode.failed, AppError.fileFailed),
  ]) {
    test('the picker fails with ${code.name}', () async {
      files.answer = () => throw FilesException(code);
      expect(await save(), _error(error));
      expectNothingLeft();
    });
  }

  test('a PDF that can not be made shows no picker', () async {
    pdfService.fails = true;
    expect(await save(), _error(AppError.pdfFailed));
    expect(files.content, isNull);
    expectNothingLeft();
  });

  test('without a cache folder nothing is made', () async {
    paths.fails = true;
    expect(await save(), _error(AppError.storageUnavailable));
    expect(files.content, isNull);
  });

  test('deletes what an interrupted save left', () async {
    files.answer = () {
      Directory(paths.cachePath).renameSync('${paths.root}/interrupted');
      return true;
    };
    await save();
    Directory('${paths.root}/interrupted').renameSync(paths.cachePath);
    expect(Directory(paths.cachePath).listSync(), isNotEmpty);

    expect(await repository.deleteLeftovers(), isA<Ok<void>>());
    expectNothingLeft();
  });
}

Matcher _error(AppError error) => isA<Error<Object?>>().having(
  (result) => (result.error as AppException).error,
  'error',
  error,
);

class _PdfServiceFake implements EmergencyKitPdfService {
  final pdf = Uint8List.fromList([1, 2, 3]);
  bool fails = false;

  @override
  Future<Result<Uint8List>> render(EmergencyKitDocument document) async =>
      fails
      ? const Result.error(AppException(AppError.pdfFailed))
      : Result.ok(pdf);
}

class _FilesFake implements VosskenFiles {
  bool Function() answer = () => true;
  List<int>? content;
  String? name;
  String? mimeType;

  @override
  Future<bool> saveCopy({
    required String sourcePath,
    required String suggestedName,
    String mimeType = 'application/octet-stream',
  }) async {
    content = File(sourcePath).readAsBytesSync();
    name = suggestedName;
    this.mimeType = mimeType;
    return answer();
  }

  @override
  Object? noSuchMethod(Invocation invocation) =>
      super.noSuchMethod(invocation);
}
