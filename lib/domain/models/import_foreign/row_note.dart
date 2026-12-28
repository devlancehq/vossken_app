import 'package:freezed_annotation/freezed_annotation.dart';

part 'row_note.freezed.dart';

/// Why an entry was left out or changed. [unknown] is a reason this version
/// of the app doesn't know.
enum RowReason {
  empty,
  columns,
  identity,
  otherType,
  totpUnreadable,
  passkey,
  unknown,
}

/// A skipped or changed entry and its position in the file.
@freezed
abstract class RowNote with _$RowNote {
  const factory RowNote({required int row, required RowReason reason}) =
      _RowNote;
}
