import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vossken_app/ui/core/ui/unfocus_on_tap_outside.dart';

void main() {
  late FocusNode first;
  late FocusNode second;

  setUp(() {
    first = FocusNode();
    second = FocusNode();
  });

  tearDown(() {
    first.dispose();
    second.dispose();
  });

  Future<void> pump(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => UnfocusOnTapOutside(child: child!),
        home: Scaffold(
          body: Column(
            children: [
              TextField(
                focusNode: first,
                decoration: InputDecoration(
                  suffixIcon: IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.visibility_outlined),
                  ),
                ),
              ),
              TextField(focusNode: second),
              const Text('Outside'),
            ],
          ),
        ),
      ),
    );
  }

  testWidgets('unfocuses the field on a tap outside', (tester) async {
    await pump(tester);
    await tester.tap(find.byType(TextField).first);
    await tester.pump();
    expect(first.hasFocus, isTrue);

    await tester.tap(find.text('Outside'));
    await tester.pump();
    expect(first.hasFocus, isFalse);
  });

  testWidgets('keeps the focus until the finger lifts', (tester) async {
    await pump(tester);
    await tester.tap(find.byType(TextField).first);
    await tester.pump();

    final finger = await tester.startGesture(
      tester.getCenter(find.text('Outside')),
    );
    await tester.pump();
    expect(first.hasFocus, isTrue);
    await finger.up();
    await tester.pump();
    expect(first.hasFocus, isFalse);
  });

  testWidgets('keeps focus when tapping a button inside the field', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byType(TextField).first);
    await tester.pump();

    await tester.tap(find.byType(IconButton));
    await tester.pump();
    expect(first.hasFocus, isTrue);
  });

  testWidgets('moves focus when tapping another field', (tester) async {
    await pump(tester);
    await tester.tap(find.byType(TextField).first);
    await tester.pump();

    await tester.tap(find.byType(TextField).last);
    await tester.pump();
    expect(second.hasFocus, isTrue);
  });
}
