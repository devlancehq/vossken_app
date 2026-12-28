import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/clipboard/clipboard_repository.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/utils/bytes.dart';
import 'package:vossken_app/utils/result.dart';

class ClipboardRepositoryFake extends Fake
    with ChangeNotifier
    implements ClipboardRepository {
  ClipboardRepositoryFake({List<String>? log}) : log = log ?? [];

  final List<String> log;
  String? sensitive;
  bool failCopy = false;

  /// What [paste] returns.
  String? text;
  Duration? expiry;

  @override
  void setExpiry(Duration? expiry) => this.expiry = expiry;

  @override
  Future<Result<void>> copySensitive(Uint8List value) async {
    sensitive = utf8.decode(value);
    wipe(value);
    if (failCopy) {
      return const Result.error(AppException(AppError.clipboardFailed));
    }
    return const Result.ok(null);
  }

  String? plain;

  @override
  Future<Result<void>> copyPlain(String value) async {
    if (failCopy) {
      return const Result.error(AppException(AppError.clipboardFailed));
    }
    plain = value;
    return const Result.ok(null);
  }

  @override
  Future<Result<String?>> paste() async => Result.ok(text);

  @override
  Future<Result<void>> clear() async {
    log.add('clearClipboard');
    sensitive = null;
    return const Result.ok(null);
  }
}
