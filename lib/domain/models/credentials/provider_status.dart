import 'package:freezed_annotation/freezed_annotation.dart';

part 'provider_status.freezed.dart';

enum ProviderState { off, partly, on }

/// Whether the app is the system's password and passkey provider.
@freezed
abstract class ProviderStatus with _$ProviderStatus {
  const ProviderStatus._();

  const factory ProviderStatus({
    @Default(false) bool supported,
    @Default(false) bool passwordsEnabled,
    @Default(false) bool passkeysEnabled,

    /// Older Android versions support passwords only.
    @Default(false) bool passkeysSupported,

    /// The system's version if it is too old for passwords or passkeys.
    String? outdatedSystem,
  }) = _ProviderStatus;

  /// The system is too old for both passwords and passkeys.
  bool get isSystemTooOld => !supported && outdatedSystem != null;

  /// Partly on: for passwords or passkeys only, although both are supported.
  ProviderState get state => switch ((
    passwordsEnabled,
    passkeysEnabled || !passkeysSupported,
  )) {
    (true, true) => ProviderState.on,
    (false, _) when !passkeysEnabled => ProviderState.off,
    _ => ProviderState.partly,
  };
}
