import 'dart:io';
import 'dart:typed_data';

import '../../domain/errors.dart';
import '../../utils/result.dart';

/// Files in the app's own folders. The vault file belongs to the core and is
/// never read or written here. Errors never hold a path, which can contain a
/// user name.
class FileService {
  const FileService();

  Future<Result<bool>> exists(String path) => _run(() => File(path).exists());

  /// Succeeds if there is no file.
  Future<Result<void>> deleteFile(String path) => _run(() async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  });

  /// The file's text, or null if there is no file. Fails with
  /// `fileTooLarge` above [maxBytes].
  Future<Result<String?>> readString(String path, {required int maxBytes}) =>
      _run(() async {
        final file = File(path);
        if (!await file.exists()) return null;
        await _checkSize(file, maxBytes);
        return file.readAsString();
      });

  /// Replaces the file in one step, so it is never half-written.
  Future<Result<void>> writeStringAtomic(String path, String content) =>
      _run(() async {
        final temp = File('$path.tmp');
        try {
          await temp.writeAsString(content, flush: true);
          await temp.rename(path);
        } finally {
          if (await temp.exists()) await temp.delete();
        }
      });

  /// Fails with `fileTooLarge` above [maxBytes].
  Future<Result<Uint8List>> readBytes(String path, {required int maxBytes}) =>
      _run(() async {
        final file = File(path);
        await _checkSize(file, maxBytes);
        return file.readAsBytes();
      });

  /// A failed write leaves no file behind.
  Future<Result<void>> writeBytes(String path, List<int> bytes) =>
      _run(() async {
        final file = File(path);
        try {
          await file.writeAsBytes(bytes, flush: true);
        } on Exception {
          if (await file.exists()) await file.delete();
          rethrow;
        }
      });

  Future<Result<void>> createDirectory(String path) => _run(() async {
    await Directory(path).create(recursive: true);
  });

  /// Deletes [path] and everything in it. Succeeds if there is none.
  Future<Result<void>> deleteDirectory(String path) => _run(() async {
    final directory = Directory(path);
    try {
      if (await directory.exists()) await directory.delete(recursive: true);
    } on FileSystemException {
      // Something else can add or remove a file in the middle of it.
      if (await directory.exists()) await directory.delete(recursive: true);
    }
  });

  static Future<void> _checkSize(File file, int maxBytes) async {
    if (await file.length() > maxBytes) {
      throw const AppException(AppError.fileTooLarge);
    }
  }

  static Future<Result<T>> _run<T>(Future<T> Function() body) async {
    try {
      return Result.ok(await body());
    } on AppException catch (e) {
      return Result.error(e);
    } on Exception {
      return const Result.error(AppException(AppError.storageUnavailable));
    }
  }
}
