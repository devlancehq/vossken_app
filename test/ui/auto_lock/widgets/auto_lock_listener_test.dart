import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/ui/auto_lock/widgets/auto_lock_listener.dart';

import '../../../../testing/app_fakes.dart';

void main() {
  testWidgets('reports touches, keys and coming back', (tester) async {
    final fakes = AppFakes()..unlock();
    final viewModel = fakes.autoLockViewModel();
    addTearDown(viewModel.dispose);
    await tester.pumpWidget(
      AutoLockListener(viewModel: viewModel, child: const SizedBox.expand()),
    );
    expect(fakes.autoLock.activities, 0);

    await tester.tapAt(const Offset(10, 10));
    expect(fakes.autoLock.activities, 1);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyA);
    expect(fakes.autoLock.activities, 2);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyA);

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(fakes.autoLock.shown, 1);
  });
}
