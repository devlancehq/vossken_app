import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/ui/core/item_letters.dart';

void main() {
  for (final (name, letters) in const [
    ('test version 1', 'TV'),
    ('Hetzner Cloud API', 'HC'),
    ('Test', 'TE'),
    ('X', 'X'),
    ('1Password', '1P'),
    ('  spaced   out ', 'SO'),
    ('Work – Mail', 'WM'),
    ('GitHub (work)', 'GW'),
    ("Don't", 'DO'),
    ('Wi-Fi', 'WI'),
    ('🏠 Router', 'RO'),
    ('été élan', 'ÉÉ'),
    ('e\u0301cole', 'E\u0301C'),
    ('银行 卡', '银卡'),
    ('🏠', null),
    ('–', null),
    ('', null),
  ]) {
    test('"$name" is ${letters ?? 'left to the icon'}', () {
      expect(itemLetters(name), letters);
    });
  }
}
