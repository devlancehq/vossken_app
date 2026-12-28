import 'package:test/test.dart';
import 'package:vossken_core/vossken_core.dart';

void main() {
  test('every code maps back to itself', () {
    for (final e in VosskenError.values) {
      expect(VosskenError.fromWire(e.wire), e);
    }
  });

  test('an unknown code is internal', () {
    expect(VosskenError.fromWire('NEW_CODE'), VosskenError.internal);
    expect(VosskenError.fromWire(''), VosskenError.internal);
  });

  test('toString leaves out the message', () {
    const e = VosskenException(VosskenError.locked, 'The vault is locked.');
    expect(e.toString(), 'VosskenException(LOCKED)');
  });
}
