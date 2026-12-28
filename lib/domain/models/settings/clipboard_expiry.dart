/// How long a copied secret stays on the clipboard. Only iOS can delete it
/// after a time. Strictest first.
enum ClipboardExpiry {
  thirtySeconds(Duration(seconds: 30)),
  oneMinute(Duration(minutes: 1)),
  twoMinutes(Duration(minutes: 2)),
  fiveMinutes(Duration(minutes: 5)),
  never(null);

  const ClipboardExpiry(this.duration);

  /// Null to keep it.
  final Duration? duration;
}
