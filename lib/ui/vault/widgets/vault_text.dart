import '../../../domain/models/item/item_summary.dart';
import '../../../l10n/l10n.dart';

/// What a folder holds directly, such as "2 folders · 1 item".
String contentsText(
  AppLocalizations l10n, {
  required int folders,
  required int items,
}) => [
  if (folders > 0) l10n.folderCount(folders),
  if (items > 0 || folders == 0) l10n.itemCount(items),
].join(' · ');

extension ItemSummaryText on ItemSummary {
  String title(AppLocalizations l10n) =>
      unsupported ? l10n.itemUnsupportedTitle : name;

  /// Null when there is nothing to show.
  String? details(AppLocalizations l10n) {
    if (unsupported) return l10n.itemUnsupportedSubtitle;
    return subtitle.isEmpty ? null : subtitle;
  }
}
