import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_core/vossken_core.dart';

import '../../testing/fakes/vossken_core_fake.dart';

Uint8List bytes(String s) => utf8.encode(s);

Matcher throwsVossken(VosskenError error) => throwsA(
  isA<VosskenException>().having((e) => e.error, 'error', error),
);

void main() {
  late VosskenCoreFake core;

  setUp(() => core = VosskenCoreFake());

  test('lock and unlock, consuming the secret buffers', () async {
    final pw = bytes('a test password');
    final created = await core.create('unused', pw);
    expect(pw.every((b) => b == 0), isTrue);

    final v = created.handle;
    await core.lock(v);
    await expectLater(core.listItems(v), throwsVossken(VosskenError.locked));
    await expectLater(
      core.unlock(v, bytes('wrong'), bytes(created.secretKey)),
      throwsVossken(VosskenError.wrongPassword),
    );
    await core.unlock(v, bytes('a test password'), bytes(created.secretKey));
    expect((await core.status(v))['locked'], isFalse);
  });

  test('item views leave hidden values out', () async {
    final v = (await core.create('unused', bytes('pw'))).handle;
    final added = await core.addItem(
      v,
      bytes(
        jsonEncode({
          'name': 'Mail',
          'fields': [
            {'id': 'u', 'kind': 'username', 'label': 'User', 'value': 'sam'},
            {
              'id': 'p',
              'kind': 'password',
              'label': 'Password',
              'value': 'S3',
            },
          ],
        }),
      ),
    );
    final id = added['id']! as String;
    final view = jsonEncode(await core.getItem(v, id));
    expect(view, contains('sam'));
    expect(view, isNot(contains('S3')));
    expect((await core.reveal(v, id, 'p', 'value'))['value'], 'S3');
  });

  test('calls it does not cover say so', () async {
    final v = (await core.create('unused', bytes('pw'))).handle;
    expect(() => core.syncStatus(v), throwsUnimplementedError);
  });
}
