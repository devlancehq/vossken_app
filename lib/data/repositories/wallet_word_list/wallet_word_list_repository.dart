import '../../../utils/result.dart';

/// The public list of words that most crypto wallets use.
abstract class WalletWordListRepository {
  /// The English words, in alphabetical order.
  Future<Result<List<String>>> english();
}
