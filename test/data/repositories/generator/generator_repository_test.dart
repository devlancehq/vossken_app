import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/generator/generator_repository_local.dart';
import 'package:vossken_app/data/services/vault_session.dart';
import 'package:vossken_app/domain/models/generator/password_options.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/vossken_core_fake.dart';

void main() {
  test('every option reaches the core, with no vault open', () async {
    final core = VosskenCoreFake();
    final repository = GeneratorRepositoryLocal(
      session: VaultSession(core: core),
    );
    final result = await repository.generate(
      const PasswordOptions(length: 12, symbols: false),
    );
    expect((result as Ok<String>).value, hasLength(12));
    expect(core.generatorOptions, {
      'mode': 'random',
      'length': 12,
      'lower': true,
      'upper': true,
      'digits': true,
      'symbols': false,
      'noLookAlikes': false,
      'words': 5,
      'capitalize': true,
      'addNumber': true,
      'hyphens': true,
    });
    await repository.generate(PasswordOptions.suggestion);
    expect(core.generatorOptions?['mode'], 'passphrase');
  });
}
