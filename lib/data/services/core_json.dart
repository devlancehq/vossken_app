import 'package:vossken_core/vossken_core.dart';

// Strict readers for the core's JSON. A missing key or a wrong type is a
// broken contract, so they throw instead of guessing.

Never malformed() => throw const VosskenException(
  VosskenError.internal,
  'Internal error',
);

Json map(Object? value) => value is Json ? value : malformed();

List<Object?> list(Object? value) =>
    value is List<Object?> ? value : malformed();

List<String> strings(Object? value) => List.unmodifiable([
  for (final s in list(value)) s is String ? s : malformed(),
]);

String str(Json json, String key) => optStr(json, key) ?? malformed();

String? optStr(Json json, String key) => switch (json[key]) {
  null => null,
  final String s => s,
  _ => malformed(),
};

int integer(Json json, String key) => switch (json[key]) {
  final int i => i,
  _ => malformed(),
};

bool boolean(Json json, String key) => switch (json[key]) {
  final bool b => b,
  _ => malformed(),
};

/// False when the key is missing.
bool optBool(Json json, String key) => switch (json[key]) {
  null => false,
  final bool b => b,
  _ => malformed(),
};
