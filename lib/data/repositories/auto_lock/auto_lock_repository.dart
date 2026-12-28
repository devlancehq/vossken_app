/// Locks the vault after a time without use, and at once when the device
/// locks. Time spent in other apps counts.
abstract class AutoLockRepository {
  bool get isRunning;

  /// Null for no timer.
  Duration? get timeout;

  /// Restarts the time without use.
  void setTimeout(Duration? timeout);

  /// Call when the vault unlocks.
  void start();

  /// Call when the vault locks for any reason.
  void stop();

  /// Call on every touch, key and scroll.
  void activity();

  /// Call when the app is visible again. Timers don't run while the system
  /// suspends the app, so this locks if the time ran out meanwhile.
  void appShown();

  /// Runs [body], which shows a system picker or sheet. The time without use
  /// restarts when it closes.
  Future<T> whileSystemSheet<T>(Future<T> Function() body);

  void dispose();
}
