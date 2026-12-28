import 'dart:async';

import 'package:vossken_scan/vossken_scan.dart';

/// The scanner stays open until [finish], [fail] or [close].
class VosskenScanFake implements VosskenScan {
  Completer<String?>? _open;
  final texts = <ScanTexts>[];
  int closes = 0;

  void finish(String text) => _open!.complete(text);

  void fail(ScanErrorCode code) => _open!.completeError(ScanException(code));

  @override
  bool get isSupported => true;

  @override
  Future<String?> scan(ScanTexts texts) {
    this.texts.add(texts);
    return (_open = Completer()).future;
  }

  /// What [scanScreen] and [scanImage] find.
  List<String>? found;
  ScanErrorCode? pictureError;

  @override
  Future<List<String>?> scanScreen() async =>
      pictureError == null ? found : throw ScanException(pictureError!);

  @override
  Future<List<String>?> scanImage() => scanScreen();

  @override
  Future<void> close() async {
    closes++;
    final open = _open;
    if (open != null && !open.isCompleted) open.complete(null);
  }
}
