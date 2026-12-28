import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

import 'field_kind.dart';
import 'field_part_name.dart';
import 'key_encoding.dart';
import 'totp_algorithm.dart';

part 'field_value.freezed.dart';

/// The longest key that can be stored, as text or Base64.
const maxKeyBytes = 64 * 1024;

/// What a draft saves in one field.
///
/// Parts listed in `keepParts` keep their stored value; what the draft says
/// about them is ignored. This way a secret the user didn't change never
/// leaves the core. Holds secrets, so it is never printed.
@Freezed(toStringOverride: false)
sealed class FieldValue with _$FieldValue {
  const FieldValue._();

  /// Keeps the stored value as it is.
  const factory FieldValue.keep() = KeepValue;

  const factory FieldValue.text(String text) = TextValue;

  /// Keeping the value keeps its encoding too.
  const factory FieldValue.key({
    @Default('') String value,
    @Default(KeyEncoding.text) KeyEncoding encoding,

    /// Empty for a key that isn't from a file.
    @Default('') String fileName,
    @Default({}) Set<FieldPartName> keepParts,
  }) = KeyValue;

  /// A setup key typed by hand. The settings are always saved, so an edit
  /// passes on the stored ones.
  const factory FieldValue.totp({
    @Default('') String secret,
    @Default(TotpAlgorithm.sha1) TotpAlgorithm algorithm,
    @Default(6) int digits,
    @Default(30) int period,
    @Default('') String issuer,
    @Default('') String account,
    @Default({}) Set<FieldPartName> keepParts,
  }) = TotpValue;

  /// An `otpauth://totp/` link.
  const factory FieldValue.otpAuth(String uri) = OtpAuthValue;

  bool fits(FieldKind kind) => switch (this) {
    KeepValue() => !kind.isReadOnly,
    TextValue() => kind.isString,
    KeyValue() => kind == FieldKind.key,
    TotpValue() || OtpAuthValue() => kind == FieldKind.totp,
  };
}

extension TotpValueLink on TotpValue {
  /// The setup key with its settings, as a website would show it.
  String get link => Uri(
    scheme: 'otpauth',
    host: 'totp',
    path: '/',
    queryParameters: {
      'secret': secret,
      'algorithm': algorithm.name,
      'digits': '$digits',
      'period': '$period',
    },
  ).toString();
}

extension OtpAuthValuePeriod on OtpAuthValue {
  static final _period = RegExp(r'[?&]period=([1-9]\d*)');

  /// How long each code is valid, in seconds.
  int get period => int.tryParse(_period.firstMatch(uri)?[1] ?? '') ?? 30;
}

extension KeyValueSize on KeyValue {
  /// In bytes, as in the file.
  int get size => switch (encoding) {
    KeyEncoding.text => utf8.encode(value).length,
    KeyEncoding.base64 => value.length ~/ 4 * 3 - '='.allMatches(value).length,
  };
}
