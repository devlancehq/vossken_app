import 'dart:async';

import '../../../domain/errors.dart';
import '../../../domain/models/sync/server_link.dart';
import '../../../utils/result.dart';
import 'server_link_repository.dart';

/// The core checks the address and the pin again before it connects.
class ServerLinkRepositoryLocal extends ServerLinkRepository {
  /// [links] are the links that the app is opened with.
  ServerLinkRepositoryLocal({Stream<Uri> links = const Stream.empty()}) {
    _links = links.listen(accept, onError: (_) => _reject());
  }

  late final StreamSubscription<Uri> _links;
  ServerLink? _pending;
  bool _isRejected = false;

  @override
  ServerLink? get pending => _pending;

  @override
  Result<ServerLink> accept(Uri link) {
    final parsed = parse(link);
    switch (parsed) {
      case Ok(:final value):
        _pending = value;
        _isRejected = false;
        notifyListeners();
      case Error():
        _reject();
    }
    return parsed;
  }

  void _reject() {
    _pending = null;
    _isRejected = true;
    notifyListeners();
  }

  @override
  Result<ServerLink> parse(Uri link) {
    final parsed = _parse(link);
    return parsed == null
        ? const Result.error(AppException(AppError.invalidServerLink))
        : Result.ok(parsed);
  }

  @override
  bool takeRejected() {
    final isRejected = _isRejected;
    _isRejected = false;
    return isRejected;
  }

  @override
  ServerLink? take() {
    final link = _pending;
    _pending = null;
    return link;
  }

  static ServerLink? _parse(Uri link) {
    if (link.scheme != 'vossken' ||
        link.host != 'server' ||
        link.userInfo.isNotEmpty ||
        link.hasPort ||
        (link.path != '' && link.path != '/') ||
        link.hasFragment) {
      return null;
    }
    final Map<String, List<String>> query;
    try {
      query = link.queryParametersAll;
    } on FormatException {
      return null;
    }
    if ((query['url'], query['pin']) case ([final url], [final pin])
        when ServerLink.isAddress(url) && ServerLink.isPin(pin)) {
      return switch (query['invite']) {
        null => ServerLink(url: url, pin: pin),
        [final invite] when ServerLink.isInvite(invite) => ServerLink(
          url: url,
          pin: pin,
          invite: invite,
        ),
        _ => null,
      };
    }
    return null;
  }

  @override
  void dispose() {
    unawaited(_links.cancel());
    super.dispose();
  }
}
