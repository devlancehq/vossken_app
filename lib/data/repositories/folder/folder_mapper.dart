import 'package:vossken_core/vossken_core.dart';

import '../../../domain/models/folder/folder.dart';
import '../../../domain/models/folder/folder_tree.dart';
import '../../../domain/models/folder/record_counts.dart';
import '../../services/core_json.dart';

FolderTree folderTreeFromJson(Json json) => FolderTree(
  folders: [for (final folder in list(json['folders'])) _folder(map(folder))],
);

Folder _folder(Json json) => Folder(
  id: str(json, 'id'),
  name: str(json, 'name'),
  parentId: optStr(json, 'parentId'),
  depth: integer(json, 'depth'),
  items: integer(json, 'items'),
  allItems: integer(json, 'allItems'),
  rev: str(json, 'rev'),
);

String folderIdFromJson(Json json) => str(json, 'id');

RecordCounts recordCountsFromJson(Json json) => RecordCounts(
  folders: integer(json, 'folders'),
  items: integer(json, 'items'),
);
