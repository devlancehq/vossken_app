import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/item/item_repository.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/item/field_part_name.dart';
import 'package:vossken_app/domain/models/item/totp_code.dart';
import 'package:vossken_app/domain/use_cases/item/item_copy_use_case.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/repositories/clipboard_repository_fake.dart';

class _Items extends Fake implements ItemRepository {
  bool fails = false;

  Result<T> _end<T>(T value) => fails
      ? const Result.error(VosskenException(VosskenError.locked, 'Test'))
      : Result.ok(value);

  @override
  Future<Result<String>> copy(
    String itemId,
    String fieldId,
    FieldPartName part,
  ) async => _end('$itemId/$fieldId/${part.name}');

  @override
  Future<Result<TotpCode>> totpCode(String itemId, String fieldId) async =>
      _end(const TotpCode(code: '123456', remaining: 9));
}

void main() {
  late _Items items;
  late ClipboardRepositoryFake clipboard;
  late ItemCopyUseCase useCase;

  setUp(() {
    items = _Items();
    clipboard = ClipboardRepositoryFake();
    useCase = ItemCopyUseCase(
      itemRepository: items,
      clipboardRepository: clipboard,
    );
  });

  test('copies one part as sensitive', () async {
    await useCase.copyPart('i', 'f', FieldPartName.secret);
    expect(clipboard.sensitive, 'i/f/secret');
  });

  test('copies the 2FA code', () async {
    await useCase.copyTotpCode('i', 'f');
    expect(clipboard.sensitive, '123456');
  });

  test('copies nothing when the vault refuses', () async {
    items.fails = true;
    expect(
      await useCase.copyPart('i', 'f', FieldPartName.value),
      isA<Error<void>>(),
    );
    expect(await useCase.copyTotpCode('i', 'f'), isA<Error<void>>());
    expect(clipboard.sensitive, isNull);
  });
}
