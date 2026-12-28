import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/ui/core/ui/masked_text_controller.dart';

void main() {
  testWidgets('hides the text and keeps its lines', (tester) async {
    final controller = MaskedTextController(text: 'ab\nc');
    addTearDown(controller.dispose);
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    String shown() => controller
        .buildTextSpan(context: context, withComposing: false)
        .toPlainText();
    expect(shown(), '••\n•');
    controller.obscured = false;
    expect(shown(), 'ab\nc');
    expect(controller.text, 'ab\nc');
  });
}
