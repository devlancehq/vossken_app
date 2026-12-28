import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/models/settings/app_theme_mode.dart';

/// The parts of the macOS window that Flutter doesn't draw.
class WindowService {
  const WindowService();

  static const _channel = MethodChannel('vossken/window');

  /// Makes the title bar match the app. Does nothing on other systems.
  Future<void> setThemeMode(AppThemeMode mode) async {
    if (defaultTargetPlatform != TargetPlatform.macOS) return;
    try {
      await _channel.invokeMethod<void>('setThemeMode', mode.name);
    } on PlatformException {
      // Only the look of the title bar is off.
    } on MissingPluginException {
      // As above.
    }
  }
}
