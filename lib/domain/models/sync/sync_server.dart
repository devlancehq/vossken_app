import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_server.freezed.dart';

/// A server whose address, key and API version were checked.
@freezed
abstract class SyncServer with _$SyncServer {
  const factory SyncServer({
    /// `https://host[:port]`, without a path.
    required String origin,

    /// `sha256/<base64>`. Public.
    required String pin,
    required int api,
  }) = _SyncServer;

  const SyncServer._();

  String get host => hostOf(origin);

  /// The host, with the port if it isn't 443.
  static String hostOf(String origin) {
    final uri = Uri.tryParse(origin);
    if (uri == null || uri.host.isEmpty) return origin;
    return uri.port == 443 ? uri.host : '${uri.host}:${uri.port}';
  }
}
