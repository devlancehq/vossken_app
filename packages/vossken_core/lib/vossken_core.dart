/// Dart bindings for libvossken, the Vossken core library.
///
/// Load the library with [FfiVosskenCore.load] and use it through
/// [VosskenCore]; tests can supply their own [VosskenCore].
library;

export 'src/errors.dart';
export 'src/ffi/ffi_vossken_core.dart' show FfiVosskenCore, libvosskenAbi;
export 'src/vossken_core.dart';
