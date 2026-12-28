import '../../../utils/result.dart';

abstract class LinkRepository {
  /// Opens [link] in the browser. Only http and https links are allowed.
  Future<Result<void>> open(Uri link);
}
