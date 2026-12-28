import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/utils/result.dart';

void main() {
  test('never prints the value or the error', () {
    expect(const Result.ok('secret').toString(), isNot(contains('secret')));
    expect(
      const Result<int>.error(FormatException('secret')).toString(),
      isNot(contains('secret')),
    );
  });
}
