import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/settings/app_theme_mode.dart';
import 'package:vossken_app/domain/models/settings/auto_lock.dart';
import 'package:vossken_app/domain/models/settings/clipboard_expiry.dart';
import 'package:vossken_app/ui/settings/view_models/settings_viewmodel.dart';
import 'package:vossken_app/utils/result.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  late AppFakes fakes;
  late SettingsViewModel viewModel;

  setUp(() {
    fakes = AppFakes()..unlock();
    viewModel = fakes.settingsViewModel();
  });
  tearDown(() => viewModel.dispose());

  test('puts changes into effect and saves them', () async {
    var changes = 0;
    viewModel.addListener(() => changes++);
    await viewModel.setAutoLock.execute(AutoLock.thirtyMinutes);
    await viewModel.setClipboardExpiry.execute(ClipboardExpiry.never);
    await viewModel.setThemeMode.execute(AppThemeMode.dark);
    expect(changes, 3);

    expect(fakes.autoLock.timeout, const Duration(minutes: 30));
    expect(fakes.clipboard.expiry, isNull);
    expect(viewModel.autoLock, AutoLock.thirtyMinutes);
    expect(viewModel.clipboardExpiry, ClipboardExpiry.never);
    expect(viewModel.themeMode, AppThemeMode.dark);
  });

  test('keeps a change that could not be saved, but tells', () async {
    fakes.settings.failSave = const AppException(AppError.fileFailed);
    await viewModel.setAutoLock.execute(AutoLock.tenMinutes);
    expect(viewModel.setAutoLock.result, isA<Error<void>>());
    expect(viewModel.autoLock, AutoLock.tenMinutes);
    expect(fakes.autoLock.timeout, const Duration(minutes: 10));
  });

  test('blocks screenshots in the whole app', () async {
    expect(viewModel.blockScreenshots, isTrue);
    await viewModel.setBlockScreenshots.execute(false);
    expect(viewModel.blockScreenshots, isFalse);
    expect(fakes.screen.isAppWide, isFalse);
    await viewModel.setBlockScreenshots.execute(true);
    expect(fakes.screen.isAppWide, isTrue);
  });

  test('never shows a protection that failed', () async {
    await viewModel.setBlockScreenshots.execute(false);
    fakes.screen.failAppWide = true;
    await viewModel.setBlockScreenshots.execute(true);
    expect(viewModel.setBlockScreenshots.result, isA<Error<void>>());
    expect(viewModel.blockScreenshots, isFalse);
  });

  test('shows screenshots as blocked where the system decides', () async {
    await viewModel.setBlockScreenshots.execute(false);
    fakes.screen.isAppWideFixed = true;
    expect(viewModel.canChangeScreenshots, isFalse);
    expect(viewModel.blockScreenshots, isTrue);
  });

  test('locks the vault', () async {
    await viewModel.lock.execute();
    expect(fakes.session.isUnlocked, isFalse);
  });
}
