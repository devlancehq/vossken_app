import 'package:flutter/foundation.dart';

import '../../../domain/models/sync/server_link.dart';
import '../../../utils/result.dart';

/// Holds the `vossken://server` link the app was opened with until a form
/// takes it. It fills in fields and never connects. Kept in memory only.
abstract class ServerLinkRepository extends ChangeNotifier {
  ServerLink? get pending;

  /// Keeps [link] as [pending] if it is valid. An invalid link also drops the
  /// one before.
  Result<ServerLink> accept(Uri link);

  /// Reads a link that was scanned or pasted. Doesn't change [pending].
  Result<ServerLink> parse(Uri link);

  /// Whether the last link was invalid, once.
  bool takeRejected();

  /// Returns [pending] and forgets it. Listeners aren't told, so this can be
  /// called during a build.
  ServerLink? take();
}
