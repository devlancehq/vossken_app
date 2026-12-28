import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/item/field_kind.dart';
import 'package:vossken_app/domain/models/item/field_value.dart';
import 'package:vossken_app/domain/models/item/item_field.dart';
import 'package:vossken_app/domain/models/item/key_encoding.dart';
import 'package:vossken_app/domain/models/item/vault_item.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/ui/item_details/view_models/item_details_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/item_samples.dart';

void main() {
  late AppFakes fakes;

  setUp(() => fakes = AppFakes()..unlock());

  final password = ItemSamples.hidden(FieldKind.password, 'Password');
  final words = ItemSamples.words(12);
  final totp = ItemSamples.totp();

  Future<ItemDetailsViewModel> open(List<ItemField> fields) async {
    for (final field in fields) {
      if (field.hidden) fakes.items.secrets[field.id] = 'secret';
    }
    fakes.items.seed([ItemSamples.item(fields)]);
    final viewModel = fakes.itemDetails('item');
    addTearDown(viewModel.dispose);
    await pumpEventQueue();
    return viewModel;
  }

  Matcher failure(AppError error) => isA<Error<void>>().having(
    (result) => result.error,
    'error',
    isA<AppException>().having((e) => e.error, 'error', error),
  );

  test('reads the item and its folder', () async {
    final work = switch (await fakes.folders.add('Work', null)) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };
    fakes.items.seed([
      ItemSamples.item([password], folderId: work),
    ]);
    final viewModel = fakes.itemDetails('item');
    addTearDown(viewModel.dispose);
    await pumpEventQueue();
    expect(viewModel.item!.name, 'Hetzner Cloud API');
    expect(viewModel.folderPath, ['Work']);
    expect(viewModel.isGone, isFalse);
  });

  test('shows and hides a value on a protected screen', () async {
    final viewModel = await open([password]);
    expect(viewModel.valueOf(password), isNull);
    expect(fakes.screen.holders, 0);

    await viewModel.toggle.execute(password);
    expect(viewModel.valueOf(password), 'secret');
    expect(fakes.screen.holders, 1);

    await viewModel.toggle.execute(password);
    expect(viewModel.valueOf(password), isNull);
    expect(fakes.screen.holders, 0);
  });

  test('keeps a value hidden while the screen is not protected', () async {
    final viewModel = await open([password]);
    fakes.screen.failProtect = true;
    await viewModel.toggle.execute(password);
    expect(
      viewModel.toggle.result,
      failure(AppError.screenProtectionFailed),
    );
    expect(viewModel.isRevealed(password), isFalse);

    fakes.screen
      ..failProtect = false
      ..isCaptured = true;
    await viewModel.toggle.execute(password);
    expect(viewModel.toggle.result, failure(AppError.screenCaptured));
    expect(viewModel.isRevealed(password), isFalse);
    expect(fakes.screen.holders, 0);
  });

  test('releases the screen when a value cannot be read', () async {
    final viewModel = await open([password]);
    fakes.items.failNext['reveal'] = const AppException(
      AppError.storageUnavailable,
    );
    await viewModel.toggle.execute(password);
    expect(viewModel.toggle.result, isA<Error<void>>());
    expect(fakes.screen.holders, 0);
  });

  for (final (name, act) in <(String, void Function())>[
    ('is recorded', () => fakes.screen.isCaptured = true),
    ('is locked', () => fakes.session.state = VaultState.locked),
    (
      'gets a changed item',
      () => fakes.items.seed([
        ItemSamples.item([password], rev: '2'),
      ]),
    ),
  ]) {
    test('hides everything when the app $name', () async {
      final viewModel = await open([password]);
      await viewModel.toggle.execute(password);
      expect(viewModel.isRevealed(password), isTrue);
      act();
      await pumpEventQueue();
      expect(viewModel.isRevealed(password), isFalse);
      expect(fakes.screen.holders, 0);
    });
  }

  test('releases the screen when it is closed', () async {
    fakes.items.seed([
      ItemSamples.item([password]),
    ]);
    final viewModel = fakes.itemDetails('item');
    await pumpEventQueue();
    await viewModel.toggle.execute(password);
    viewModel.dispose();
    expect(fakes.screen.holders, 0);

    final closing = fakes.itemDetails('item');
    await pumpEventQueue();
    final toggled = closing.toggle.execute(password);
    closing.dispose();
    await toggled;
    expect(fakes.screen.holders, 0);
  });

  testWidgets('hides wallet words after a while', (tester) async {
    final viewModel = await tester.runAsync(() => open([words]));
    await viewModel!.toggle.execute(words);
    expect(viewModel.valueOf(words), 'secret');
    expect(viewModel.hidesIn(words), 60);
    await tester.pump(const Duration(seconds: 20));
    expect(viewModel.hidesIn(words), 40);
    await tester.pump(const Duration(seconds: 41));
    expect(viewModel.valueOf(words), isNull);
    expect(viewModel.hidesIn(words), isNull);
    expect(fakes.screen.holders, 0);
  });

  testWidgets('keeps a 2FA code up to date', (tester) async {
    fakes.items.seed([
      ItemSamples.item([totp]),
    ]);
    final viewModel = fakes.itemDetails('item');
    await tester.pump();
    await viewModel.toggle.execute(totp);
    expect(viewModel.valueOf(totp), '481093');
    expect(viewModel.codeChangesIn(totp), inInclusiveRange(1, 30));

    fakes.items.totp = '222222';
    await tester.pump(const Duration(seconds: 31));
    await tester.pump();
    expect(viewModel.valueOf(totp), '222222');

    fakes.items.failNext['totpCode'] = const AppException(
      AppError.storageUnavailable,
    );
    await tester.pump(const Duration(seconds: 31));
    await tester.pump();
    expect(viewModel.valueOf(totp), isNull);
    // Stops the countdown.
    viewModel.dispose();
  });

  testWidgets('copies a value and tells so for a moment', (tester) async {
    fakes.items
      ..secrets['Password'] = 'secret'
      ..seed([
        ItemSamples.item([password, totp]),
      ]);
    final viewModel = fakes.itemDetails('item');
    await tester.pump();
    await viewModel.copy.execute(password);
    expect(fakes.clipboard.sensitive, 'secret');
    expect(viewModel.isCopied(password), isTrue);
    expect(viewModel.isRevealed(password), isFalse);
    await tester.pump(const Duration(seconds: 3));
    expect(viewModel.isCopied(password), isFalse);

    await viewModel.copy.execute(totp);
    expect(fakes.clipboard.sensitive, '481093');
    expect(viewModel.isCopied(totp), isTrue);
    viewModel.dispose();
  });

  test('knows what can be done with a field', () async {
    final email = ItemSamples.visible(FieldKind.email, 'Email', 'a@b.nl');
    final empty = ItemSamples.visible(FieldKind.text, 'Text', '');
    final typed = ItemSamples.key('Typed');
    final file = ItemSamples.key('File', fileName: 'id_ed25519');
    final binary = ItemSamples.key('Binary', encoding: KeyEncoding.base64);
    final passkey = ItemSamples.passkey();
    final unknown = ItemSamples.unknown();
    final fields = [
      email,
      empty,
      password,
      typed,
      file,
      binary,
      words,
      totp,
      passkey,
      unknown,
    ];
    final viewModel = await open(fields);
    expect(fields.where(viewModel.canReveal), [password, typed, words, totp]);
    expect(fields.where(viewModel.canCopy), [
      email,
      password,
      typed,
      file,
      totp,
    ]);
    expect(fields.where(viewModel.canSaveFile), [file, binary]);
    expect(fields.where(viewModel.isEmpty), [empty]);
    expect(viewModel.valueOf(email), 'a@b.nl');
    expect(viewModel.valueOf(file), 'id_ed25519');
    expect(viewModel.valueOf(passkey), 'alice-dev · github.com');
    expect(viewModel.valueOf(unknown), isNull);
  });

  test('opens only web links', () async {
    ItemField url(String value) =>
        ItemSamples.visible(FieldKind.url, 'URL', value);
    final viewModel = await open([url('')]);
    String? link(String value) => viewModel.linkOf(url(value))?.toString();
    expect(link('https://github.com/a'), 'https://github.com/a');
    expect(link(' github.com '), 'https://github.com');
    expect(link('localhost:8080'), 'https://localhost:8080');
    expect(link('javascript:alert(1)'), isNull);
    expect(link('file:///etc/passwd'), isNull);
    expect(link(''), isNull);

    await viewModel.openLink.execute(url('github.com'));
    expect(fakes.links.opened, [Uri.parse('https://github.com')]);
    await viewModel.openLink.execute(url('file:///x'));
    expect(viewModel.openLink.result, failure(AppError.linkNotOpened));
  });

  test('saves a key as the file it came from', () async {
    final binary = ItemSamples.key(
      'Key',
      fileName: 'store.jks',
      encoding: KeyEncoding.base64,
    );
    final viewModel = await open([binary]);
    final value = base64.encode([1, 2]);
    fakes.items.secrets['Key'] = value;
    await viewModel.saveFile.execute(binary);
    expect(fakes.autoLock.sheets, 1);
    expect(
      fakes.keyFiles.saved.single,
      KeyValue(
        value: value,
        encoding: KeyEncoding.base64,
        fileName: 'store.jks',
      ),
    );
  });

  test('duplicates the item', () async {
    final viewModel = await open([password]);
    fakes.items.skippedPasskeys = 1;
    await viewModel.duplicate.execute('Copy');
    final result = viewModel.duplicate.result!;
    expect(result.valueOrNull?.id, 'item-copy');
    expect(result.valueOrNull?.isComplete, isFalse);
  });

  test('is gone after a delete, here or elsewhere', () async {
    var viewModel = await open([password]);
    await viewModel.delete.execute();
    expect(viewModel.isGone, isTrue);

    viewModel = await open([password]);
    await fakes.items.delete('item', '1');
    await pumpEventQueue();
    expect(viewModel.isGone, isTrue);
  });

  test('stays when the delete fails', () async {
    final viewModel = await open([password]);
    fakes.items.failNext['deleteItem'] = const AppException(
      AppError.storageUnavailable,
    );
    await viewModel.delete.execute();
    expect(viewModel.isGone, isFalse);
    expect(viewModel.delete.result, isA<Error<void>>());
  });

  test('deletes only the passkey', () async {
    final passkey = ItemSamples.passkey();
    final viewModel = await open([
      ItemSamples.visible(FieldKind.email, 'Email', 'a@b.nl'),
      password,
      totp,
      passkey,
      ItemSamples.unknown(),
    ]);
    await viewModel.removeReadOnly.execute(passkey);
    await pumpEventQueue();
    final draft = fakes.items.updated.single;
    expect(draft.isValid(isNew: false), isTrue);
    expect(draft.removeReadOnly, [passkey.id]);
    expect(draft.fields.map((f) => f.id), ['Email', 'Password', '2FA code']);
    expect(draft.fields.map((f) => f.value).toSet(), {
      const FieldValue.keep(),
    });
    expect(viewModel.item!.field(passkey.id), isNull);
    expect(viewModel.item!.fields, hasLength(4));

    // It is gone already.
    await viewModel.removeReadOnly.execute(passkey);
    expect(viewModel.removeReadOnly.result, isA<Ok<void>>());
    expect(fakes.items.updated, hasLength(1));
  });

  test('removes only the linked app', () async {
    final link = ItemSamples.appLink();
    final viewModel = await open([password, ItemSamples.passkey(), link]);
    expect(viewModel.valueOf(link), 'com.github.android');
    expect(viewModel.canCopy(link), isTrue);
    await viewModel.removeReadOnly.execute(link);
    expect(fakes.items.updated.single.removeReadOnly, [link.id]);
  });

  test('keeps the passkey when deleting it fails', () async {
    final passkey = ItemSamples.passkey();
    final viewModel = await open([passkey]);
    fakes.items.failNext['updateItem'] = const AppException(
      AppError.storageUnavailable,
    );
    await viewModel.removeReadOnly.execute(passkey);
    expect(viewModel.removeReadOnly.result, isA<Error<void>>());
    expect(viewModel.item!.field(passkey.id), isNotNull);
  });

  test('tells when the item cannot be read', () async {
    fakes.items.failNext['getItem'] = const AppException(
      AppError.storageUnavailable,
    );
    final viewModel = await open([password]);
    expect(viewModel.load.result, isA<Error<void>>());
    await viewModel.load.execute();
    expect(viewModel.item, isA<VaultItem>());
  });
}

extension<T> on Result<T> {
  T? get valueOrNull => switch (this) {
    Ok(:final value) => value,
    Error() => null,
  };
}
