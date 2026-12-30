// Regenerate with `dart run pigeon --input pigeons/messages.dart` from this
// package, then format lib/.
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'vossken_credentials',
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut: 'android/src/main/kotlin/com/vossken/credentials/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.vossken.credentials'),
    swiftOut: 'darwin/vossken_credentials/Sources/vossken_credentials/Messages.g.swift',
  ),
)
class StatusMessage {
  StatusMessage({
    required this.supported,
    required this.passwordsEnabled,
    required this.passkeysEnabled,
    required this.passkeysSupported,
    this.outdatedSystem,
  });

  bool supported;
  bool passwordsEnabled;
  bool passkeysEnabled;
  bool passkeysSupported;

  /// The system's version if it is too old for passwords or passkeys.
  String? outdatedSystem;
}

/// What another app sent, as JSON in the FIDO Credential Exchange Format.
class ReceivedMessage {
  ReceivedMessage({required this.data, this.sender});

  Uint8List data;

  /// The name of the app that sent it, if the system tells.
  String? sender;
}

/// Fails with the code `unavailable` or `noSender`, without details.
@HostApi()
abstract class CredentialsHostApi {
  @async
  StatusMessage status();

  @async
  void openSystemSettings();

  /// Tells the system which accounts it may suggest, in place of those it knew:
  /// the core's answer as JSON. Only works while the user has this app turned on
  /// as a provider.
  @async
  void shareAccounts(Uint8List accounts);

  /// The system forgets all accounts.
  @async
  void forgetAccounts();

  /// Whether other apps can send their passwords straight to this one.
  bool canReceive();

  /// Such as 18.6.
  String systemVersion();

  /// Whether another app is waiting to send its passwords. Always false where
  /// this app starts the transfer.
  bool hasOffer();

  /// Null if the user cancelled.
  @async
  ReceivedMessage? receive();
}

@FlutterApi()
abstract class CredentialsFlutterApi {
  void offered();
}
