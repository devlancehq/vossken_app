// Regenerate with `dart run pigeon --input pigeons/messages.dart` from this
// package, then format lib/.
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'vossken_files',
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut: 'android/src/main/kotlin/com/vossken/files/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.vossken.files'),
    swiftOut: 'darwin/vossken_files/Sources/vossken_files/Messages.g.swift',
  ),
)
/// Fails with the name of a `FilesErrorCode`, without details.
@HostApi()
abstract class FilesHostApi {
  @async
  bool saveCopy(String sourcePath, String suggestedName, String mimeType);

  @async
  PickedCopyMessage? pickCopy(String destinationDirectory, int maxBytes);

  @async
  PickedFileMessage? pickInPlace();

  @async
  String beginRead(String handle);

  void endRead(String handle);

  @async
  bool delete(String handle);

  void release(String handle);
}

class PickedCopyMessage {
  PickedCopyMessage({required this.path, required this.name});

  String path;
  String name;
}

class PickedFileMessage {
  PickedFileMessage({
    required this.handle,
    required this.name,
    required this.canDelete,
  });

  String handle;
  String name;
  bool canDelete;
}
