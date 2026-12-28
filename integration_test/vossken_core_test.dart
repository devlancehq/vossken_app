// Checks on a device or simulator that the app bundles libvossken and can
// use it. Run with: flutter test integration_test -d <device>
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vossken_core/vossken_core.dart';

Uint8List bytes(String s) => utf8.encode(s);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('libvossken loads and opens a vault', (tester) async {
    final core = await FfiVosskenCore.load();
    expect((await core.version())['abi'], libvosskenAbi);

    final dir = await Directory.systemTemp.createTemp('vossken_device_');
    addTearDown(() => dir.delete(recursive: true));
    const password = 'correct horse battery staple';

    final created = await core.create(
      '${dir.path}/test.vault',
      bytes(password),
    );
    final vault = created.handle;
    final added = await core.addItem(
      vault,
      bytes(
        jsonEncode(<String, Object?>{
          'name': 'Mail',
          'fields': <Object?>[
            {
              'id': 'p',
              'kind': 'password',
              'label': 'Password',
              'value': 'S3CRET',
            },
          ],
        }),
      ),
    );
    final id = added['id']! as String;

    await core.lock(vault);
    await expectLater(
      core.unlock(vault, bytes('wrong password'), bytes(created.secretKey)),
      throwsA(
        isA<VosskenException>().having(
          (e) => e.error,
          'error',
          VosskenError.wrongPassword,
        ),
      ),
    );
    await core.unlock(vault, bytes(password), bytes(created.secretKey));
    expect((await core.reveal(vault, id, 'p', 'value'))['value'], 'S3CRET');
    await core.close(vault);
  });
}
