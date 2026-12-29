import 'dart:ui' show CheckedState;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoNavigationBarBackButton, CupertinoSwitch, CupertinoTheme;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Switch, Theme;
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadSwitch, ShadTheme;
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/backup/export_outcome.dart';
import 'package:vossken_app/domain/models/backup/export_result.dart';
import 'package:vossken_app/domain/models/biometric/biometric_support.dart';
import 'package:vossken_app/domain/models/settings/app_theme_mode.dart';
import 'package:vossken_app/domain/models/settings/auto_lock.dart';
import 'package:vossken_app/domain/models/settings/clipboard_expiry.dart';
import 'package:vossken_app/domain/models/sync/sync_phase.dart';
import 'package:vossken_app/domain/models/vault/vault_state.dart';
import 'package:vossken_app/main.dart';
import 'package:vossken_app/ui/onboarding/widgets/welcome_screen.dart';
import 'package:vossken_app/ui/settings/widgets/settings_screen.dart';
import 'package:vossken_app/ui/unlock/widgets/unlock_screen.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';
import '../../../../testing/item_samples.dart';

/// Runs the whole app and opens the settings as a user does.
void main() {
  const platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });
  final onAndroid = TargetPlatformVariant.only(TargetPlatform.android);
  final onIos = TargetPlatformVariant.only(TargetPlatform.iOS);
  final onDesktop = TargetPlatformVariant.only(TargetPlatform.macOS);
  bool isIos() => defaultTargetPlatform == TargetPlatform.iOS;
  bool isDesktop() => defaultTargetPlatform == TargetPlatform.macOS;

  setUp(() {
    LicenseRegistry.reset();
    LicenseRegistry.addLicense(
      () => Stream.fromIterable(const [
        LicenseEntryWithLineBreaks(['first_package'], 'Text of the first'),
        LicenseEntryWithLineBreaks(['second_package'], 'Text of the second'),
      ]),
    );
  });

  Future<AppFakes> pump(
    WidgetTester tester, {
    Size? size,
    double textScale = 1,
    void Function(AppFakes)? prepare,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize =
          size ??
          (isDesktop()
              ? const Size(1280, 800)
              // The list on iOS only builds the rows near the visible ones.
              : Size(390, isIos() ? 1300 : 852));
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final fakes = AppFakes()..unlock();
    fakes.session.onDisk = VaultState.unlocked;
    fakes.items.seed([ItemSamples.item(const [])]);
    prepare?.call(fakes);
    await tester.pumpWidget(
      MultiProvider(providers: fakes.providers, child: const MainApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    return fakes;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Opens a setting, picks a value and returns to the settings.
  Future<void> pick(WidgetTester tester, String setting, String value) async {
    await tap(tester, find.text(setting));
    await tap(tester, find.text(value).last);
    if (isIos()) {
      await tap(tester, find.byType(CupertinoNavigationBarBackButton));
    }
  }

  Brightness brightness(WidgetTester tester) {
    final context = tester.element(find.byType(SettingsScreen));
    return isIos()
        ? CupertinoTheme.brightnessOf(context)
        : isDesktop()
        ? ShadTheme.of(context).brightness
        : Theme.of(context).brightness;
  }

  testWidgets('locks the vault', variant: platforms, (tester) async {
    await pump(tester);
    await tap(tester, find.text('Lock vault now'));
    expect(find.byType(UnlockScreen), findsOneWidget);
  });

  group('biometric unlock', () {
    const title = 'Unlock with fingerprint';
    final field = find.byType(EditableText).last;
    Finder toggle() => isIos()
        ? find.byType(CupertinoSwitch)
        : isDesktop()
        ? find.byType(ShadSwitch).first
        : find.byType(Switch).first;

    testWidgets('is turned on and off', variant: platforms, (tester) async {
      final fakes = await pump(tester);
      await tap(tester, toggle());
      expect(find.text('Turn on fingerprint unlock'), findsOneWidget);

      fakes.session.failNext['biometricKey'] = const VosskenException(
        VosskenError.wrongPassword,
        'Test',
      );
      await tester.enterText(field, 'wrong');
      await tester.pump();
      await tap(tester, find.text('Continue'));
      expect(
        find.textContaining('isn’t your master password'),
        findsOneWidget,
      );

      await tester.enterText(field, 'right');
      await tester.pump();
      expect(find.textContaining('isn’t your master password'), findsNothing);
      await tap(tester, find.text('Continue'));
      expect(find.text('Turn on fingerprint unlock'), findsNothing);
      expect(fakes.biometrics.isEnabled, isTrue);

      await tap(tester, toggle());
      expect(fakes.biometrics.isEnabled, isFalse);
    });

    testWidgets('tells why it can’t be turned on', variant: platforms, (
      tester,
    ) async {
      final fakes = await pump(tester);
      fakes.biometrics.failNext['enableBiometrics'] = const AppException(
        AppError.biometricLockout,
      );
      await tap(tester, toggle());
      await tester.enterText(field, 'right');
      await tester.pump();
      await tap(tester, find.text('Continue'));
      expect(find.text('Turn on fingerprint unlock'), findsNothing);
      expect(find.textContaining('Too many failed tries'), findsOneWidget);
      expect(fakes.biometrics.isEnabled, isFalse);
    });

    testWidgets('waits until something is enrolled', variant: platforms, (
      tester,
    ) async {
      final fakes = await pump(
        tester,
        prepare: (fakes) => fakes.biometrics.support = const BiometricSupport(
          availability: BiometricAvailability.notEnrolled,
          kind: BiometricKind.fingerprint,
        ),
      );
      expect(find.textContaining(RegExp('[sS]ettings first')), findsOneWidget);
      await tap(tester, toggle());
      expect(find.text('Turn on fingerprint unlock'), findsNothing);

      fakes.biometrics.nextSupport = const BiometricSupport(
        availability: BiometricAvailability.available,
        kind: BiometricKind.fingerprint,
      );
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      await tap(tester, toggle());
      expect(find.text('Turn on fingerprint unlock'), findsOneWidget);
    });

    testWidgets('is left out without biometrics', variant: platforms, (
      tester,
    ) async {
      await pump(
        tester,
        prepare: (fakes) =>
            fakes.biometrics.support = const BiometricSupport(),
      );
      expect(find.text(title), findsNothing);
      expect(find.text('Auto-lock'), findsOneWidget);
    });
  });

  group('master password', () {
    const current = 'old password';
    const next = 'sunset fox river lantern';
    final fields = find.byType(EditableText);
    // On iOS the page has the same title, above everything else.
    Finder action() => isIos()
        ? find.text('Change password').first
        : find.text('Change password').last;

    Future<void> open(WidgetTester tester) async {
      await tap(tester, find.text('Change master password'));
      expect(fields, findsNWidgets(3));
    }

    Future<void> fill(WidgetTester tester) async {
      await tester.enterText(fields.at(0), current);
      await tester.enterText(fields.at(1), next);
      await tester.pump();
      await tester.enterText(fields.at(2), next);
      await tester.pumpAndSettle();
    }

    testWidgets('is changed', variant: platforms, (tester) async {
      final fakes = await pump(
        tester,
        prepare: (fakes) => fakes.biometrics.stored = [5, 5],
      );
      await open(tester);
      expect(
        find.textContaining('Fingerprint unlock turns off'),
        findsOneWidget,
      );
      await tap(tester, action());
      expect(fakes.session.log, isNot(contains('changePassword')));

      await fill(tester);
      expect(find.text('Good'), findsOneWidget);
      await tap(tester, action());
      expect(fakes.session.log, contains('changePassword'));
      expect(fakes.biometrics.isEnabled, isFalse);
      expect(fields, findsNothing);
      expect(find.text('Master password changed'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });

    testWidgets('tells that it is changed in one tab only', (tester) async {
      await pump(tester);
      await open(tester);
      await fill(tester);
      await tap(tester, action());
      expect(
        find.text('Master password changed', skipOffstage: false),
        findsOneWidget,
      );
      await tester.pumpAndSettle(const Duration(seconds: 10));
    }, variant: onAndroid);

    testWidgets('shows what is wrong at the field', variant: platforms, (
      tester,
    ) async {
      final fakes = await pump(tester);
      await open(tester);
      expect(find.textContaining('unlock turns off'), findsNothing);

      await tester.enterText(fields.at(0), next);
      await tester.enterText(fields.at(1), next);
      await tester.pump();
      expect(find.textContaining('Choose a new one'), findsOneWidget);
      await tester.enterText(fields.at(2), 'sunset');
      await tester.pump();
      expect(find.text('Passwords don’t match'), findsOneWidget);

      fakes.session.failNext['changePassword'] = const VosskenException(
        VosskenError.wrongPassword,
        'Test',
      );
      await fill(tester);
      expect(find.textContaining('Choose a new one'), findsNothing);
      expect(find.text('Passwords don’t match'), findsNothing);
      await tap(tester, action());
      const wrong = 'This isn’t your current master password.';
      expect(find.text(wrong), findsOneWidget);
      expect(
        tester.widget<EditableText>(fields.at(0)).focusNode.hasFocus,
        isTrue,
      );
      await tester.enterText(fields.at(0), 'another');
      await tester.pump();
      expect(find.text(wrong), findsNothing);
    });

    testWidgets('is typed with the keyboard alone', variant: platforms, (
      tester,
    ) async {
      final fakes = await pump(tester);
      await open(tester);
      await tester.enterText(fields.at(0), current);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(
        tester.widget<EditableText>(fields.at(1)).focusNode.hasFocus,
        isTrue,
      );
      await tester.enterText(fields.at(1), next);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      await tester.enterText(fields.at(2), next);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(fakes.session.log, contains('changePassword'));
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });

    testWidgets('leaves when the vault locks', variant: platforms, (
      tester,
    ) async {
      final fakes = await pump(tester);
      await open(tester);
      await fakes.session.lock();
      await tester.pumpAndSettle();
      expect(find.byType(UnlockScreen), findsOneWidget);
      expect(find.text('New master password'), findsNothing);
      expect(find.text('NEW MASTER PASSWORD'), findsNothing);
    });

    for (final (label, size, scale) in [
      ('small screens', const Size(320, 568), 1.0),
      ('large text', null, 2.0),
    ]) {
      testWidgets('fits $label', variant: platforms, (tester) async {
        await pump(
          tester,
          size: isDesktop() && size != null ? const Size(720, 480) : size,
          textScale: scale,
          prepare: (fakes) => fakes.biometrics.stored = [5, 5],
        );
        await open(tester);
        await tester.enterText(fields.at(0), next);
        await tester.enterText(fields.at(1), next);
        await tester.enterText(fields.at(2), 'other');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await fill(tester);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('backup', () {
    final field = find.byType(EditableText).last;
    final action = find.textContaining('Choose where to save');
    const saved = Result<ExportOutcome>.ok(
      ExportOutcome.saved(ExportResult(records: 1, damagedIds: [])),
    );

    Future<AppFakes> open(
      WidgetTester tester, {
      Size? size,
      double textScale = 1,
    }) async {
      final fakes = await pump(tester, size: size, textScale: textScale);
      expect(find.text('Last backup: never'), findsOneWidget);
      await tap(tester, find.text('Export a backup'));
      expect(action, findsOneWidget);
      return fakes;
    }

    Future<void> export(WidgetTester tester) async {
      await tester.enterText(field, 'right');
      await tester.pump();
      await tap(tester, action);
    }

    testWidgets('is saved', variant: platforms, (tester) async {
      final fakes = await open(tester);
      await tap(tester, action);
      expect(fakes.log, isNot(contains('export')));

      fakes.backups.exported = saved;
      await export(tester);
      expect(action, findsNothing);
      expect(find.text('Backup saved'), findsOneWidget);
      expect(find.text('Last backup: never'), findsNothing);
      expect(find.textContaining('Last backup: '), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });

    testWidgets('tells what is missing', variant: platforms, (tester) async {
      final fakes = await open(tester);
      fakes.backups.exported = const Result.ok(
        ExportOutcome.saved(
          ExportResult(records: 1, damagedIds: ['1', '2']),
        ),
      );
      await export(tester);
      expect(find.textContaining('but 2 damaged entries'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });

    testWidgets('can be tried again', variant: platforms, (tester) async {
      final fakes = await open(tester);
      fakes.session.failNext['verifyPassword'] = const VosskenException(
        VosskenError.wrongPassword,
        'Test',
      );
      await export(tester);
      expect(
        find.textContaining('isn’t your master password'),
        findsOneWidget,
      );
      expect(fakes.log, isNot(contains('export')));
      expect(
        tester.widget<EditableText>(field).focusNode.hasFocus,
        isTrue,
      );

      // The user closes the system's dialog.
      await export(tester);
      expect(fakes.log, contains('export'));
      expect(action, findsOneWidget);
      expect(find.textContaining('isn’t your master password'), findsNothing);

      fakes.backups.exported = const Result.error(
        AppException(AppError.fileFailed),
      );
      await tap(tester, action);
      expect(find.text('The file couldn’t be saved.'), findsOneWidget);
      expect(fakes.settings.settings.lastBackup, isNull);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });

    testWidgets('leaves when the vault locks', variant: platforms, (
      tester,
    ) async {
      final fakes = await open(tester);
      await fakes.session.lock();
      await tester.pumpAndSettle();
      expect(find.byType(UnlockScreen), findsOneWidget);
      expect(action, findsNothing);
    });

    testWidgets('comes before deleting', variant: onDesktop, (tester) async {
      final fakes = await pump(tester);
      await tap(tester, find.textContaining('Delete vault from this'));
      await tap(tester, find.text('Export a backup first'));
      expect(find.textContaining('This can’t be undone'), findsNothing);
      fakes.backups.exported = saved;
      await export(tester);
      expect(find.text('Backup saved'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
      await tap(tester, find.textContaining('Delete vault from this'));
      expect(find.textContaining('Your last backup is from'), findsOneWidget);
    });

    for (final (label, size, scale) in [
      ('small screens', const Size(320, 568), 1.0),
      ('large text', null, 2.0),
    ]) {
      testWidgets('fits $label', variant: platforms, (tester) async {
        final fakes = await open(
          tester,
          size: isDesktop() && size != null ? const Size(720, 480) : size,
          textScale: scale,
        );
        fakes.session.failNext['verifyPassword'] = const VosskenException(
          VosskenError.wrongPassword,
          'Test',
        );
        await export(tester);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('delete vault', () {
    final field = find.byType(EditableText).last;
    final row = find.textContaining('Delete vault from this');

    Future<AppFakes> open(
      WidgetTester tester, {
      double textScale = 1,
      bool isSynced = false,
    }) async {
      final fakes = await pump(
        tester,
        textScale: textScale,
        prepare: (fakes) {
          fakes.session.password = 'right'.codeUnits;
          if (isSynced) fakes.sync.show(SyncPhase.idle);
        },
      );
      // The list only builds the rows near the visible ones.
      await tester.scrollUntilVisible(
        row,
        200,
        scrollable: find
            .descendant(
              of: find.byType(SettingsScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tap(tester, row);
      expect(
        find.textContaining('This can’t be undone'),
        isSynced ? findsNothing : findsOneWidget,
      );
      return fakes;
    }

    Future<void> confirm(WidgetTester tester, String password) async {
      await tester.enterText(field, password);
      await tester.pump();
      await tap(tester, find.text('Delete vault'));
    }

    testWidgets(
      'deletes it with the right password only',
      variant: platforms,
      (
        tester,
      ) async {
        final fakes = await open(tester);
        await tap(tester, find.text('Delete vault'));
        expect(fakes.log, isNot(contains('deleteVault')));

        await confirm(tester, 'wrong');
        expect(
          find.textContaining('isn’t your master password'),
          findsOneWidget,
        );
        expect(fakes.session.isUnlocked, isTrue);
        expect(fakes.secretKeys.stored, isNotNull);

        await confirm(tester, 'right');
        expect(find.byType(WelcomeScreen), findsOneWidget);
        expect(find.textContaining('This can’t be undone'), findsNothing);
        expect(fakes.secretKeys.stored, isNull);
      },
    );

    testWidgets(
      'tells that the copy on the server stays',
      variant: platforms,
      (
        tester,
      ) async {
        await open(tester, isSynced: true);
        expect(
          find.textContaining('copy on vault.example.com stays'),
          findsOneWidget,
        );
        expect(find.textContaining('you need the vault ID'), findsOneWidget);
        expect(find.textContaining('exported a backup'), findsNothing);
      },
    );

    testWidgets('fits large text while synced', variant: platforms, (
      tester,
    ) async {
      await open(tester, textScale: 2, isSynced: true);
      await confirm(tester, 'wrong');
      expect(tester.takeException(), isNull);
    });

    testWidgets('does nothing when cancelled', variant: platforms, (
      tester,
    ) async {
      final fakes = await open(tester);
      await tester.enterText(field, 'right');
      await tester.pump();
      await tap(tester, find.text('Cancel'));
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(fakes.log, isNot(contains('deleteVault')));
    });

    testWidgets('is not started with the keyboard', variant: platforms, (
      tester,
    ) async {
      final fakes = await open(tester);
      await tester.enterText(field, 'right');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(fakes.log, isNot(contains('deleteVault')));
      expect(find.textContaining('This can’t be undone'), findsOneWidget);
    });

    testWidgets('tells when it is still there', variant: platforms, (
      tester,
    ) async {
      final fakes = await open(tester);
      fakes.session.failNext['deleteVault'] = const AppException(
        AppError.fileFailed,
      );
      await confirm(tester, 'right');
      expect(find.byType(UnlockScreen), findsOneWidget);
      expect(find.textContaining('couldn’t be deleted'), findsOneWidget);
    });

    testWidgets('tells when something is left', variant: platforms, (
      tester,
    ) async {
      final fakes = await open(tester);
      fakes.secretKeys.failNext['deleteSecretKey'] = const AppException(
        AppError.secureStoreFailed,
      );
      await confirm(tester, 'right');
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.textContaining('The vault is deleted, but'), findsOneWidget);
    });

    testWidgets('fits large text', variant: platforms, (tester) async {
      await open(tester, textScale: 2);
      await confirm(tester, 'wrong');
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('changes when the vault locks', variant: platforms, (
    tester,
  ) async {
    final fakes = await pump(tester);
    expect(find.textContaining('after 5 minutes without use'), findsOneWidget);
    await pick(tester, 'Auto-lock', '30 minutes');
    expect(fakes.settings.settings.autoLock, AutoLock.thirtyMinutes);
    expect(fakes.autoLock.timeout, const Duration(minutes: 30));
    expect(
      find.textContaining('after 30 minutes without use'),
      findsOneWidget,
    );
    await pick(tester, 'Auto-lock', 'Never');
    expect(find.textContaining('Only when your'), findsOneWidget);
  });

  testWidgets('changes the theme', variant: platforms, (tester) async {
    final windowCalls = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('vossken/window'),
      (call) async {
        windowCalls.add(call.arguments);
        return null;
      },
    );
    final fakes = await pump(tester);
    expect(brightness(tester), Brightness.light);
    await pick(tester, 'Theme', 'Dark');
    expect(fakes.settings.settings.themeMode, AppThemeMode.dark);
    expect(brightness(tester), Brightness.dark);
    await pick(tester, 'Theme', 'Light');
    expect(brightness(tester), Brightness.light);
    expect(
      windowCalls,
      isDesktop() ? ['system', 'dark', 'light'] : isEmpty,
    );

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(brightness(tester), Brightness.light);
    await pick(tester, 'Theme', 'System');
    expect(brightness(tester), Brightness.dark);
  });

  testWidgets('changes how long secrets stay copied', variant: platforms, (
    tester,
  ) async {
    final fakes = await pump(tester);
    if (!isIos()) {
      // Only iOS can clear them after a time.
      expect(find.text('Clear clipboard'), findsNothing);
      return;
    }
    expect(find.text('30 seconds after you copy a secret'), findsOneWidget);
    await pick(tester, 'Clear clipboard', '2 minutes');
    expect(
      fakes.settings.settings.clipboardExpiry,
      ClipboardExpiry.twoMinutes,
    );
    expect(fakes.clipboard.expiry, const Duration(minutes: 2));
    expect(find.text('2 minutes after you copy a secret'), findsOneWidget);
  });

  testWidgets('reads every setting on its own', variant: platforms, (
    tester,
  ) async {
    await pump(tester);
    for (final title in [
      if (isIos()) 'APPEARANCE' else 'Appearance',
      'Privacy policy',
      'Open-source licenses',
      'Lock vault now',
    ]) {
      expect(
        tester.getSemantics(find.text(title)).label,
        title,
      );
    }
    expect(
      tester.getSemantics(find.text('Theme')).label,
      allOf(startsWith('Theme'), endsWith('System')),
    );
  });

  testWidgets('tells which value is picked', variant: onIos, (tester) async {
    await pump(tester);
    await tap(tester, find.text('Auto-lock'));
    final semantics = tester.getSemantics(find.text('5 minutes'));
    expect(semantics.flagsCollection.isChecked, CheckedState.isTrue);
    expect(
      tester.getSemantics(find.text('Never')).flagsCollection.isChecked,
      CheckedState.isFalse,
    );
  });

  testWidgets('turns the screenshot protection off', variant: platforms, (
    tester,
  ) async {
    final fakes = await pump(tester);
    if (isIos()) {
      // It can't block them, and says so.
      expect(find.textContaining('can’t block screenshots'), findsOneWidget);
      return;
    }
    final toggle = find.byType(isDesktop() ? ShadSwitch : Switch).last;
    await tap(tester, toggle);
    expect(fakes.settings.settings.blockScreenshots, isFalse);
    // The text works too.
    await tap(
      tester,
      find.text(
        isDesktop() ? 'Hide from screen capture' : 'Block screenshots',
      ),
    );
    expect(fakes.settings.settings.blockScreenshots, isTrue);
    expect(fakes.screen.isAppWide, isTrue);
  });

  testWidgets('says when Android always blocks screenshots', (tester) async {
    await pump(tester, prepare: (fakes) => fakes.screen.isAppWideFixed = true);
    expect(find.text('Always on in this Android version'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch).last).onChanged, isNull);
  }, variant: onAndroid);

  testWidgets('tells when a change is not saved', variant: platforms, (
    tester,
  ) async {
    final fakes = await pump(tester);
    fakes.settings.failSave = const AppException(AppError.fileFailed);
    await tap(tester, find.text('Theme'));
    await tap(tester, find.text('Dark'));
    expect(find.text('The file couldn’t be saved.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  testWidgets('opens the privacy policy in the browser', variant: platforms, (
    tester,
  ) async {
    final fakes = await pump(tester);
    await tap(tester, find.text('Privacy policy'));
    expect(fakes.links.opened, [Uri.parse('https://vossken.com/privacy')]);
  });

  testWidgets(
    'tells when the privacy policy can’t be opened',
    variant: platforms,
    (tester) async {
      final fakes = await pump(tester);
      fakes.links.failOpen = true;
      await tap(tester, find.text('Privacy policy'));
      expect(find.text('The link couldn’t be opened.'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    },
  );

  testWidgets('shows the licenses', variant: platforms, (tester) async {
    await pump(tester);
    expect(find.textContaining('by Devlance'), findsOneWidget);
    await tap(tester, find.text('Open-source licenses'));
    expect(find.text('first_package'), findsOneWidget);
    await tap(tester, find.text('second_package'));
    expect(find.textContaining('Text of the second'), findsOneWidget);
  });

  testWidgets('locks with a shortcut', variant: onDesktop, (tester) async {
    await pump(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    expect(find.byType(UnlockScreen), findsOneWidget);
  });

  testWidgets(
    'leaves an open choice when the vault locks',
    variant: platforms,
    (
      tester,
    ) async {
      final fakes = await pump(tester);
      await tap(tester, find.text('Auto-lock'));
      await fakes.session.lock();
      await tester.pumpAndSettle();
      expect(find.byType(UnlockScreen), findsOneWidget);
      expect(find.text('30 minutes'), findsNothing);
    },
  );

  for (final (label, size, scale) in [
    ('small screens', const Size(320, 568), 1.0),
    ('large text', null, 2.0),
  ]) {
    testWidgets('fits $label', variant: platforms, (tester) async {
      await pump(
        tester,
        size: isDesktop() && size != null ? const Size(720, 480) : size,
        textScale: scale,
      );
      expect(tester.takeException(), isNull);
      for (final (setting, value) in [
        ('Auto-lock', 'Never'),
        ('Theme', 'Dark'),
        if (isIos()) ('Clear clipboard', 'Never'),
      ]) {
        await pick(tester, setting, value);
        expect(tester.takeException(), isNull);
      }
      await tap(tester, find.text('Open-source licenses'));
      expect(tester.takeException(), isNull);
    });
  }
}
