import '../../../domain/errors.dart';
import '../../../domain/models/folder/folder_deletion.dart';
import '../../../l10n/l10n.dart';
import '../../core/error_text.dart';
import '../view_models/folder_name_viewmodel.dart';

extension FolderNameProblemText on FolderNameProblem {
  String text(AppLocalizations l10n, {required bool atTopLevel}) =>
      switch (this) {
        FolderNameTaken(:final name) =>
          atTopLevel
              ? l10n.folderNameTakenAtTop(name)
              : l10n.folderNameTaken(name),
        FolderNameTooLong() => l10n.folderNameTooLong,
        FolderNotSaved(
          error: VosskenException(error: VosskenError.notFound),
        ) =>
          l10n.folderGone,
        FolderNotSaved(:final error) => errorText(l10n, error),
      };
}

extension FolderDeletionText on FolderDeletion {
  static const _maxNames = 5;

  String title(AppLocalizations l10n) => isEmptyFolder
      ? l10n.folderDeleteTitle(name)
      : l10n.folderDeleteAllTitle(name);

  /// Such as "Servers, Staging".
  String get names => [
    ...folderNames.take(_maxNames),
    if (folderNames.length > _maxNames) '…',
  ].join(', ');

  /// Such as "2 folders and 4 items".
  String contents(AppLocalizations l10n, {bool withNames = false}) {
    final count = l10n.folderCount(folderNames.length);
    final folders = withNames ? '$count ($names)' : count;
    return items == 0
        ? folders
        : l10n.folderContentsAnd(folders, l10n.itemCount(items));
  }

  String text(AppLocalizations l10n) => isEmptyFolder
      ? l10n.folderDeleteEmptyText
      : l10n.folderDeleteText(contents(l10n, withNames: true));
}
