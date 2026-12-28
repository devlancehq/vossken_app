import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/services/window_service.dart';
import 'package:vossken_app/domain/models/settings/app_theme_mode.dart';

void main() {
  const channel = MethodChannel('vossken/window');
  const service = WindowService();
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      messenger.setMockMethodCallHandler(channel, null);
    });
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
  });

  test('tells the window which theme the app has', () async {
    for (final mode in AppThemeMode.values) {
      await service.setThemeMode(mode);
      expect(calls.last, isMethodCall('setThemeMode', arguments: mode.name));
    }
  });

  test('does nothing on other systems', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await service.setThemeMode(AppThemeMode.dark);
    expect(calls, isEmpty);
  });

  test('ignores a window that can not be changed', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) => throw PlatformException(code: 'failed'),
    );
    await service.setThemeMode(AppThemeMode.dark);
    messenger.setMockMethodCallHandler(channel, null);
    await service.setThemeMode(AppThemeMode.dark);
  });
}
