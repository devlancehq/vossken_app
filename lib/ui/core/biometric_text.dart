import 'package:flutter/foundation.dart';

import '../../domain/models/biometric/biometric_gate.dart';
import '../../domain/models/biometric/biometric_prompt.dart';
import '../../domain/models/biometric/biometric_support.dart';
import '../../l10n/l10n.dart';

bool get _isDesktop => switch (defaultTargetPlatform) {
  TargetPlatform.macOS ||
  TargetPlatform.linux ||
  TargetPlatform.windows => true,
  _ => false,
};

extension BiometricKindText on BiometricKind {
  BiometricPrompt unlockPrompt(AppLocalizations l10n) => BiometricPrompt(
    title: l10n.unlockPromptTitle,
    subtitle: l10n.unlockSubtitleBiometric(name),
    reason: _isDesktop
        ? l10n.unlockPromptReasonDesktop
        : l10n.unlockPromptReason,
    // Android has one button, which leads back to the password.
    cancel: defaultTargetPlatform == TargetPlatform.android
        ? l10n.unlockPromptPassword
        : l10n.cancelAction,
    fallback: l10n.unlockPromptPassword,
  );

  BiometricPrompt enablePrompt(AppLocalizations l10n) => BiometricPrompt(
    title: l10n.biometricEnableTitle(name),
    subtitle: l10n.biometricEnablePromptSubtitle,
    reason: _isDesktop
        ? l10n.biometricEnablePromptReasonDesktop
        : l10n.biometricEnableTitle(name),
    cancel: l10n.cancelAction,
  );

  /// What to do before biometric unlock can be turned on.
  String notEnrolled(AppLocalizations l10n) => _isDesktop
      ? l10n.settingsBiometricNotEnrolledDesktop
      : l10n.settingsBiometricNotEnrolled(name);
}

extension BiometricReasonText on BiometricReason {
  String text(AppLocalizations l10n, BiometricKind kind) => switch (this) {
    BiometricReason.restart =>
      _isDesktop
          ? l10n.unlockAfterRestartDesktop(kind.name)
          : l10n.unlockAfterRestart(kind.name),
    BiometricReason.passwordTooOld => l10n.unlockPasswordTooOld(kind.name),
    BiometricReason.lockout => l10n.unlockLockout(kind.name),
    BiometricReason.changed =>
      _isDesktop
          ? l10n.unlockBiometricChangedDesktop
          : l10n.unlockBiometricChanged(kind.name),
    BiometricReason.unknown => l10n.unlockBiometricUnknown(kind.name),
  };
}
