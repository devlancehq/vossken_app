import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/item/field_draft.dart';
import 'package:vossken_app/domain/models/item/field_kind.dart';
import 'package:vossken_app/domain/models/item/field_value.dart';
import 'package:vossken_app/domain/models/password_strength/password_strength.dart';
import 'package:vossken_app/ui/item_edit/view_models/field_edit_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/fakes/repositories/auto_lock_repository_fake.dart';
import '../../../../testing/fakes/repositories/clipboard_repository_fake.dart';
import '../../../../testing/fakes/repositories/item_repository_fake.dart';
import '../../../../testing/fakes/repositories/key_file_repository_fake.dart';
import '../../../../testing/fakes/repositories/wallet_word_list_repository_fake.dart';

void main() {
  late AutoLockRepositoryFake autoLock;
  late KeyFileRepositoryFake keyFiles;

  setUp(() {
    autoLock = AutoLockRepositoryFake();
    keyFiles = KeyFileRepositoryFake();
  });

  FieldEditViewModel open(FieldKind kind, [FieldDraft? initial]) {
    final viewModel = FieldEditViewModel(
      autoLockRepository: autoLock,
      keyFileRepository: keyFiles,
      clipboardRepository: ClipboardRepositoryFake(),
      wordListRepository: WalletWordListRepositoryFake(),
      itemRepository: ItemRepositoryFake(),
      scanQrUseCase: AppFakes().scanQr,
      kind: kind,
      defaultLabel: 'Default',
      initial: initial,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  test('makes a field from the value, with the default name', () {
    final viewModel = open(FieldKind.email);
    expect(viewModel.isNew, isTrue);
    expect(viewModel.canSubmit, isFalse);
    viewModel
      ..setValue('a@b.c')
      ..setLabel(' ');
    expect(viewModel.canSubmit, isTrue);
    expect(
      viewModel.draft,
      const FieldDraft(
        kind: FieldKind.email,
        label: 'Default',
        value: FieldValue.text('a@b.c'),
      ),
    );
  });

  test('keeps the spaces of a value', () {
    final viewModel = open(FieldKind.password)..setValue(' a ');
    expect(viewModel.draft.value, const FieldValue.text(' a '));
  });

  test('edits a field', () {
    const field = FieldDraft(
      kind: FieldKind.text,
      id: '1',
      label: 'Project',
      value: FieldValue.text('a'),
      hidden: true,
    );
    final viewModel = open(FieldKind.text, field);
    expect(viewModel.isNew, isFalse);
    expect(viewModel.draft, field);
    viewModel
      ..setLabel('Name')
      ..setHidden(false);
    expect(viewModel.draft, field.copyWith(label: 'Name', hidden: false));
  });

  test('rates passwords only', () {
    final password = open(FieldKind.password);
    expect(password.strength, PasswordStrength.none);
    password.setValue('abc');
    expect(password.strength, PasswordStrength.tooShort);
    final pin = open(FieldKind.pin)..setValue('123');
    expect(pin.strength, PasswordStrength.none);
  });

  group('key', () {
    const file = KeyValue(value: 'text', fileName: 'id_ed25519');

    test('is saved as it was typed', () {
      final viewModel = open(FieldKind.key)..setValue('line 1\nline 2\n');
      expect(
        viewModel.draft.value,
        const FieldValue.key(value: 'line 1\nline 2\n'),
      );
    });

    test('comes from a file', () async {
      keyFiles.picked = const Result.ok(file);
      final viewModel = open(FieldKind.key)..setValue('typed');
      await viewModel.pickFile.execute();
      expect(autoLock.sheets, 1);
      expect(viewModel.canSubmit, isTrue);
      expect(viewModel.draft.value, file);

      // Cancelling keeps the file.
      keyFiles.picked = const Result.ok(null);
      await viewModel.pickFile.execute();
      expect(viewModel.file, file);

      viewModel.removeFile();
      expect(viewModel.value, '');
      expect(viewModel.canSubmit, isFalse);
    });

    test('says why a file was refused', () async {
      keyFiles.picked = const Result.error(
        AppException(AppError.fileTooLarge),
      );
      final viewModel = open(FieldKind.key)..setValue('typed');
      await viewModel.pickFile.execute();
      expect(viewModel.keyError, AppError.fileTooLarge);
      expect(viewModel.value, 'typed');
      viewModel.setValue('other');
      expect(viewModel.keyError, isNull);
    });

    test("can't be too long", () {
      final viewModel = open(FieldKind.key)..setValue('é' * maxKeyBytes);
      expect(viewModel.keyError, AppError.fileTooLarge);
      expect(viewModel.canSubmit, isFalse);
    });

    test('is edited where it came from', () {
      FieldEditViewModel edit(KeyValue value) => open(
        FieldKind.key,
        FieldDraft(kind: FieldKind.key, id: '1', label: 'Key', value: value),
      );
      expect(edit(file).file, file);
      expect(edit(const KeyValue(value: 'typed')).value, 'typed');
    });
  });

  test('needs every wallet word', () {
    final viewModel = open(FieldKind.walletWords);
    final words = viewModel.words!;
    words.setWord(0, 'orbit');
    expect(viewModel.canSubmit, isFalse);
    words.setWord(0, List.filled(12, 'orbit').join(' '));
    expect(viewModel.canSubmit, isTrue);
    expect(viewModel.draft.value, FieldValue.text(words.value));
    expect(open(FieldKind.walletWords, viewModel.draft).words!.count, 12);
  });

  test('counts every change as activity', () {
    open(FieldKind.text)
      ..setLabel('a')
      ..setValue('b');
    expect(autoLock.activities, 2);
  });
}
