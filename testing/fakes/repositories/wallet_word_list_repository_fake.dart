import 'package:vossken_app/data/repositories/wallet_word_list/wallet_word_list_repository.dart';
import 'package:vossken_app/utils/result.dart';

class WalletWordListRepositoryFake implements WalletWordListRepository {
  static const words = [
    'apple',
    'orange',
    'orbit',
    'orchard',
    'order',
    'river',
  ];

  @override
  Future<Result<List<String>>> english() async => const Result.ok(words);
}
