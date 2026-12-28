import 'dart:convert';

import '../../../data/repositories/clipboard/clipboard_repository.dart';
import '../../../data/repositories/item/item_repository.dart';
import '../../../utils/result.dart';
import '../../models/item/field_part_name.dart';

/// Copies one value to the clipboard as sensitive.
class ItemCopyUseCase {
  const ItemCopyUseCase({
    required this._itemRepository,
    required this._clipboardRepository,
  });

  final ItemRepository _itemRepository;
  final ClipboardRepository _clipboardRepository;

  Future<Result<void>> copyPart(
    String itemId,
    String fieldId,
    FieldPartName part,
  ) async => switch (await _itemRepository.copy(itemId, fieldId, part)) {
    Ok(:final value) => await _clipboardRepository.copySensitive(
      utf8.encode(value),
    ),
    Error(:final error) => Result.error(error),
  };

  /// Copies the current 2FA code, never the setup key.
  Future<Result<void>> copyTotpCode(String itemId, String fieldId) async =>
      switch (await _itemRepository.totpCode(itemId, fieldId)) {
        Ok(:final value) => await _clipboardRepository.copySensitive(
          utf8.encode(value.code),
        ),
        Error(:final error) => Result.error(error),
      };
}
