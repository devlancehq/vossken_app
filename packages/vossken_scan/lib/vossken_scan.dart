/// QR scanning with the camera on Android and iOS, and from the screen or an
/// image on macOS.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'src/messages.g.dart';

/// The longest text the scanner returns, in UTF-8 bytes.
const maxScanBytes = 2048;

enum ScanErrorCode {
  /// This device has no camera or no scanner of this type.
  unavailable,

  /// This version of macOS can't scan the screen.
  screenUnavailable,

  /// The scanner is already open.
  busy,

  /// The camera permission was refused.
  denied,

  /// The code holds more than [maxScanBytes].
  tooLarge,

  /// The camera stopped working, or the image can't be read.
  failed,
}

class ScanException implements Exception {
  const ScanException(this.code);

  final ScanErrorCode code;

  @override
  String toString() => 'ScanException(${code.name})';
}

class ScanTexts {
  const ScanTexts({
    required this.title,
    required this.hint,
    required this.details,
    required this.close,
    required this.instead,
    required this.torch,
    required this.hidden,
  });

  final String title;

  /// Shown under the viewfinder.
  final String hint;

  /// Shown below [hint], smaller.
  final String details;

  /// The close button.
  final String close;

  /// A second button that closes the scanner, to type the code instead.
  final String instead;

  /// Names the button for the light.
  final String torch;

  /// iOS: shown instead of the camera while the screen is captured.
  final String hidden;
}

class VosskenScan {
  VosskenScan({@visibleForTesting ScanHostApi? api})
    : _api = api ?? ScanHostApi();

  final ScanHostApi _api;

  /// Whether [scan] works on this platform.
  bool get isSupported => switch (defaultTargetPlatform) {
    TargetPlatform.android || TargetPlatform.iOS => true,
    _ => false,
  };

  bool get _isDesktop => defaultTargetPlatform == TargetPlatform.macOS;

  /// Asks for the camera if needed, then returns the text of the first QR
  /// code, or null if the scanner was closed. Camera frames stay in native
  /// code.
  Future<String?> scan(ScanTexts texts) async {
    if (!isSupported) throw const ScanException(ScanErrorCode.unavailable);
    final text = await _guard(
      () => _api.scan(
        ScanTextsMessage(
          title: texts.title,
          hint: texts.hint,
          details: texts.details,
          close: texts.close,
          instead: texts.instead,
          torch: texts.torch,
          hidden: texts.hidden,
        ),
      ),
    );
    if (text != null && _isTooLarge(text)) {
      throw const ScanException(ScanErrorCode.tooLarge);
    }
    return text;
  }

  /// macOS: lets the user pick a window or a screen and returns the texts of
  /// the QR codes in it, or null if they picked none. The picture stays in
  /// native code and is never saved.
  Future<List<String>?> scanScreen() => _scanPicture(_api.scanScreen);

  /// macOS: like [scanScreen], from an image file.
  Future<List<String>?> scanImage() => _scanPicture(_api.scanImage);

  Future<List<String>?> _scanPicture(
    Future<List<String>?> Function() scan,
  ) async {
    if (!_isDesktop) throw const ScanException(ScanErrorCode.unavailable);
    final texts = await _guard(scan);
    if (texts == null || texts.isEmpty) return texts;
    final result = [
      for (final text in texts)
        if (!_isTooLarge(text)) text,
    ];
    if (result.isEmpty) throw const ScanException(ScanErrorCode.tooLarge);
    return result;
  }

  static bool _isTooLarge(String text) =>
      utf8.encode(text).length > maxScanBytes;

  /// Closes an open scanner, which then returns null.
  Future<void> close() async {
    if (isSupported || _isDesktop) await _guard(_api.close);
  }

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException catch (e) {
      throw ScanException(
        ScanErrorCode.values.asNameMap()[e.code] ?? ScanErrorCode.failed,
      );
    }
  }
}
