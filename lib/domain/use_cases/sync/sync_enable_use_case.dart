import 'dart:typed_data';

import '../../../data/repositories/session/session_repository.dart';
import '../../../data/repositories/sync/sync_repository.dart';
import '../../../utils/bytes.dart';
import '../../../utils/result.dart';
import '../../models/sync/sync_server.dart';

class SyncEnableUseCase {
  const SyncEnableUseCase({
    required this._sessionRepository,
    required this._syncRepository,
  });

  final SessionRepository _sessionRepository;
  final SyncRepository _syncRepository;

  /// Slow. Nothing is sent unless [password] is right. [password] and
  /// [invite] are zeroed. See [SyncRepository.enable].
  Future<Result<void>> enable(
    SyncServer server,
    Uint8List password,
    Uint8List invite, {
    String deviceName = '',
  }) async {
    final verified = await _sessionRepository.verifyPassword(password);
    if (verified is Error<void>) {
      wipe(invite);
      return verified;
    }
    return _syncRepository.enable(server, invite, deviceName: deviceName);
  }
}
