import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/utils/command.dart';
import 'package:vossken_app/utils/result.dart';

void main() {
  test('runs once at a time and keeps the result until cleared', () async {
    final done = Completer<Result<int>>();
    var runs = 0;
    final command = Command0(() {
      runs++;
      return done.future;
    });
    final first = command.execute();
    unawaited(command.execute());
    expect(command.running, isTrue);
    expect(runs, 1);

    done.complete(const Result.ok(3));
    await first;
    expect(command.running, isFalse);
    expect((command.result! as Ok<int>).value, 3);

    command.clearResult();
    expect(command.result, isNull);
  });

  test('ends quietly when disposed while running', () async {
    final done = Completer<Result<int>>();
    final command = Command1<int, int>((_) => done.future);
    final run = command.execute(1);
    command.dispose();
    done.complete(const Result.ok(3));
    await run;
    expect(command.result, isNull);
  });
}
