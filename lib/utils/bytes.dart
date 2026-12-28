import 'dart:typed_data';

/// Zeroes a secret held as bytes.
void wipe(Uint8List bytes) => bytes.fillRange(0, bytes.length, 0);

/// Whether [a] and [b] are equal, in constant time.
bool bytesEqual(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  var difference = 0;
  for (var i = 0; i < a.length; i++) {
    difference |= a[i] ^ b[i];
  }
  return difference == 0;
}
