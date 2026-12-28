import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/models/sync/vault_id.dart';

void main() {
  const id = '7c3e91a05bd42f68e0b7134d8a9f62c5';

  test('reads an ID in groups, in capitals and with spaces around it', () {
    expect(parseVaultId(id), id);
    expect(parseVaultId(' 7C3E 91A0 5bd4 2f68 e0b7 134d 8a9f 62c5\n'), id);
    expect(parseVaultId('7c3e91a0-5bd42f68-e0b7134d-8a9f62c5'), id);
  });

  test('refuses anything else', () {
    expect(parseVaultId(''), isNull);
    expect(parseVaultId(id.substring(1)), isNull);
    expect(parseVaultId('${id}0'), isNull);
    expect(parseVaultId(id.replaceFirst('7', 'g')), isNull);
  });
}
