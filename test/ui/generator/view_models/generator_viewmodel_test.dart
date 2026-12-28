import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/generator/password_options.dart';
import 'package:vossken_app/domain/models/password_strength/password_strength.dart';
import 'package:vossken_app/ui/generator/view_models/generator_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  late AppFakes fakes;

  setUp(() => fakes = AppFakes());

  /// Runs [body] with a generator that is on the screen.
  Future<void> run(
    WidgetTester tester,
    Future<void> Function(GeneratorViewModel generator) body,
  ) async {
    final generator = fakes.passwordGenerator();
    unawaited(generator.setOnScreen(true));
    await tester.idle();
    await body(generator);
    generator.dispose();
    await tester.idle();
    expect(fakes.screen.holders, 0);
  }

  int saves() => fakes.log.where((entry) => entry == 'setGenerator').length;

  testWidgets('starts with a password from the last options', (tester) async {
    const saved = PasswordOptions(length: 32, symbols: false);
    fakes.settings.settings = fakes.settings.settings.copyWith(
      generator: saved,
    );
    await run(tester, (generator) async {
      expect(fakes.generator.requests, [saved]);
      expect(generator.visiblePassword, hasLength(32));
      expect(generator.strength, isNot(PasswordStrength.none));
      expect(generator.size, 32);
      expect(generator.isOn(GeneratorOption.symbols), isFalse);
    });
    expect(saves(), 0);
  });

  testWidgets('makes a new password for every change', (tester) async {
    await run(tester, (generator) async {
      generator.setMode(GeneratorMode.passphrase);
      await tester.idle();
      expect(
        (generator.minSize, generator.size, generator.maxSize),
        (3, 5, 10),
      );
      generator.setSize(4);
      await tester.idle();
      expect(generator.password, 'word31-word32-word33-word34');

      // Each mode keeps its own size.
      generator.setMode(GeneratorMode.random);
      await tester.idle();
      expect(generator.size, 20);

      final before = generator.password;
      await generator.generate.execute();
      await tester.idle();
      expect(generator.password, isNot(before));
    });
  });

  testWidgets('ends with the newest options when they change quickly', (
    tester,
  ) async {
    await run(tester, (generator) async {
      for (var size = 21; size <= 40; size++) {
        generator.setSize(size);
      }
      await tester.idle();
      expect(generator.password, hasLength(40));
      expect(fakes.generator.requests.length, lessThan(5));

      expect(saves(), 0);
      await tester.pump(const Duration(seconds: 1));
      expect(saves(), 1);
      expect(fakes.settings.settings.generator.length, 40);
    });
  });

  testWidgets('saves the options when it closes early', (tester) async {
    await run(tester, (generator) async => generator.setSize(9));
    expect(fakes.settings.settings.generator.length, 9);
  });

  testWidgets('keeps sizes in range', (tester) async {
    await run(tester, (generator) async {
      generator.setSize(1000);
      expect(generator.size, PasswordOptions.maxLength);
      generator.setSize(0);
      expect(generator.size, PasswordOptions.minLength);
    });
  });

  testWidgets('always keeps one kind of character', (tester) async {
    await run(tester, (generator) async {
      for (final option in const [
        GeneratorOption.lower,
        GeneratorOption.upper,
        GeneratorOption.digits,
      ]) {
        expect(generator.canChange(option), isTrue);
        generator.setOption(option, on: false);
      }
      expect(generator.canChange(GeneratorOption.symbols), isFalse);
      expect(generator.canChange(GeneratorOption.noLookAlikes), isTrue);
      generator.setOption(GeneratorOption.symbols, on: false);
      expect(generator.isOn(GeneratorOption.symbols), isTrue);
    });
  });

  testWidgets('changes each option of a mode', (tester) async {
    await run(tester, (generator) async {
      for (final mode in GeneratorMode.values) {
        generator.setMode(mode);
        for (final option in GeneratorOption.of(mode)) {
          final before = generator.isOn(option);
          generator.setOption(option, on: !before);
          expect(generator.isOn(option), !before);
          generator.setOption(option, on: before);
        }
      }
    });
  });

  testWidgets('follows options that were changed elsewhere', (tester) async {
    await run(tester, (generator) async {
      await fakes.settings.setGenerator(const PasswordOptions(length: 50));
      await tester.idle();
      expect(generator.password, hasLength(50));

      // Its own change is newer.
      generator.setSize(12);
      await fakes.settings.setGenerator(const PasswordOptions(length: 60));
      await tester.idle();
      expect(generator.password, hasLength(12));
    });
  });

  testWidgets('copies the password', (tester) async {
    await run(tester, (generator) async {
      await generator.copy.execute();
      await tester.idle();
      expect(fakes.clipboard.sensitive, generator.password);
      expect(generator.isCopied, isTrue);
      await tester.pump(const Duration(seconds: 3));
      expect(generator.isCopied, isFalse);

      // A new password isn't copied yet.
      await generator.copy.execute();
      await tester.idle();
      await generator.generate.execute();
      await tester.idle();
      expect(generator.isCopied, isFalse);

      fakes.clipboard.failCopy = true;
      await generator.copy.execute();
      await tester.idle();
      expect(generator.isCopied, isFalse);
      expect(generator.copy.result, isA<Error<void>>());
    });
  });

  testWidgets('keeps the password when making another one fails', (
    tester,
  ) async {
    await run(tester, (generator) async {
      final before = generator.password;
      fakes.generator.failNext = const VosskenException(
        VosskenError.internal,
        'Test',
      );
      await generator.generate.execute();
      await tester.idle();
      expect(generator.generate.result, isA<Error<void>>());
      expect(generator.password, before);
    });
  });

  testWidgets('protects the screen only while it is seen', (tester) async {
    await run(tester, (generator) async {
      expect(fakes.screen.holders, 1);
      await generator.setOnScreen(false);
      await tester.idle();
      expect(fakes.screen.holders, 0);
      expect(generator.visiblePassword, isNull);

      // Changing back and forth ends right.
      for (final isOnScreen in [true, false, true]) {
        unawaited(generator.setOnScreen(isOnScreen));
      }
      await tester.idle();
      expect(fakes.screen.holders, 1);
      expect(generator.visiblePassword, generator.password);
    });
  });

  testWidgets('hides the password while the screen is recorded', (
    tester,
  ) async {
    await run(tester, (generator) async {
      fakes.screen.isCaptured = true;
      expect(generator.visiblePassword, isNull);
      expect(generator.hiddenReason, AppError.screenCaptured);
      fakes.screen.isCaptured = false;
      expect(generator.visiblePassword, isNotNull);
    });
  });

  testWidgets('stays hidden when the screen can not be protected', (
    tester,
  ) async {
    fakes.screen.failProtect = true;
    await run(tester, (generator) async {
      expect(generator.visiblePassword, isNull);
      expect(generator.hiddenReason, AppError.screenProtectionFailed);
    });
  });
}
