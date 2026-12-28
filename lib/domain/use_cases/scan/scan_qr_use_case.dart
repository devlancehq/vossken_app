import '../../../data/repositories/auto_lock/auto_lock_repository.dart';
import '../../../data/repositories/scan/scan_repository.dart';
import '../../../data/repositories/server_link/server_link_repository.dart';
import '../../../utils/result.dart';
import '../../errors.dart';
import '../../models/scan/scan_prompt.dart';
import '../../models/sync/server_link.dart';

/// Scans a QR code into a form. A code of another kind is refused and nothing
/// is opened. Null means that the user closed the scanner.
class ScanQrUseCase {
  const ScanQrUseCase({
    required this._scanRepository,
    required this._autoLockRepository,
    required this._serverLinkRepository,
  });

  final ScanRepository _scanRepository;
  final AutoLockRepository _autoLockRepository;
  final ServerLinkRepository _serverLinkRepository;

  Future<Result<ServerLink?>> scanServerLink(ScanPrompt prompt) async {
    switch (await _scan(prompt)) {
      case Error(:final error):
        return Result.error(error);
      case Ok(value: null):
        return const Result.ok(null);
      case Ok(:final value?):
        final link = Uri.tryParse(value);
        if (link != null) {
          if (_serverLinkRepository.parse(link) case Ok(:final value)) {
            return Result.ok(value);
          }
        }
        return const Result.error(AppException(AppError.scanNotServerCode));
    }
  }

  /// The `otpauth://totp` link. It holds a secret.
  Future<Result<String?>> scanTotp(ScanPrompt prompt) async {
    final scanned = await _scan(prompt);
    if (scanned case Ok(:final value?) when !_isTotp(value)) {
      return const Result.error(AppException(AppError.scanNotTotpCode));
    }
    return scanned;
  }

  /// Like [scanTotp], from a window or a screen the user picks.
  Future<Result<String?>> scanTotpOnScreen() =>
      _findTotp(_scanRepository.scanScreen);

  /// Like [scanTotp], from an image file the user picks.
  Future<Result<String?>> scanTotpInImage() =>
      _findTotp(_scanRepository.scanImage);

  Future<Result<String?>> _findTotp(
    Future<Result<List<String>?>> Function() scan,
  ) async {
    switch (await _autoLockRepository.whileSystemSheet(scan)) {
      case Error(:final error):
        return Result.error(error);
      case Ok(value: null):
        return const Result.ok(null);
      case Ok(value: final texts?):
        final link = texts.where(_isTotp).firstOrNull;
        if (link != null) return Result.ok(link);
        return Result.error(
          AppException(
            texts.isEmpty
                ? AppError.scanNothingFound
                : AppError.scanNotTotpCode,
          ),
        );
    }
  }

  static bool _isTotp(String text) =>
      text.toLowerCase().startsWith('otpauth://totp/');

  Future<Result<String?>> _scan(ScanPrompt prompt) =>
      _autoLockRepository.whileSystemSheet(() => _scanRepository.scan(prompt));
}
