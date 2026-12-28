import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/utils/bytes.dart';

void main() {
  test('wipe zeroes the buffer', () {
    final bytes = Uint8List.fromList([1, 2, 3]);
    wipe(bytes);
    expect(bytes, [0, 0, 0]);
  });

  test('bytesEqual compares content and length', () {
    final a = Uint8List.fromList([1, 2]);
    expect(bytesEqual(a, Uint8List.fromList([1, 2])), isTrue);
    expect(bytesEqual(a, Uint8List.fromList([1, 3])), isFalse);
    expect(bytesEqual(a, Uint8List.fromList([1])), isFalse);
  });
}
