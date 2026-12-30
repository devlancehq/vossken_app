import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:vossken_credentials/vossken_credentials.dart';

class VosskenCredentialsFake implements VosskenCredentials {
  CredentialsStatus statusValue = CredentialsStatus.unsupported;
  bool canOpenSettings = true;
  bool canReceiveValue = true;
  bool hasOfferValue = false;
  ReceivedCredentials? received;
  ReceiveException? receiveError;
  // ignore: close_sinks
  final offered = StreamController<void>.broadcast();

  @override
  Stream<void> get offers => offered.stream;

  /// What the system knows. Null after it was told to forget everything.
  Map<String, Object?>? accounts;
  int shares = 0;
  bool takesAccounts = true;

  @override
  Future<void> shareAccounts(Uint8List accounts) async {
    if (!takesAccounts) throw const CredentialsException();
    shares++;
    this.accounts = jsonDecode(utf8.decode(accounts)) as Map<String, Object?>;
  }

  @override
  Future<void> forgetAccounts() async {
    if (!takesAccounts) throw const CredentialsException();
    accounts = null;
  }

  @override
  Future<bool> canReceive() async => canReceiveValue;

  @override
  Future<String> systemVersion() async => '18.6';

  @override
  Future<bool> hasOffer() async => hasOfferValue;

  @override
  Future<ReceivedCredentials?> receive() async {
    if (receiveError case final error?) throw error;
    return received;
  }

  @override
  Future<CredentialsStatus> status() async => statusValue;

  @override
  Future<void> openSystemSettings() async {
    if (!canOpenSettings) throw const CredentialsException();
  }
}
