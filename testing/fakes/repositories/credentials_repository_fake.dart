import 'package:vossken_app/data/repositories/credentials/credentials_repository.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/domain/models/credentials/provider_status.dart';
import 'package:vossken_app/utils/result.dart';

class CredentialsRepositoryFake extends CredentialsRepository {
  CredentialsRepositoryFake({List<String>? log}) : log = log ?? [];

  final List<String> log;

  /// What [refresh] finds.
  ProviderStatus nextStatus = const ProviderStatus();
  bool canOpenSettings = true;

  /// By `itemId/fieldId`.
  final lastUsed = <String, DateTime>{};

  @override
  ProviderStatus status = const ProviderStatus();

  @override
  Future<void> refresh() async {
    // Like the system, never answers at once.
    await Future<void>.value();
    status = nextStatus;
    notifyListeners();
  }

  @override
  Future<Result<void>> openSystemSettings() async {
    log.add('openSystemSettings');
    return canOpenSettings
        ? const Result.ok(null)
        : const Result.error(AppException(AppError.systemSettingsUnavailable));
  }

  bool suggestAccounts = false;
  AppError? failSuggest;

  @override
  Future<Result<void>> setSuggestAccounts({required bool enabled}) async {
    if (failSuggest case final error?) {
      return Result.error(AppException(error));
    }
    suggestAccounts = enabled;
    return const Result.ok(null);
  }

  @override
  Future<Result<DateTime?>> passkeyLastUsed(
    String itemId,
    String fieldId,
  ) async => Result.ok(lastUsed['$itemId/$fieldId']);

  @override
  Future<Result<void>> forget() async {
    log.add('forgetPasskeys');
    return const Result.ok(null);
  }
}
