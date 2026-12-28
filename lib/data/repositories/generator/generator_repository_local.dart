import '../../../domain/models/generator/password_options.dart';
import '../../../utils/result.dart';
import '../../services/vault_session.dart';
import 'generator_mapper.dart';
import 'generator_repository.dart';

class GeneratorRepositoryLocal implements GeneratorRepository {
  GeneratorRepositoryLocal({required this._session});

  final VaultSession _session;

  @override
  Future<Result<String>> generate(PasswordOptions options) =>
      _session.runWithoutVault(
        (core) async => passwordFromJson(
          await core.generatePassword(passwordOptionsToJson(options)),
        ),
      );
}
