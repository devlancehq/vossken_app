import 'package:freezed_annotation/freezed_annotation.dart';

import 'key_encoding.dart';

part 'key_info.freezed.dart';

/// What is known about a stored key without reading it.
@freezed
abstract class KeyInfo with _$KeyInfo {
  const factory KeyInfo({
    required KeyEncoding encoding,

    /// In bytes, as in the file.
    required int size,
  }) = _KeyInfo;
}
