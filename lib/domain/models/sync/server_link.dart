import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'server_link.freezed.dart';

/// What a `vossken://server` link fills in. Nothing connects because of it.
///
/// The invite is a one-time secret, so [toString] shows no values.
@Freezed(toStringOverride: false)
abstract class ServerLink with _$ServerLink {
  const factory ServerLink({
    required String url,
    required String pin,

    /// Empty if the link has none.
    @Default('') String invite,
  }) = _ServerLink;

  const ServerLink._();

  /// `https://host[:port]` and nothing after it.
  static bool isAddress(String text) {
    final url = Uri.tryParse(text);
    return url != null &&
        url.scheme == 'https' &&
        url.host.isNotEmpty &&
        // What a host can't contain is encoded.
        !url.host.contains('%') &&
        url.userInfo.isEmpty &&
        (url.path == '' || url.path == '/') &&
        !url.hasQuery &&
        !url.hasFragment;
  }

  /// `sha256/` and the base64 of 32 bytes.
  static bool isPin(String text) {
    const prefix = 'sha256/';
    return text.startsWith(prefix) &&
        _is32Bytes(text.substring(prefix.length), base64);
  }

  /// The unpadded base64url of 32 bytes.
  static bool isInvite(String text) => _is32Bytes('$text=', base64Url);

  /// Encoding again rules out other spellings of the same bytes.
  static bool _is32Bytes(String text, Base64Codec codec) {
    try {
      final bytes = codec.decode(text);
      return bytes.length == 32 && codec.encode(bytes) == text;
    } on FormatException {
      return false;
    }
  }

  @override
  String toString() => 'ServerLink';
}
