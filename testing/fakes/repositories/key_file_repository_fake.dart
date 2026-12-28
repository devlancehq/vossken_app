import 'package:vossken_app/data/repositories/key_file/key_file_repository.dart';
import 'package:vossken_app/domain/models/item/field_value.dart';
import 'package:vossken_app/utils/result.dart';

class KeyFileRepositoryFake implements KeyFileRepository {
  KeyFileRepositoryFake({List<String>? log}) : log = log ?? [];

  final List<String> log;

  /// What [pick] returns. Null cancels.
  Result<KeyValue?> picked = const Result.ok(null);

  /// The keys that were saved as files, in order.
  final saved = <KeyValue>[];

  @override
  Future<Result<KeyValue?>> pick() async => picked;

  @override
  Future<Result<bool>> save(KeyValue key) async {
    saved.add(key);
    return const Result.ok(true);
  }

  @override
  Future<Result<void>> deleteLeftovers() async {
    log.add('deleteKeyFiles');
    return const Result.ok(null);
  }
}
