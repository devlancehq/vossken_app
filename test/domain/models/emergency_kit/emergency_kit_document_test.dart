import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/domain/models/emergency_kit/emergency_kit_document.dart';

void main() {
  test('toString never shows the Secret Key', () {
    const document = EmergencyKitDocument(
      title: 'title',
      created: 'created',
      lead: 'lead',
      secretKeyLabel: 'label',
      secretKey: 'V1-TEST',
      notes: [],
    );
    expect(document.toString(), 'EmergencyKitDocument');
  });
}
