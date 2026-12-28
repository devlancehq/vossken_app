/// How long without use before the vault locks. Locking the device always
/// locks the vault. Strictest first.
enum AutoLock {
  fiveMinutes(Duration(minutes: 5)),
  tenMinutes(Duration(minutes: 10)),
  thirtyMinutes(Duration(minutes: 30)),
  never(null);

  const AutoLock(this.timeout);

  /// Null for no timer.
  final Duration? timeout;
}
