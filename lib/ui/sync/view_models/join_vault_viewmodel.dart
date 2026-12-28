import 'dart:convert';

import '../../../domain/errors.dart';
import '../../../domain/models/sync/sync_server.dart';
import '../../../domain/models/sync/vault_id.dart';
import '../../../domain/use_cases/vault/vault_setup_use_case.dart';
import '../../../utils/result.dart';
import 'sync_setup_viewmodel.dart';

/// Makes a vault from a server the vault of a device without one.
class JoinVaultViewModel extends SyncSetupViewModel {
  JoinVaultViewModel({
    required this._vaultSetupUseCase,
    required super.syncRepository,
    required super.scanQrUseCase,
    required super.serverLinkRepository,
    required super.clipboardRepository,
  });

  final VaultSetupUseCase _vaultSetupUseCase;

  String _vaultId = '';
  String _secretKey = '';

  /// The vault is on the server already.
  @override
  bool get takesInvite => false;

  @override
  bool get canFinish =>
      super.canFinish && _vaultId.trim().isNotEmpty && _secretKey.isNotEmpty;

  void setVaultId(String value) {
    if (value == _vaultId) return;
    _vaultId = value;
    clearProblem();
  }

  void setSecretKey(String value) {
    final trimmed = value.trim();
    if (trimmed == _secretKey) return;
    _secretKey = trimmed;
    clearProblem();
  }

  @override
  Future<Result<SyncSetupProblem?>> submit(SyncServer server) async {
    final vaultId = parseVaultId(_vaultId);
    if (vaultId == null) {
      return const Result.ok(SyncSetupProblem.invalidVaultId);
    }
    final result = await _vaultSetupUseCase.join(
      server,
      vaultId,
      utf8.encode(password),
      utf8.encode(_secretKey),
      deviceName: deviceName,
    );
    switch (result) {
      case Ok():
        _secretKey = '';
        return const Result.ok(null);
      case Error(error: VosskenException(error: VosskenError.wrongPassword)):
        return const Result.ok(SyncSetupProblem.wrongKeys);
      case Error(error: VosskenException(error: VosskenError.invalidArgument)):
        // The server and the vault ID were checked before.
        return const Result.ok(SyncSetupProblem.invalidSecretKey);
      case Error(error: VosskenException(error: VosskenError.conflict)):
        return const Result.error(AppException(AppError.vaultExists));
      case Error(:final error):
        return Result.error(error);
    }
  }

  @override
  void dispose() {
    _secretKey = '';
    super.dispose();
  }
}
