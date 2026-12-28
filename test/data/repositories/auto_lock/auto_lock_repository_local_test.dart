import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/auto_lock/auto_lock_repository_local.dart';
import 'package:vossken_app/domain/errors.dart';
import 'package:vossken_app/utils/result.dart';

void main() {
  late StreamController<void> systemLocks;
  late List<_TimerFake> timers;
  late DateTime now;
  late int locks;
  late Result<void> lockResult;
  late AutoLockRepositoryLocal repository;

  setUp(() {
    systemLocks = StreamController.broadcast(sync: true);
    addTearDown(systemLocks.close);
    timers = [];
    now = DateTime(2026, 12, 4, 10);
    locks = 0;
    lockResult = const Result.ok(null);
    repository = AutoLockRepositoryLocal(
      lock: () async {
        locks++;
        return lockResult;
      },
      systemLocks: systemLocks.stream,
      createTimer: (duration, callback) {
        final timer = _TimerFake(duration, callback);
        timers.add(timer);
        return timer;
      },
      now: () => now,
    );
    addTearDown(repository.dispose);
  });

  void wait(Duration duration) => now = now.add(duration);

  test('locks after 5 minutes without use', () async {
    repository.start();
    repository.activity();
    expect(timers.map((timer) => timer.isActive), [false, true]);
    expect(timers.last.duration, const Duration(minutes: 5));

    timers.last.fire();
    await pumpEventQueue();
    expect(locks, 1);
    expect(repository.isRunning, isFalse);
  });

  test('does nothing while the vault is locked', () {
    repository
      ..activity()
      ..appShown();
    systemLocks.add(null);
    expect(timers, isEmpty);
    expect(locks, 0);
  });

  test('a device lock locks at once, also without a timer', () async {
    repository
      ..setTimeout(null)
      ..start();
    systemLocks.add(null);
    await pumpEventQueue();
    expect(timers, isEmpty);
    expect(locks, 1);
  });

  test('time in other apps counts when the app is shown again', () {
    repository.start();
    wait(const Duration(minutes: 2));
    repository.appShown();
    expect(locks, 0);
    expect(timers.last.duration, const Duration(minutes: 3));

    wait(const Duration(minutes: 3));
    repository.appShown();
    expect(locks, 1);
  });

  test('locks when the clock was set back', () {
    repository.start();
    wait(const Duration(hours: -1));
    repository.appShown();
    expect(locks, 1);
  });

  test('without a timer, time away never locks', () {
    repository
      ..setTimeout(null)
      ..start();
    wait(const Duration(days: 2));
    repository.appShown();
    expect(locks, 0);
  });

  test('a new timeout restarts the time without use', () {
    repository
      ..start()
      ..setTimeout(const Duration(minutes: 30));
    expect(timers.first.isActive, isFalse);
    expect(timers.last.duration, const Duration(minutes: 30));
  });

  test('closing a system sheet counts as use, even if it failed', () async {
    repository.start();
    expect(await repository.whileSystemSheet(() async => 42), 42);
    expect(timers, hasLength(2));
    await expectLater(
      repository.whileSystemSheet<void>(() => throw const FormatException()),
      throwsFormatException,
    );
    expect(timers, hasLength(3));
  });

  test('a failed lock is tried again', () async {
    lockResult = const Result.error(AppException(AppError.storageUnavailable));
    repository.start();
    timers.last.fire();
    await pumpEventQueue();
    expect(repository.isRunning, isTrue);

    lockResult = const Result.ok(null);
    timers.last.fire();
    await pumpEventQueue();
    expect(locks, 2);
    expect(repository.isRunning, isFalse);
  });

  test('stops with dispose', () {
    repository
      ..start()
      ..dispose();
    systemLocks.add(null);
    expect(timers.last.isActive, isFalse);
    expect(locks, 0);
  });
}

class _TimerFake implements Timer {
  _TimerFake(this.duration, this._callback);

  final Duration duration;
  final void Function() _callback;

  @override
  bool isActive = true;

  void fire() {
    isActive = false;
    _callback();
  }

  @override
  void cancel() => isActive = false;

  @override
  int get tick => 0;
}
