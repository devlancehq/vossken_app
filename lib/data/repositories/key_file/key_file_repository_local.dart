import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:vossken_files/vossken_files.dart';

import '../../../domain/errors.dart';
import '../../../domain/models/item/field_value.dart';
import '../../../domain/models/item/key_encoding.dart';
import '../../../utils/bytes.dart';
import '../../../utils/result.dart';
import '../../services/file_service.dart';
import '../../services/vault_path_service.dart';
import 'key_file_repository.dart';

class KeyFileRepositoryLocal implements KeyFileRepository {
  KeyFileRepositoryLocal({
    required this._files,
    required this._fileService,
    required this._vaultPathService,
  });

  static const folder = 'vossken-key';

  final VosskenFiles _files;
  final FileService _fileService;
  final VaultPathService _vaultPathService;

  @override
  Future<Result<void>> deleteLeftovers() async => switch (await _folder()) {
    Ok(:final value) => await _fileService.deleteDirectory(value),
    Error(:final error) => Result.error(error),
  };

  Future<Result<String>> _folder() async =>
      switch (await _vaultPathService.cacheDirectory()) {
        Ok(:final value) => Result.ok('$value/$folder'),
        Error(:final error) => Result.error(error),
      };

  /// Runs [body] with an empty folder that is deleted afterwards.
  Future<Result<T>> _inFolder<T>(
    Future<Result<T>> Function(String directory) body,
  ) async {
    final String directory;
    switch (await _folder()) {
      case Error(:final error):
        return Result.error(error);
      case Ok(:final value):
        directory = value;
    }
    try {
      final created = await _fileService.createDirectory(directory);
      if (created case Error(:final error)) return Result.error(error);
      return await body(directory);
    } on FilesException catch (e) {
      return Result.error(
        AppException(switch (e.code) {
          FilesErrorCode.unavailable ||
          FilesErrorCode.busy => AppError.filePickerUnavailable,
          FilesErrorCode.tooLarge => AppError.fileTooLarge,
          FilesErrorCode.failed => AppError.fileFailed,
        }),
      );
    } finally {
      await _fileService.deleteDirectory(directory);
    }
  }

  @override
  Future<Result<bool>> save(KeyValue key) => _inFolder((directory) async {
    final Uint8List bytes;
    try {
      bytes = switch (key.encoding) {
        KeyEncoding.text => utf8.encode(key.value),
        KeyEncoding.base64 => base64.decode(key.value),
      };
    } on FormatException {
      return const Result.error(AppException(AppError.fileFailed));
    }
    final path = '$directory/key';
    final written = await _fileService.writeBytes(path, bytes);
    wipe(bytes);
    if (written case Error(:final error)) return Result.error(error);
    return Result.ok(
      await _files.saveCopy(
        sourcePath: path,
        suggestedName: safeFileName(key.fileName),
      ),
    );
  });

  @override
  Future<Result<KeyValue?>> pick() => _inFolder((directory) async {
    final copy = await _files.pickCopy(
      destinationDirectory: directory,
      maxBytes: maxKeyBytes,
    );
    if (copy == null) return const Result.ok(null);
    return _read(copy);
  });

  Future<Result<KeyValue?>> _read(PickedCopy copy) async {
    switch (await _fileService.readBytes(copy.path, maxBytes: maxKeyBytes)) {
      case Error(:final error):
        return Result.error(error);
      case Ok(value: final bytes):
        if (bytes.isEmpty) {
          return const Result.error(AppException(AppError.fileEmpty));
        }
        final text = _textOf(bytes);
        final key = KeyValue(
          value: text ?? base64.encode(bytes),
          encoding: text == null ? KeyEncoding.base64 : KeyEncoding.text,
          fileName: safeFileName(copy.name),
        );
        wipe(bytes);
        // Base64 is longer than the file.
        return key.value.length > maxKeyBytes
            ? const Result.error(AppException(AppError.fileTooLarge))
            : Result.ok(key);
    }
  }

  /// Null if [bytes] aren't plain text.
  static String? _textOf(Uint8List bytes) {
    try {
      final text = utf8.decode(bytes);
      return text.isEmpty || text.contains('\u0000') ? null : text;
    } on FormatException {
      return null;
    }
  }

  /// [name] as the core accepts it: no folders, no control characters and at
  /// most 255 bytes.
  @visibleForTesting
  static String safeFileName(String name) {
    final safe = StringBuffer();
    var length = 0;
    for (final rune in name.replaceAll(_unsafe, '_').runes) {
      final character = String.fromCharCode(rune);
      length += utf8.encode(character).length;
      if (length > 255) break;
      safe.write(character);
    }
    final result = '$safe'.trim();
    return const {'', '.', '..'}.contains(result) ? 'key' : result;
  }

  static final _unsafe = RegExp(r'[/\\\x00-\x1f\x7f-\x9f]');
}
