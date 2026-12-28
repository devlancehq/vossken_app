import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/services/core_json.dart';
import 'package:vossken_core/vossken_core.dart';

void main() {
  final malformed = throwsA(
    isA<VosskenException>().having(
      (e) => e.error,
      'error',
      VosskenError.internal,
    ),
  );

  test('reads values of the right type', () {
    final json = <String, Object?>{'s': 'text', 'i': 3, 'b': true};
    expect(str(json, 's'), 'text');
    expect(optStr(json, 'missing'), isNull);
    expect(integer(json, 'i'), 3);
    expect(boolean(json, 'b'), isTrue);
    expect(optBool(json, 'missing'), isFalse);
    expect(strings(['a', 'b']), ['a', 'b']);
  });

  test('refuses missing keys and wrong types', () {
    final json = <String, Object?>{'s': 1, 'i': '3', 'b': 'true'};
    expect(() => map(null), malformed);
    expect(() => list('x'), malformed);
    expect(() => strings(['a', 1]), malformed);
    expect(() => str(json, 'missing'), malformed);
    expect(() => str(json, 's'), malformed);
    expect(() => optStr(json, 's'), malformed);
    expect(() => integer(json, 'i'), malformed);
    expect(() => boolean(json, 'missing'), malformed);
    expect(() => optBool(json, 'b'), malformed);
  });
}
