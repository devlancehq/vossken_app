import 'package:vossken_app/data/repositories/generator/generator_repository.dart';
import 'package:vossken_app/domain/models/generator/password_options.dart';
import 'package:vossken_app/utils/result.dart';

/// Gives a new, predictable value every time.
class GeneratorRepositoryFake implements GeneratorRepository {
  /// The next call fails with the error, once.
  Exception? failNext;

  /// The options of every call.
  final List<PasswordOptions> requests = [];

  @override
  Future<Result<String>> generate(PasswordOptions options) async {
    requests.add(options);
    final error = failNext;
    failNext = null;
    if (error != null) return Result.error(error);
    final count = requests.length;
    return Result.ok(switch (options.mode) {
      GeneratorMode.random => '$count'.padRight(options.length, 'x'),
      GeneratorMode.passphrase => [
        for (var i = 1; i <= options.words; i++) 'word$count$i',
      ].join('-'),
    });
  }
}
