import 'package:flutter/foundation.dart';

import '../../../utils/result.dart';

/// Copied secrets stay on the clipboard until [clear], which the app also
/// calls when the vault locks. On iOS they can expire earlier.
abstract class ClipboardRepository extends ChangeNotifier {
  /// When a secret was last copied. Null once it was cleared.
  DateTime? get lastCopy;

  /// How long secrets copied from now on stay on the clipboard. Null keeps
  /// them. Only iOS can delete them after a time.
  void setExpiry(Duration? expiry);

  /// Copies a secret marked as sensitive. [value] is UTF-8 and is zeroed.
  Future<Result<void>> copySensitive(Uint8List value);

  /// Copies text that isn't secret. [clear] doesn't remove it.
  Future<Result<void>> copyPlain(String value);

  /// The text on the clipboard, or null if there is none. Only call this when
  /// the user asks to paste.
  Future<Result<String?>> paste();

  /// Clears the clipboard if it still holds the last copied secret.
  Future<Result<void>> clear();
}
