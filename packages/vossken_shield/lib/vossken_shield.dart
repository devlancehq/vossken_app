/// Sensitive clipboard, screen-capture protection and device-lock events.
library;

import 'dart:async';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';

import 'src/messages.g.dart';

class ShieldException implements Exception {
  const ShieldException();

  @override
  String toString() => 'ShieldException';
}

class VosskenShield {
  VosskenShield({@visibleForTesting ShieldHostApi? api})
    : _api = api ?? ShieldHostApi();

  final ShieldHostApi _api;
  late final _events = _ShieldEvents();

  /// Copies UTF-8 text marked as sensitive, for this device only. iOS
  /// deletes it after [expiry], even if the app is closed. Null keeps it.
  /// Other platforms ignore [expiry]. [value] is zeroed when the call ends.
  Future<void> copySensitive(Uint8List value, {Duration? expiry}) async {
    try {
      await _guard(() => _api.copySensitive(value, expiry?.inSeconds));
    } finally {
      value.fillRange(0, value.length, 0);
    }
  }

  /// Clears the clipboard only if it still holds the last copied value.
  Future<void> clearClipboardIfOurs() => _guard(_api.clearClipboardIfOurs);

  /// Android blocks captures of the window. macOS asks the system to leave
  /// the windows out, which not every capture tool honours. iOS can't block
  /// captures: hide secrets while [isScreenCaptured] instead.
  Future<void> setSecureScreen({required bool enabled}) =>
      _guard(() => _api.setSecureScreen(enabled));

  /// Whether the screen is being recorded or mirrored. Only iOS reports it.
  Future<bool> isScreenCaptured() => _guard(_api.isScreenCaptured);

  /// Changes of [isScreenCaptured].
  Stream<bool> get screenCaptureChanges => _events.capture.stream;

  /// Hides the app's content in the app switcher.
  Future<void> setPrivacyCover({required bool enabled}) =>
      _guard(() => _api.setPrivacyCover(enabled));

  /// Whether the privacy cover also blocks captures of the whole app, as it
  /// does before Android 13.
  Future<bool> privacyCoverBlocksCapture() =>
      _guard(_api.privacyCoverBlocksCapture);

  /// The device locked, went to sleep or turned its screen off.
  Stream<void> get systemLocks => _events.locks.stream;

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException {
      throw const ShieldException();
    }
  }
}

/// Listens to the native side once something listens here.
class _ShieldEvents implements ShieldFlutterApi {
  late final capture = StreamController<bool>.broadcast(onListen: _start);
  late final locks = StreamController<void>.broadcast(onListen: _start);

  void _start() => ShieldFlutterApi.setUp(this);

  @override
  void onScreenCaptureChanged(bool captured) => capture.add(captured);

  @override
  void onSystemLocked() => locks.add(null);
}
