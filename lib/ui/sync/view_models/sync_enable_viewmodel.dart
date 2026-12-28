import 'dart:convert';

import '../../../domain/errors.dart';
import '../../../domain/models/sync/sync_server.dart';
import '../../../domain/use_cases/sync/sync_enable_use_case.dart';
import '../../../utils/result.dart';
import 'sync_setup_viewmodel.dart';

/// Turns sync on, from the server's address to the first upload.
class SyncEnableViewModel extends SyncSetupViewModel {
  SyncEnableViewModel({
    required this._syncEnableUseCase,
    required super.syncRepository,
    required super.scanQrUseCase,
    required super.serverLinkRepository,
    required super.clipboardRepository,
  });

  final SyncEnableUseCase _syncEnableUseCase;

  @override
  bool get takesInvite => true;

  @override
  Future<Result<SyncSetupProblem?>> submit(SyncServer server) async {
    final typedInvite = invite.trim();
    final result = await _syncEnableUseCase.enable(
      server,
      utf8.encode(password),
      utf8.encode(typedInvite),
      deviceName: deviceName,
    );
    return switch (result) {
      Ok() ||
      // Sync is on. The vault logs in with its own key instead.
      Error(
        error: AppException(error: AppError.syncLoginStoreFailed),
      ) => const Result.ok(null),
      Error(error: VosskenException(error: VosskenError.wrongPassword)) =>
        const Result.ok(SyncSetupProblem.wrongPassword),
      Error(error: VosskenException(error: VosskenError.signUpNotAllowed)) =>
        Result.ok(
          typedInvite.isEmpty
              ? SyncSetupProblem.missingInvite
              : SyncSetupProblem.refusedInvite,
        ),
      Error(error: VosskenException(error: VosskenError.conflict)) =>
        const Result.ok(SyncSetupProblem.vaultTaken),
      Error(:final error) => Result.error(error),
    };
  }
}
