import '../../../domain/models/folder/folder.dart';
import '../../../l10n/l10n.dart';
import '../../vault/widgets/vault_text.dart';
import '../view_models/search_viewmodel.dart';

/// Where [folder] is and what it holds, such as "Work › Clients · 3 items".
String foundFolderText(
  AppLocalizations l10n,
  SearchViewModel viewModel,
  Folder folder,
) {
  final path = viewModel.parentPathOf(folder);
  return [
    if (path.isNotEmpty) path.join(' › '),
    contentsText(
      l10n,
      folders: viewModel.subfolderCount(folder.id),
      items: folder.items,
    ),
  ].join(' · ');
}
