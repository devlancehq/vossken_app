import 'package:freezed_annotation/freezed_annotation.dart';

part 'picked_export.freezed.dart';

/// Another app's export: a file that is read where it is and never copied, or
/// data that the app sent, which is only kept in memory.
@Freezed(toStringOverride: false)
abstract class PickedExport with _$PickedExport {
  const factory PickedExport({
    /// Stands for the file in later calls. Not a path.
    required String handle,

    /// For display only.
    required String name,
    required bool canDelete,

    /// The other app sent it, so there is no file.
    @Default(false) bool isReceived,
  }) = _PickedExport;

  const PickedExport._();

  @override
  String toString() => 'PickedExport(canDelete: $canDelete)';
}
