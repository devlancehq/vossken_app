import 'package:freezed_annotation/freezed_annotation.dart';

part 'folder_deletion.freezed.dart';

/// What deleting a folder removes.
@freezed
abstract class FolderDeletion with _$FolderDeletion {
  const factory FolderDeletion({
    required String name,

    /// The folder itself, then every folder inside.
    required List<String> folderNames,

    /// Items in all of these folders.
    required int items,
  }) = _FolderDeletion;

  const FolderDeletion._();

  bool get isEmptyFolder => folderNames.length == 1 && items == 0;
}
