// Checks that the committed files agree with each other: the header matches
// the lock, and the generated bindings cover exactly the header's functions.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:test/test.dart';

final _root = Directory.current.path;

Set<String> _names(String path, RegExp pattern) => {
  for (final m in pattern.allMatches(File('$_root/$path').readAsStringSync()))
    m.group(1)!,
};

void main() {
  test('the header matches libvossken.lock', () {
    final lock = jsonDecode(
      File('$_root/libvossken.lock').readAsStringSync(),
    ) as Map<String, Object?>;
    final files = lock['files']! as Map<String, Object?>;
    final header = File('$_root/include/libvossken.h').readAsBytesSync();
    expect(sha256.convert(header).toString(), files['libvossken.h']);
  });

  test('the bindings cover every function in the header', () {
    final header = _names(
      'include/libvossken.h',
      RegExp(r'^extern \w+\*? (vossken_\w+)\(', multiLine: true),
    );
    final bound = _names(
      'lib/src/ffi/libvossken.g.dart',
      RegExp(r'external \S+ (vossken_\w+)\('),
    );
    expect(header, hasLength(71));
    expect(bound, header);
  });
}
