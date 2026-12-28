import 'package:flutter/foundation.dart';

import '../../../domain/models/credentials/provider_status.dart';
import '../../../utils/result.dart';

/// The app as the system's password and passkey provider.
abstract class CredentialsRepository extends ChangeNotifier {
  /// Known after [refresh].
  ProviderStatus get status;

  /// Call when the app is visible again, because the user changes this in the
  /// system settings.
  Future<void> refresh();

  /// Opens the system screen where the user chooses a provider.
  Future<Result<void>> openSystemSettings();

  /// When a passkey last signed in on this device. Null if it never did.
  Future<Result<DateTime?>> passkeyLastUsed(String itemId, String fieldId);

  /// Deletes what is kept on this device about used passkeys and known apps.
  Future<Result<void>> forget();
}
