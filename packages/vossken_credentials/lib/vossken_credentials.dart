/// Whether the app is the system's password and passkey provider, and what
/// other apps send it.
library;

import 'dart:async';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';

import 'src/messages.g.dart';

/// The system refused what was asked of it.
class CredentialsException implements Exception {
  const CredentialsException();

  @override
  String toString() => 'CredentialsException';
}

/// Nothing was received from another app.
class ReceiveException implements Exception {
  const ReceiveException({required this.noSender});

  /// No app on this device can send its passwords.
  final bool noSender;

  @override
  String toString() => 'ReceiveException(noSender: $noSender)';
}

/// What another app sent. Holds readable passwords.
class ReceivedCredentials {
  const ReceivedCredentials({required this.data, this.sender});

  /// JSON in the FIDO Credential Exchange Format.
  final Uint8List data;

  /// The name of the app that sent it, if the system tells.
  final String? sender;
}

class CredentialsStatus {
  const CredentialsStatus({
    required this.supported,
    required this.passwordsEnabled,
    required this.passkeysEnabled,
    required this.passkeysSupported,
    this.outdatedSystem,
  });

  static const unsupported = CredentialsStatus(
    supported: false,
    passwordsEnabled: false,
    passkeysEnabled: false,
    passkeysSupported: false,
  );

  /// Both this build and the system version have a provider.
  final bool supported;

  /// The user chose the app for passwords.
  final bool passwordsEnabled;

  /// The user chose the app for passkeys.
  final bool passkeysEnabled;

  final bool passkeysSupported;

  /// The system's version, such as 13, if it is too old for passwords or
  /// passkeys. Otherwise null.
  final String? outdatedSystem;
}

class _OfferHandler implements CredentialsFlutterApi {
  _OfferHandler(this.onOffered);

  final void Function() onOffered;

  @override
  void offered() => onOffered();
}

class VosskenCredentials {
  VosskenCredentials({@visibleForTesting CredentialsHostApi? api})
    : _api = api ?? CredentialsHostApi();

  final CredentialsHostApi _api;

  /// Fires when another app offers its passwords while this app runs. For an
  /// offer that started the app, see [hasOffer].
  late final Stream<void> offers = _offers();

  /// Any failure counts as [CredentialsStatus.unsupported].
  Future<CredentialsStatus> status() async {
    try {
      final status = await _api.status();
      return CredentialsStatus(
        supported: status.supported,
        passwordsEnabled: status.passwordsEnabled,
        passkeysEnabled: status.passkeysEnabled,
        passkeysSupported: status.passkeysSupported,
        outdatedSystem: status.outdatedSystem,
      );
    } on PlatformException {
      return CredentialsStatus.unsupported;
    }
  }

  /// Opens the system screen where the user chooses a provider. Throws a
  /// [CredentialsException] if there is none or the app isn't supported.
  Future<void> openSystemSettings() => _orThrow(_api.openSystemSettings);

  /// Tells the system which accounts it may suggest, in place of those it knew:
  /// the core's answer as JSON. Throws a [CredentialsException] if the user
  /// hasn't chosen this app, or if the system has no such list.
  Future<void> shareAccounts(Uint8List accounts) =>
      _orThrow(() => _api.shareAccounts(accounts));

  /// The system forgets all accounts. Throws a [CredentialsException].
  Future<void> forgetAccounts() => _orThrow(_api.forgetAccounts);

  /// Whether other apps can send their passwords straight to this one.
  Future<bool> canReceive() => _orElse(_api.canReceive, false);

  /// Such as 18.6. Empty if it isn't known.
  Future<String> systemVersion() => _orElse(_api.systemVersion, '');

  /// Whether another app waits for [receive].
  Future<bool> hasOffer() => _orElse(_api.hasOffer, false);

  /// Takes what another app offers. Where this app starts the transfer, the
  /// user chooses the other app first. Null if they cancelled. Throws a
  /// [ReceiveException].
  Future<ReceivedCredentials?> receive() async {
    try {
      final received = await _api.receive();
      if (received == null) return null;
      return ReceivedCredentials(
        // What the platform hands over can't be wiped.
        data: Uint8List.fromList(received.data),
        sender: received.sender,
      );
    } on PlatformException catch (e) {
      throw ReceiveException(noSender: e.code == 'noSender');
    }
  }

  static Future<void> _orThrow(Future<void> Function() call) async {
    try {
      await call();
    } on PlatformException {
      throw const CredentialsException();
    }
  }

  static Future<T> _orElse<T>(Future<T> Function() call, T fallback) async {
    try {
      return await call();
    } on PlatformException {
      return fallback;
    }
  }

  static Stream<void> _offers() {
    // Stays open as long as the app runs.
    // ignore: close_sinks
    final controller = StreamController<void>.broadcast();
    CredentialsFlutterApi.setUp(_OfferHandler(() => controller.add(null)));
    return controller.stream;
  }
}
