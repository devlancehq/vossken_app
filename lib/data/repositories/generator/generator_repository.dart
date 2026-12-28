import '../../../domain/models/generator/password_options.dart';
import '../../../utils/result.dart';

abstract class GeneratorRepository {
  /// Makes a password or a passphrase. Needs no vault.
  Future<Result<String>> generate(PasswordOptions options);
}
