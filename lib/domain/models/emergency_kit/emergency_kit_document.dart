import 'package:freezed_annotation/freezed_annotation.dart';

part 'emergency_kit_document.freezed.dart';

/// The texts of the Emergency Kit PDF. Holds the Secret Key, so [toString]
/// never shows the fields.
@Freezed(toStringOverride: false)
abstract class EmergencyKitDocument with _$EmergencyKitDocument {
  const factory EmergencyKitDocument({
    required String title,
    required String created,
    required String lead,
    required String secretKeyLabel,
    required String secretKey,
    required List<String> notes,
  }) = _EmergencyKitDocument;

  const EmergencyKitDocument._();

  @override
  String toString() => 'EmergencyKitDocument';
}
