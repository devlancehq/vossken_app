import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/l10n/generated/app_localizations_en.dart';
import 'package:vossken_app/ui/item_details/widgets/item_details_text.dart';

void main() {
  test('tells how long ago an item changed', () {
    final now = DateTime(2026, 12, 25, 9);
    String text(DateTime time) => changedText(AppLocalizationsEn(), time, now);
    expect(text(DateTime(2026, 12, 25, 1)), 'changed today');
    // A clock that runs ahead on another device.
    expect(text(DateTime(2026, 12, 26)), 'changed today');
    expect(text(DateTime(2026, 12, 24, 23)), 'changed yesterday');
    expect(text(DateTime(2026, 12, 23)), 'changed 2 days ago');
    expect(text(DateTime(2026, 12, 18)), 'changed 1 week ago');
    expect(text(DateTime(2026, 11, 25)), 'changed 1 month ago');
    expect(text(DateTime(2024, 12)), 'changed 2 years ago');
  });
}
