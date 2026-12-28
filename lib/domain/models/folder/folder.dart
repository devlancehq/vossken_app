import 'package:freezed_annotation/freezed_annotation.dart';

part 'folder.freezed.dart';

@freezed
abstract class Folder with _$Folder {
  const factory Folder({
    required String id,
    required String name,

    /// Null at the top level.
    required String? parentId,

    /// 0 at the top level.
    required int depth,

    /// Items directly in this folder.
    required int items,

    /// Items in this folder and in every folder below it.
    required int allItems,

    required String rev,
  }) = _Folder;
}
