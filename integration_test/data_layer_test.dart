// Runs the real data layer with the platform's own storage and secure store.
// Run with: flutter test integration_test/data_layer_test.dart -d <device>
//
// It makes the app's vault and deletes it again, and stops if there already
// is one.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:vossken_app/config/dependencies.dart';
import 'package:vossken_app/data/repositories/biometric/biometric_repository.dart';
import 'package:vossken_app/data/repositories/credentials/credentials_repository.dart';
import 'package:vossken_app/data/repositories/item/item_repository.dart';
import 'package:vossken_app/data/repositories/secret_key/secret_key_repository.dart';
import 'package:vossken_app/data/repositories/session/session_repository.dart';
import 'package:vossken_app/data/repositories/settings/settings_repository.dart';
import 'package:vossken_app/domain/models/item/field_draft.dart';
import 'package:vossken_app/domain/models/item/field_kind.dart';
import 'package:vossken_app/domain/models/item/field_part_name.dart';
import 'package:vossken_app/domain/models/item/field_value.dart';
import 'package:vossken_app/domain/models/item/item_draft.dart';
import 'package:vossken_app/domain/models/settings/app_theme_mode.dart';
import 'package:vossken_app/domain/models/vault/unlock_outcome.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/domain/use_cases/app/app_start_use_case.dart';
import 'package:vossken_app/domain/use_cases/item/item_copy_use_case.dart';
import 'package:vossken_app/domain/use_cases/vault/password_change_use_case.dart';
import 'package:vossken_app/domain/use_cases/vault/vault_delete_use_case.dart';
import 'package:vossken_app/domain/use_cases/vault/vault_setup_use_case.dart';
import 'package:vossken_app/domain/use_cases/vault/vault_unlock_use_case.dart';
import 'package:vossken_app/utils/result.dart';
import 'package:vossken_core/vossken_core.dart';

const _first = 'correct horse battery staple';
const _second = 'another long master password';

Uint8List _bytes(String text) => utf8.encode(text);

T _value<T>(Result<T> result) => switch (result) {
  Ok(:final value) => value,
  Error(:final error) => throw TestFailure('$error'),
};

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a vault from its creation to its deletion', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MultiProvider(
        providers: providersLocal(core: await FfiVosskenCore.load()),
        child: Builder(
          builder: (builderContext) {
            context = builderContext;
            return const SizedBox();
          },
        ),
      ),
    );
    final start = context.read<AppStartUseCase>();
    final setup = context.read<VaultSetupUseCase>();
    final unlock = context.read<VaultUnlockUseCase>();
    final change = context.read<PasswordChangeUseCase>();
    final delete = context.read<VaultDeleteUseCase>();
    final copy = context.read<ItemCopyUseCase>();
    final session = context.read<SessionRepository>();
    final items = context.read<ItemRepository>();
    final settings = context.read<SettingsRepository>();
    final secretKeys = context.read<SecretKeyRepository>();
    final biometrics = context.read<BiometricRepository>();
    final credentials = context.read<CredentialsRepository>();

    expect(
      _value(await start.start()),
      VaultState.none,
      reason: 'This device already has a vault',
    );

    final secretKey = _value(
      await setup.create(_bytes(_first), _bytes(_first)),
    );
    expect(utf8.decode(_value(await secretKeys.read())!), secretKey);

    final id = _value(
      await items.add(
        const ItemDraft(
          name: 'Mail',
          folderId: null,
          fields: [
            FieldDraft(
              kind: FieldKind.password,
              label: 'Password',
              value: FieldValue.text('S3CRET'),
            ),
          ],
        ),
      ),
    );
    final fieldId = _value(await items.get(id)).fields.single.id;
    _value(await copy.copyPart(id, fieldId, FieldPartName.value));
    _value(await settings.setThemeMode(AppThemeMode.dark));

    _value(await session.lock());
    expect(await items.get(id), isA<Error<Object?>>());
    expect(await unlock.unlock(_bytes(_second)), isA<Error<Object?>>());
    expect(_value(await unlock.unlock(_bytes(_first))), isA<Unlocked>());

    _value(
      await change.change(_bytes(_first), _bytes(_second), _bytes(_second)),
    );
    _value(await session.lock());
    expect(_value(await unlock.unlock(_bytes(_second))), isA<Unlocked>());
    expect(
      _value(await items.reveal(id, fieldId, FieldPartName.value)),
      'S3CRET',
    );

    await biometrics.gate();
    await credentials.refresh();
    expect(credentials.status.supported, isFalse);

    _value(await delete.delete(_bytes(_second), isConfirmed: true));
    expect(_value(await session.vaultExists()), isFalse);
    expect(_value(await secretKeys.read()), isNull);
    expect(settings.settings.themeMode, isNot(AppThemeMode.dark));
  });
}
