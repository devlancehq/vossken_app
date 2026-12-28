import 'package:vossken_files/vossken_files.dart';

import '../../../domain/errors.dart';
import '../../../domain/models/emergency_kit/emergency_kit_document.dart';
import '../../../utils/bytes.dart';
import '../../../utils/result.dart';
import '../../services/emergency_kit_pdf_service.dart';
import '../../services/file_service.dart';
import '../../services/vault_path_service.dart';
import 'emergency_kit_repository.dart';

class EmergencyKitRepositoryLocal implements EmergencyKitRepository {
  EmergencyKitRepositoryLocal({
    required this._pdfService,
    required this._fileService,
    required this._vaultPathService,
    required this._files,
  });

  final EmergencyKitPdfService _pdfService;
  final FileService _fileService;
  final VaultPathService _vaultPathService;
  final VosskenFiles _files;

  @override
  Future<Result<bool>> savePdf(
    EmergencyKitDocument document, {
    required String suggestedName,
  }) async {
    switch (await _folder()) {
      case Error(:final error):
        return Result.error(error);
      case Ok(value: final folder):
        try {
          return await _savePdf(document, folder, suggestedName);
        } finally {
          await _fileService.deleteDirectory(folder);
        }
    }
  }

  @override
  Future<Result<void>> deleteLeftovers() async => switch (await _folder()) {
    Ok(value: final folder) => await _fileService.deleteDirectory(folder),
    Error(:final error) => Result.error(error),
  };

  Future<Result<String>> _folder() async =>
      switch (await _vaultPathService.cacheDirectory()) {
        Ok(:final value) => Result.ok('$value/emergency-kit'),
        Error(:final error) => Result.error(error),
      };

  Future<Result<bool>> _savePdf(
    EmergencyKitDocument document,
    String folder,
    String suggestedName,
  ) async {
    final path = '$folder/kit.pdf';
    if (await _fileService.createDirectory(folder) case Error(:final error)) {
      return Result.error(error);
    }
    switch (await _pdfService.render(document)) {
      case Error(:final error):
        return Result.error(error);
      case Ok(value: final pdf):
        final written = await _fileService.writeBytes(path, pdf);
        wipe(pdf);
        if (written case Error(:final error)) return Result.error(error);
    }
    try {
      return Result.ok(
        await _files.saveCopy(
          sourcePath: path,
          suggestedName: suggestedName,
          mimeType: 'application/pdf',
        ),
      );
    } on FilesException catch (e) {
      return Result.error(
        AppException(switch (e.code) {
          FilesErrorCode.unavailable ||
          FilesErrorCode.busy => AppError.filePickerUnavailable,
          FilesErrorCode.tooLarge => AppError.fileTooLarge,
          FilesErrorCode.failed => AppError.fileFailed,
        }),
      );
    }
  }
}
