import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:vossken_shield/vossken_shield.dart';

class VosskenShieldFake implements VosskenShield {
  final captures = StreamController<bool>.broadcast();
  final locks = StreamController<void>.broadcast();

  /// The sensitive text on the clipboard.
  String? clipboard;
  Duration? expiry;
  bool isCaptured = false;
  bool isCovered = false;
  bool coverBlocksCapture = false;

  /// The values passed to [setSecureScreen].
  final secureCalls = <bool>[];
  bool get isSecure => secureCalls.isNotEmpty && secureCalls.last;

  /// Every call fails while this is set.
  bool fails = false;

  Future<void> close() async {
    await captures.close();
    await locks.close();
  }

  @override
  Future<void> copySensitive(Uint8List value, {Duration? expiry}) async {
    final text = utf8.decode(value);
    value.fillRange(0, value.length, 0);
    _check();
    clipboard = text;
    this.expiry = expiry;
  }

  @override
  Future<void> clearClipboardIfOurs() async {
    _check();
    clipboard = null;
  }

  @override
  Future<void> setSecureScreen({required bool enabled}) async {
    _check();
    secureCalls.add(enabled);
  }

  @override
  Future<bool> isScreenCaptured() async {
    _check();
    return isCaptured;
  }

  @override
  Stream<bool> get screenCaptureChanges => captures.stream;

  @override
  Future<void> setPrivacyCover({required bool enabled}) async {
    _check();
    isCovered = enabled;
  }

  @override
  Future<bool> privacyCoverBlocksCapture() async {
    _check();
    return coverBlocksCapture;
  }

  @override
  Stream<void> get systemLocks => locks.stream;

  void _check() {
    if (fails) throw const ShieldException();
  }
}
