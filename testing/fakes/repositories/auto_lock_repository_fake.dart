import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/auto_lock/auto_lock_repository.dart';

class AutoLockRepositoryFake extends Fake implements AutoLockRepository {
  /// How many system sheets were opened.
  int sheets = 0;

  /// How often the app was used or came back into view.
  int activities = 0;
  int shown = 0;

  @override
  bool isRunning = false;

  @override
  void start() => isRunning = true;

  @override
  void stop() => isRunning = false;

  @override
  void activity() => activities++;

  @override
  void appShown() => shown++;

  @override
  Duration? timeout;

  @override
  void setTimeout(Duration? timeout) => this.timeout = timeout;

  @override
  Future<T> whileSystemSheet<T>(Future<T> Function() body) {
    sheets++;
    return body();
  }
}
