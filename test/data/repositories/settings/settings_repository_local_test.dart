import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/settings/settings_repository_local.dart';
import 'package:vossken_app/data/services/file_service.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/generator/password_options.dart';
import 'package:vossken_app/domain/models/item/item_sort.dart';
import 'package:vossken_app/domain/models/settings/app_theme_mode.dart';
import 'package:vossken_app/domain/models/settings/auto_lock.dart';
import 'package:vossken_app/domain/models/settings/clipboard_expiry.dart';
import 'package:vossken_app/domain/models/settings/settings.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/fakes/vault_path_service_fake.dart';

void main() {
  late Directory directory;
  late VaultPathServiceFake paths;
  late File file;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('settings');
    addTearDown(() => directory.deleteSync(recursive: true));
    paths = VaultPathServiceFake(directory.path);
    file = File(paths.settingsPath);
  });

  Future<SettingsRepositoryLocal> load() async {
    final repository = SettingsRepositoryLocal(
      fileService: const FileService(),
      vaultPathService: paths,
    );
    addTearDown(repository.dispose);
    await repository.load();
    return repository;
  }

  final changed = Settings(
    themeMode: AppThemeMode.light,
    itemSort: ItemSort.folder,
    generator: const PasswordOptions(
      mode: GeneratorMode.passphrase,
      length: 32,
      lower: false,
      upper: false,
      symbols: false,
      noLookAlikes: true,
      words: 7,
      capitalize: false,
      addNumber: false,
      hyphens: false,
    ),
    blockScreenshots: false,
    autoLock: AutoLock.never,
    clipboardExpiry: ClipboardExpiry.oneMinute,
    suggestAccounts: true,
    lastBackup: DateTime.utc(2026, 12, 25, 12),
  );

  Future<void> change(SettingsRepositoryLocal repository) async {
    final results = await Future.wait([
      repository.setThemeMode(changed.themeMode),
      repository.setItemSort(changed.itemSort),
      repository.setGenerator(changed.generator),
      repository.setBlockScreenshots(enabled: changed.blockScreenshots),
      repository.setAutoLock(changed.autoLock),
      repository.setClipboardExpiry(changed.clipboardExpiry),
      repository.setSuggestAccounts(enabled: changed.suggestAccounts),
      repository.setLastBackup(changed.lastBackup!.toLocal()),
    ]);
    expect(results, everyElement(isA<Ok<void>>()));
  }

  test('security settings default to their strictest value', () {
    expect(const Settings().blockScreenshots, isTrue);
    expect(const Settings().autoLock, AutoLock.fiveMinutes);
    expect(const Settings().clipboardExpiry, ClipboardExpiry.thirtySeconds);
  });

  test('every setting is saved and read back', () async {
    final repository = await load();
    expect(repository.settings, const Settings());
    await change(repository);

    expect(repository.settings, changed);
    expect((await load()).settings, changed);
  });

  test('anything unexpected in the file means the defaults', () async {
    await change(await load());
    final good = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    final generator = good['generator']! as Map<String, Object?>;

    final broken = <Object?>[
      <Object?>[],
      {...good, 'format': 2},
      {...good, 'extra': true},
      {...good, 'theme': 'purple'},
      {...good, 'itemSort': 3},
      {...good, 'blockScreenshots': 0},
      {...good, 'autoLock': 'oneDay'},
      {...good, 'clipboardExpiry': 'oneDay'},
      {...good, 'generator': null},
      {...good, 'suggestAccounts': null},
      {...good, 'suggestAccounts': false},
      {...good, 'suggestAccounts': 1},
      {...good, 'lastBackup': null},
      {...good, 'lastBackup': 1},
      {...good, 'lastBackup': 'yesterday'},
      {
        ...good,
        'generator': {...generator, 'extra': 1},
      },
      {
        ...good,
        'generator': {...generator, 'mode': 'other'},
      },
      {
        ...good,
        'generator': {...generator, 'length': 65},
      },
      {
        ...good,
        'generator': {...generator, 'words': '7'},
      },
      for (final key in good.keys)
        if (key != 'lastBackup' && key != 'suggestAccounts')
          {...good}..remove(key),
      for (final key in generator.keys)
        {
          ...good,
          'generator': {...generator}..remove(key),
        },
    ];
    for (final text in [
      '',
      '{not json',
      ' ' * 5000 + jsonEncode(good),
      ...broken.map(jsonEncode),
    ]) {
      file.writeAsStringSync(text);
      expect((await load()).settings, const Settings(), reason: text);
    }

    file.writeAsStringSync(jsonEncode(good));
    expect((await load()).settings, changed);
  });

  test('accounts are only suggested after asking for it', () async {
    expect(const Settings().suggestAccounts, isFalse);
    final repository = await load();
    await repository.setSuggestAccounts(enabled: true);
    // The AutoFill extension reads this key.
    expect(
      jsonDecode(file.readAsStringSync()),
      containsPair('suggestAccounts', true),
    );
    await repository.setSuggestAccounts(enabled: false);
    expect(file.readAsStringSync(), isNot(contains('suggestAccounts')));
    expect((await load()).settings, const Settings());
  });

  test('settings without a backup are read', () async {
    final repository = await load();
    await repository.setAutoLock(AutoLock.never);
    expect(file.readAsStringSync(), isNot(contains('lastBackup')));
    expect(
      (await load()).settings,
      const Settings(autoLock: AutoLock.never),
    );
  });

  test('refuses generator options that are not valid', () async {
    final repository = await load();
    for (final options in const [
      PasswordOptions(length: 7),
      PasswordOptions(length: 65),
      PasswordOptions(words: 2),
      PasswordOptions(words: 11),
      PasswordOptions(
        lower: false,
        upper: false,
        digits: false,
        symbols: false,
      ),
    ]) {
      expect(
        await repository.setGenerator(options),
        _error(AppError.invalidDraft),
      );
    }
    expect(repository.settings, const Settings());
    expect(file.existsSync(), isFalse);
  });

  test('a change that can not be saved still applies', () async {
    paths.fails = true;
    final repository = await load();
    expect(
      await repository.setThemeMode(AppThemeMode.dark),
      _error(AppError.storageUnavailable),
    );
    expect(repository.settings.themeMode, AppThemeMode.dark);

    paths.fails = false;
    expect(
      await repository.setThemeMode(AppThemeMode.dark),
      isA<Ok<void>>(),
      reason: 'choosing it again saves it',
    );
    expect((await load()).settings.themeMode, AppThemeMode.dark);
  });

  test('reset deletes the file, after changes still being saved', () async {
    final repository = await load();
    var notified = 0;
    repository.addListener(() => notified++);
    final change = repository.setThemeMode(AppThemeMode.dark);
    expect(await repository.reset(), isA<Ok<void>>());
    await change;

    expect(repository.settings, const Settings());
    expect(notified, 2);
    expect(file.existsSync(), isFalse);
  });
}

Matcher _error(AppError error) => isA<Error<Object?>>().having(
  (result) => (result.error as AppException).error,
  'error',
  error,
);
