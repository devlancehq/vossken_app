import 'package:flutter/foundation.dart';

import '../../../utils/result.dart';

/// Protection against screen capture. Android blocks captures and macOS asks
/// the system to leave the windows out. iOS can't do either, so hide secrets
/// while [isCaptured].
abstract class ScreenProtectionRepository extends ChangeNotifier {
  /// Whether the screen is being recorded or mirrored. Only iOS reports it.
  /// True if it can't be read.
  bool get isCaptured;

  /// Whether a screen that shows a secret holds the protection.
  bool get isProtecting;

  /// Whether the whole app is protected.
  bool get isAppWide;

  /// Whether the system protects the whole app whatever [setAppWide] says, as
  /// Android does before version 13.
  bool get isAppWideFixed;

  /// Turns on the app switcher cover and follows [isCaptured]. Call this once
  /// when the app starts.
  Future<Result<void>> start();

  /// Call before showing a secret, and don't show it if this fails. Pair each
  /// success with a [release].
  Future<Result<void>> protect();

  Future<Result<void>> release();

  /// Turning this off keeps the protection of screens that called [protect].
  Future<Result<void>> setAppWide({required bool enabled});
}
