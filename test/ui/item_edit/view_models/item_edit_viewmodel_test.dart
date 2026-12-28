import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/item/field_draft.dart';
import 'package:vossken_app/domain/models/item/field_kind.dart';
import 'package:vossken_app/domain/models/item/field_part_name.dart';
import 'package:vossken_app/domain/models/item/field_value.dart';
import 'package:vossken_app/domain/models/item/item_draft.dart';
import 'package:vossken_app/domain/models/item/item_icon.dart';
import 'package:vossken_app/domain/models/item/key_encoding.dart';
import 'package:vossken_app/ui/item_edit/view_models/item_edit_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/item_samples.dart';

void main() {
  late AppFakes fakes;

  setUp(() => fakes = AppFakes()..unlock());

  FieldDraft field(FieldKind kind, String text) =>
      FieldDraft(kind: kind, label: kind.name, value: FieldValue.text(text));
  final email = field(FieldKind.email, 'a@b.c');
  final password = field(FieldKind.password, 'secret');
  final note = field(FieldKind.note, 'note');

  ItemEditViewModel open({String? folderId}) {
    final viewModel = fakes.newItem(folderId: folderId);
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  List<FieldKind> kinds(ItemEditViewModel viewModel) => [
    for (final field in viewModel.fields) field.draft.kind,
  ];

  test('needs a name', () {
    final viewModel = open();
    expect(viewModel.canSave, isFalse);
    expect(viewModel.hasChanges, isFalse);
    viewModel.setName('  ');
    expect(viewModel.canSave, isFalse);
    expect(viewModel.hasChanges, isFalse);
    viewModel.setName('Mail');
    expect(viewModel.canSave, isTrue);
    expect(viewModel.hasChanges, isTrue);
  });

  test('has changes with nothing but a field', () {
    final viewModel = open()..addField(email);
    expect(viewModel.hasChanges, isTrue);
    expect(viewModel.canSave, isFalse);
  });

  test('saves the name and the fields in their order', () async {
    final viewModel = open(folderId: 'f')
      ..setName(' Mail ')
      ..addField(email)
      ..addField(password)
      ..moveField(1, 0);
    await viewModel.save.execute();
    expect(viewModel.save.result, isA<Ok<String>>());
    expect(
      fakes.items.added.single,
      ItemDraft(name: 'Mail', folderId: 'f', fields: [password, email]),
    );
  });

  test('keeps everything when saving fails', () async {
    fakes.items.failNext['addItem'] = const VosskenException(
      VosskenError.internal,
      'Test',
    );
    final viewModel = open()
      ..setName('Mail')
      ..addField(email);
    await viewModel.save.execute();
    expect(viewModel.save.result, isA<Error<String>>());
    expect(viewModel.canSave, isTrue);
    expect(viewModel.fields, hasLength(1));
  });

  test('moves, edits and removes fields', () {
    final viewModel = open()
      ..addField(email)
      ..addField(password)
      ..addField(note)
      ..moveField(0, 2);
    expect(kinds(viewModel), [
      FieldKind.password,
      FieldKind.note,
      FieldKind.email,
    ]);

    final changed = field(FieldKind.email, 'x@y.z');
    viewModel.updateField(viewModel.fields.last.key, changed);
    expect(viewModel.fields.last.draft, changed);

    viewModel.removeField(viewModel.fields.first.key);
    expect(kinds(viewModel), [FieldKind.note, FieldKind.email]);
  });

  test('shows the icon the saved item will have', () {
    final viewModel = open();
    expect(viewModel.icon, ItemIcon.label);
    viewModel
      ..addField(email)
      ..addField(password);
    expect(viewModel.icon, ItemIcon.password);
  });

  test('knows where the item is saved', () async {
    final parent = await fakes.folders.add('Work', null) as Ok<String>;
    final child = await fakes.folders.add('Servers', parent.value);
    final viewModel = open(folderId: (child as Ok<String>).value);
    await pumpEventQueue();
    expect(viewModel.folderPath, ['Work', 'Servers']);
  });

  test('counts every change as activity', () {
    open()
      ..setName('a')
      ..addField(email);
    expect(fakes.autoLock.activities, 2);
  });

  group('a saved item', () {
    Future<ItemEditViewModel> edit() async {
      fakes.items
        ..seed([
          ItemSamples.item([
            ItemSamples.visible(FieldKind.email, 'Email', 'a@b.c'),
            ItemSamples.hidden(FieldKind.password, 'Password'),
            ItemSamples.hidden(FieldKind.text, 'Hidden text'),
            ItemSamples.key('Key'),
            ItemSamples.key(
              'File',
              fileName: 'id.p12',
              encoding: KeyEncoding.base64,
            ),
            ItemSamples.words(12),
            ItemSamples.totp(),
            ItemSamples.passkey(),
            ItemSamples.unknown(),
          ]),
        ])
        ..secrets.addAll({'Password': 'secret', 'Key': 'abc', 'File': 'AAAA'});
      final viewModel = fakes.editItem('item');
      addTearDown(viewModel.dispose);
      expect(viewModel.isLoaded, isFalse);
      expect(viewModel.canSave, isFalse);
      await pumpEventQueue();
      return viewModel;
    }

    EditedField at(ItemEditViewModel viewModel, String label) =>
        viewModel.fields.firstWhere((f) => f.draft.label == label);

    Future<FieldDraft> openField(ItemEditViewModel viewModel, String label) =>
        viewModel
            .openField(at(viewModel, label))
            .then((result) => (result as Ok<FieldDraft>).value);

    test('opens without reading its secrets', () async {
      final viewModel = await edit();
      expect(viewModel.isLoaded, isTrue);
      expect(viewModel.name, 'Hetzner Cloud API');
      expect(viewModel.hasChanges, isFalse);
      expect(viewModel.fields.map((f) => f.draft.label), [
        'Email',
        'Password',
        'Hidden text',
        'Key',
        'File',
        'Wallet words',
        '2FA code',
      ]);
      expect(at(viewModel, 'Wallet words').wordCount, 12);
      expect(viewModel.canEdit(at(viewModel, '2FA code')), isTrue);
      expect(fakes.items.log, isNot(contains('reveal')));
    });

    test('saves only names for what did not change', () async {
      final viewModel = await edit()
        ..setName('New name');
      await viewModel.save.execute();
      expect((viewModel.save.result! as Ok<String>).value, 'item');
      final draft = fakes.items.updated.single;
      expect(draft.name, 'New name');
      expect(draft.isValid(isNew: false), isTrue);
      expect(draft.fields.map((f) => f.value), [
        const FieldValue.text('a@b.c'),
        const FieldValue.keep(),
        const FieldValue.keep(),
        const FieldValue.key(keepParts: {FieldPartName.value}),
        const FieldValue.key(
          encoding: KeyEncoding.base64,
          fileName: 'id.p12',
          keepParts: {FieldPartName.value},
        ),
        const FieldValue.keep(),
        const FieldValue.totp(
          keepParts: {
            FieldPartName.secret,
            FieldPartName.issuer,
            FieldPartName.account,
          },
        ),
      ]);
    });

    test('removes a passkey when it is saved', () async {
      final viewModel = await edit();
      final passkey = viewModel.readOnlyFields.single;
      viewModel.removeReadOnly(passkey.id);
      expect(viewModel.readOnlyFields, isEmpty);
      expect(viewModel.hasChanges, isTrue);
      expect(fakes.items.updated, isEmpty);

      await viewModel.save.execute();
      expect(viewModel.save.result, isA<Ok<String>>());
      final draft = fakes.items.updated.single;
      expect(draft.isValid(isNew: false), isTrue);
      expect(draft.removeReadOnly, [passkey.id]);
      expect(draft.fields, hasLength(7));
    });

    test('writes nothing without changes', () async {
      final viewModel = await edit()
        ..setName('Other')
        ..setName('Hetzner Cloud API')
        ..moveField(0, 1)
        ..moveField(1, 0);
      expect(viewModel.hasChanges, isFalse);
      await viewModel.save.execute();
      expect(viewModel.save.result, isA<Ok<String>>());
      expect(fakes.items.updated, isEmpty);
    });

    test('reads a secret only while its field is open', () async {
      final viewModel = await edit();
      final opened = await openField(viewModel, 'Password');
      expect(opened.value, const FieldValue.text('secret'));
      expect(fakes.screen.isProtecting, isTrue);

      viewModel
        ..updateField(at(viewModel, 'Password').key, opened)
        ..closeField();
      expect(at(viewModel, 'Password').draft.value, const FieldValue.keep());
      expect(viewModel.hasChanges, isFalse);
      expect(fakes.screen.isProtecting, isFalse);
    });

    test('opens keys with their file', () async {
      final viewModel = await edit();
      final file = await openField(viewModel, 'File');
      expect(
        file.value,
        const FieldValue.key(
          value: 'AAAA',
          encoding: KeyEncoding.base64,
          fileName: 'id.p12',
        ),
      );
      viewModel
        ..updateField(at(viewModel, 'File').key, file)
        ..closeField();
      expect(viewModel.hasChanges, isFalse);
    });

    test('opens the setup key of a 2FA code', () async {
      final viewModel = await edit();
      fakes.items.secrets['2FA code'] = 'JBSWY3DPEHPK3PXP';
      final saved = at(viewModel, '2FA code').draft;
      final opened = await openField(viewModel, '2FA code');
      expect(
        opened.value,
        const FieldValue.totp(
          secret: 'JBSWY3DPEHPK3PXP',
          keepParts: {FieldPartName.issuer, FieldPartName.account},
        ),
      );
      final key = at(viewModel, '2FA code').key;
      viewModel.updateField(key, opened);
      expect(viewModel.fields.last.draft, saved);
      expect(viewModel.hasChanges, isFalse);

      final changed = opened.copyWith(
        value: const FieldValue.totp(secret: 'KRSXG5CTMVRXEZLU'),
      );
      viewModel
        ..updateField(key, changed)
        ..closeField();
      expect(viewModel.fields.last.draft, changed);
      expect(fakes.screen.isProtecting, isFalse);
    });

    test('keeps a secret when only the label changes', () async {
      final viewModel = await edit();
      final opened = await openField(viewModel, 'Password');
      viewModel
        ..updateField(
          at(viewModel, 'Password').key,
          opened.copyWith(label: 'Login'),
        )
        ..closeField();
      expect(at(viewModel, 'Login').draft.value, const FieldValue.keep());
      expect(viewModel.hasChanges, isTrue);
    });

    test('saves a changed secret and one that is no longer hidden', () async {
      final viewModel = await edit();
      fakes.items.secrets['Hidden text'] = 'now visible';
      final password = await openField(viewModel, 'Password');
      viewModel
        ..updateField(
          at(viewModel, 'Password').key,
          password.copyWith(value: const FieldValue.text('new')),
        )
        ..closeField();
      final text = await openField(viewModel, 'Hidden text');
      viewModel
        ..updateField(
          at(viewModel, 'Hidden text').key,
          text.copyWith(hidden: false),
        )
        ..closeField();
      await viewModel.save.execute();
      final fields = fakes.items.updated.single.fields;
      expect(fields[1].value, const FieldValue.text('new'));
      expect(fields[2].value, const FieldValue.text('now visible'));
    });

    test('shows no secret while the screen is recorded', () async {
      final viewModel = await edit();
      fakes.screen.isCaptured = true;
      expect(
        await viewModel.openField(at(viewModel, 'Password')),
        isA<Error<FieldDraft>>(),
      );
      expect(
        await viewModel.openField(at(viewModel, 'Email')),
        isA<Ok<FieldDraft>>(),
      );
      expect(viewModel.mustCloseField, isFalse);

      fakes.screen.isCaptured = false;
      await openField(viewModel, 'Password');
      expect(viewModel.mustCloseField, isFalse);
      fakes.screen.isCaptured = true;
      expect(viewModel.mustCloseField, isTrue);
    });

    test('releases the screen when a secret cannot be read', () async {
      final viewModel = await edit();
      fakes.items.failNext['reveal'] = const VosskenException(
        VosskenError.internal,
        'Test',
      );
      expect(
        await viewModel.openField(at(viewModel, 'Password')),
        isA<Error<FieldDraft>>(),
      );
      expect(fakes.screen.isProtecting, isFalse);
    });

    test('changes nothing when the item changed meanwhile', () async {
      final viewModel = await edit()
        ..setName('Mine');
      fakes.items.seed([ItemSamples.item([], rev: '2')]);
      await viewModel.save.execute();
      expect(
        (viewModel.save.result! as Error<String>).error,
        isA<VosskenException>().having(
          (e) => e.error,
          'error',
          VosskenError.conflict,
        ),
      );
      expect(viewModel.hasChanges, isTrue);
      expect(fakes.items.updated, isEmpty);
    });

    test('can try again when it cannot be read', () async {
      fakes.items
        ..seed([ItemSamples.item([])])
        ..failNext['getItem'] = const VosskenException(
          VosskenError.internal,
          'Test',
        );
      final viewModel = fakes.editItem('item');
      addTearDown(viewModel.dispose);
      await pumpEventQueue();
      expect(viewModel.isLoaded, isFalse);
      expect(viewModel.load.result, isA<Error<void>>());
      await viewModel.load.execute();
      expect(viewModel.isLoaded, isTrue);
    });
  });
}
