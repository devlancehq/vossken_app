import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import '../errors.dart';
import '../vossken_core.dart';
import 'libvossken.g.dart';

/// A copy of a secret in native memory, passed to a worker isolate as its
/// address and length. Plain ints copy no secret into the worker's heap.
typedef Buf = ({int address, int length});

extension BufPointer on Buf {
  /// NULL for an empty buffer; libvossken reads NULL with length 0 as empty.
  Pointer<Uint8> get ptr => Pointer.fromAddress(address);
}

/// Copies every buffer in [secrets] into native memory and zeroes the
/// original, runs [run] with the copies, then zeroes and frees them.
Future<T> withSecrets<T>(
  List<Uint8List> secrets,
  Future<T> Function(List<Buf> bufs) run,
) async {
  final bufs = <Buf>[];
  try {
    for (final s in secrets) {
      if (s.isEmpty) {
        bufs.add((address: 0, length: 0));
        continue;
      }
      final p = calloc<Uint8>(s.length);
      bufs.add((address: p.address, length: s.length));
      p.asTypedList(s.length).setAll(0, s);
      wipe(s);
    }
    return await run(bufs);
  } finally {
    for (final s in secrets) {
      wipe(s);
    }
    for (final b in bufs) {
      if (b.address == 0) continue;
      wipe(b.ptr.asTypedList(b.length));
      calloc.free(b.ptr);
    }
  }
}

/// Zeroes [b] in place.
void wipe(Uint8List b) => b.fillRange(0, b.length, 0);

/// UTF-8 bytes of a JSON object, for (ptr, len) inputs that aren't secret.
Uint8List jsonBytes(Json value) => utf8.encode(jsonEncode(value));

/// Runs [call] with an arena for its C strings, then reads the result.
Json run(Pointer<Char> Function(Arena a) call) => using((a) => take(call(a)));

/// A NUL-terminated copy of [s] in [a].
Pointer<Char> str(Arena a, String s) => s.toNativeUtf8(allocator: a).cast();

/// Like [str], with null as NULL.
Pointer<Char> optStr(Arena a, String? s) => s == null ? nullptr : str(a, s);

/// Reads a libvossken result and frees it. The JSON is decoded straight from
/// native memory, and vossken_free_string zeroes it before freeing.
Json take(Pointer<Char> result) {
  if (result == nullptr) {
    throw const VosskenException(VosskenError.internal, 'No result');
  }
  final Object? envelope;
  try {
    final bytes = result.cast<Uint8>().asTypedList(result.cast<Utf8>().length);
    envelope = utf8.decoder.fuse(json.decoder).convert(bytes);
  } finally {
    vossken_free_string(result);
  }
  return switch (envelope) {
    {'ok': true, 'data': final Json data} => data,
    {
      'ok': false,
      'error': {'code': final String code, 'message': final String message},
    } =>
      throw VosskenException(VosskenError.fromWire(code), message),
    _ => throw const VosskenException(VosskenError.internal, 'Bad result'),
  };
}
