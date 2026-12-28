import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/wallet_word_list/wallet_word_list_repository_local.dart';
import 'package:vossken_app/utils/result.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('reads the whole list in order', () async {
    final result = await WalletWordListRepositoryLocal().english();
    final words = (result as Ok<List<String>>).value;
    expect(words, hasLength(2048));
    expect(words.first, 'abandon');
    expect(words.last, 'zoo');
    expect(words, [...words]..sort());
  });
}
