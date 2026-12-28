import '../../../data/repositories/item/item_repository.dart';
import '../../../domain/models/folder/selection_counts.dart';
import '../../../utils/command.dart';

/// Deletes folders and items with everything inside, after a look at what that
/// is.
class SelectionDeleteViewModel {
  SelectionDeleteViewModel({required ItemRepository itemRepository})
    : check = Command1(itemRepository.previewDelete),
      delete = Command1(itemRepository.deleteSelection);

  /// What [delete] would remove, by the selected ids.
  final Command1<SelectionCounts, List<String>> check;
  final Command1<SelectionCounts, List<String>> delete;

  void dispose() {
    check.dispose();
    delete.dispose();
  }
}
