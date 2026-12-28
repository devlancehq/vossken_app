import 'package:freezed_annotation/freezed_annotation.dart';

part 'import_counts.freezed.dart';

/// What an import adds. [items] is the sum of all kinds of item.
@freezed
abstract class ImportCounts with _$ImportCounts {
  const factory ImportCounts({
    @Default(0) int items,
    @Default(0) int logins,
    @Default(0) int cards,
    @Default(0) int notes,
    @Default(0) int privateKeys,

    /// Folders inside the import's own folder.
    @Default(0) int folders,

    /// Part of the logins.
    @Default(0) int passkeys,
  }) = _ImportCounts;
}
