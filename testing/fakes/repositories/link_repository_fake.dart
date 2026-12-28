import 'package:vossken_app/data/repositories/link/link_repository.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/utils/result.dart';

class LinkRepositoryFake implements LinkRepository {
  /// The links that were opened, in order.
  final opened = <Uri>[];
  bool failOpen = false;

  @override
  Future<Result<void>> open(Uri link) async {
    if (failOpen) {
      return const Result.error(AppException(AppError.linkNotOpened));
    }
    opened.add(link);
    return const Result.ok(null);
  }
}
