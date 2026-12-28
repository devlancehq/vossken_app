import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/ui/settings/view_models/licenses_viewmodel.dart';

void main() {
  test('groups the licenses by package', () async {
    final viewModel = LicensesViewModel(
      licenses: Stream.fromIterable(const [
        LicenseEntryWithLineBreaks(['zebra', 'Apple'], 'Shared'),
        LicenseEntryWithLineBreaks(['Apple'], 'First\n\nSecond'),
      ]),
    );
    addTearDown(viewModel.dispose);
    expect(viewModel.loaded, isFalse);
    await pumpEventQueue();

    expect(viewModel.loaded, isTrue);
    expect(viewModel.packages, ['Apple', 'zebra']);
    expect(viewModel.openPackage, 'Apple');
    expect(
      [
        for (final license in viewModel.licensesOf('Apple'))
          [for (final paragraph in license) paragraph.text],
      ],
      [
        ['Shared'],
        ['First', 'Second'],
      ],
    );
    viewModel.open('zebra');
    expect(viewModel.openPackage, 'zebra');
  });

  test('can be closed while loading', () async {
    LicensesViewModel(
      licenses: Stream.fromIterable(const [
        LicenseEntryWithLineBreaks(['a'], 'Text'),
      ]),
    ).dispose();
    await pumpEventQueue();
  });
}
