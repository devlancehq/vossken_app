// Downloads libvossken files from a release of the core on GitHub. The caller
// must compare the bytes with a checksum it trusts.

import 'dart:io';
import 'dart:typed_data';

final _tag = RegExp(r'^v\d+\.\d+\.\d+(-(alpha|beta|rc)\.\d+)?$');

/// Where release [tag] keeps the file [name].
Uri releaseFileUri(String tag, String name) {
  if (!_tag.hasMatch(tag)) {
    throw FormatException(
      'not a release tag like v1.2.0 or v1.2.0-beta.1',
      tag,
    );
  }
  return Uri.https(
    'github.com',
    '/devlancehq/vossken_core/releases/download/$tag/$name',
  );
}

/// Downloads [name] from release [tag]. Tries three times, because a build
/// shouldn't fail over one lost connection.
Future<Uint8List> downloadReleaseFile(String tag, String name) async {
  final uri = releaseFileUri(tag, name);
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
  try {
    for (var attempt = 1; ; attempt++) {
      try {
        return await _get(client, uri).timeout(const Duration(minutes: 5));
      } on Exception catch (e) {
        if (attempt == 3 || e is _NotFound) {
          throw HttpException('could not download $name: $e', uri: uri);
        }
        await Future<void>.delayed(Duration(seconds: attempt * 2));
      }
    }
  } finally {
    client.close(force: true);
  }
}

Future<Uint8List> _get(HttpClient client, Uri uri) async {
  final response = await (await client.getUrl(uri)).close();
  if (response.statusCode == HttpStatus.notFound) throw const _NotFound();
  if (response.statusCode != HttpStatus.ok) {
    throw HttpException('status ${response.statusCode}');
  }
  final bytes = BytesBuilder(copy: false);
  await response.forEach(bytes.add);
  return bytes.takeBytes();
}

class _NotFound implements Exception {
  const _NotFound();

  @override
  String toString() => 'the release or the file does not exist';
}
