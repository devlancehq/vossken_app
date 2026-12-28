import 'package:flutter/services.dart';

import '../../../utils/result.dart';
import 'wallet_word_list_repository.dart';

class WalletWordListRepositoryLocal implements WalletWordListRepository {
  WalletWordListRepositoryLocal({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  @override
  Future<Result<List<String>>> english() async {
    try {
      final text = await _bundle.loadString('assets/wallet_words_en.txt');
      return Result.ok(List.unmodifiable(text.trim().split('\n')));
    } on Exception catch (e) {
      return Result.error(e);
    }
  }
}
