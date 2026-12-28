/// The system's file pickers.
library;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';

import 'src/messages.g.dart';

enum FilesErrorCode {
  /// There is no window to show a picker on.
  unavailable,

  /// Another picker is open.
  busy,

  /// The file is larger than the limit. Nothing was kept.
  tooLarge,

  /// Reading or writing failed. No partial copy was kept.
  failed,
}

class FilesException implements Exception {
  const FilesException(this.code);

  final FilesErrorCode code;

  @override
  String toString() => 'FilesException(${code.name})';
}

/// A copy of a file the user picked.
class PickedCopy {
  const PickedCopy({required this.path, required this.name});

  final String path;

  /// The picked file's own name. The copy has another one.
  final String name;
}

/// A file the user picked to be read where it is.
class PickedFile {
  const PickedFile({
    required this.handle,
    required this.name,
    required this.canDelete,
  });

  /// Stands for the file in later calls. Not a path.
  final String handle;

  final String name;

  /// Whether [VosskenFiles.delete] can be offered.
  final bool canDelete;
}

class VosskenFiles {
  VosskenFiles({@visibleForTesting FilesHostApi? api})
    : _api = api ?? FilesHostApi();

  final FilesHostApi _api;

  /// Lets the user save a copy of [sourcePath]. False if they cancelled.
  Future<bool> saveCopy({
    required String sourcePath,
    required String suggestedName,
    String mimeType = 'application/octet-stream',
  }) => _guard(() => _api.saveCopy(sourcePath, suggestedName, mimeType));

  /// Copies a file the user picks into [destinationDirectory] under a fixed
  /// name, or returns null if they cancelled.
  Future<PickedCopy?> pickCopy({
    required String destinationDirectory,
    required int maxBytes,
  }) => _guard(() async {
    final copy = await _api.pickCopy(destinationDirectory, maxBytes);
    return copy == null ? null : PickedCopy(path: copy.path, name: copy.name);
  });

  /// Lets the user pick a file without copying it, or null if they cancelled.
  /// Releases the file picked before.
  Future<PickedFile?> pickInPlace() => _guard(() async {
    final file = await _api.pickInPlace();
    if (file == null) return null;
    return PickedFile(
      handle: file.handle,
      name: file.name,
      canDelete: file.canDelete,
    );
  });

  /// Opens a picked file for reading: an absolute path, or `fd:<n>` on
  /// Android. Always pair it with [endRead].
  Future<String> beginRead(String handle) =>
      _guard(() => _api.beginRead(handle));

  Future<void> endRead(String handle) => _guard(() => _api.endRead(handle));

  /// Deletes the picked file. False if the system didn't allow it.
  Future<bool> delete(String handle) => _guard(() => _api.delete(handle));

  /// Gives up access to the picked file.
  Future<void> release(String handle) => _guard(() => _api.release(handle));

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException catch (e) {
      throw FilesException(
        FilesErrorCode.values.asNameMap()[e.code] ?? FilesErrorCode.failed,
      );
    }
  }
}
