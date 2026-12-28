// Takes a new libvossken into this package.
//
//   dart tool/update_lock.dart v1.2.0       a release of the core on GitHub
//   dart tool/update_lock.dart <folder>     a core you built yourself
//
// Every file is hashed and compared with SHA256SUMS. The header is copied to
// include/, and libvossken.lock is rewritten. Run tool/ffigen.dart next if the
// header changed.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../hook/release.dart';

const _files = [
  'libvossken.h',
  'libvossken-macos-arm64.dylib',
  'libvossken-macos-x86_64.dylib',
  'libvossken-ios-arm64.dylib',
  'libvossken-ios-simulator-arm64.dylib',
  'libvossken-ios-simulator-x86_64.dylib',
  'libvossken-android-arm64-v8a.so',
  'libvossken-android-armeabi-v7a.so',
  'libvossken-android-x86_64.so',
];

/// The ABI these bindings are written for. Change it only together with the
/// Dart API.
const _abi = 1;

Future<void> main(List<String> args) async {
  if (args.length != 1) {
    stderr.writeln(
      'usage: dart tool/update_lock.dart <release tag or folder>',
    );
    exit(64);
  }
  final source = args.single;
  final local = FileSystemEntity.isDirectorySync(source);
  Future<Uint8List> read(String name) async {
    if (!local) return downloadReleaseFile(source, name);
    final file = File('$source/$name');
    if (!file.existsSync()) _fail('${file.path} does not exist');
    return file.readAsBytes();
  }

  final sums = _readSums(utf8.decode(await read('SHA256SUMS')));
  final hashes = <String, String>{};
  late final Uint8List header;
  for (final name in _files) {
    final bytes = await read(name);
    final hash = sha256.convert(bytes).toString();
    if (sums[name] != hash) _fail('$name does not match SHA256SUMS');
    hashes[name] = hash;
    if (name == 'libvossken.h') header = bytes;
  }

  final root = Platform.script.resolve('../');
  File.fromUri(root.resolve('include/libvossken.h')).writeAsBytesSync(header);
  final sorted = Map.fromEntries(
    hashes.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
  );
  final lock = {'abi': _abi, if (!local) 'release': source, 'files': sorted};
  File.fromUri(root.resolve('libvossken.lock')).writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(lock)}\n',
  );
  stdout.writeln(
    'libvossken.lock updated. Run dart run tool/ffigen.dart if '
    'the header changed.',
  );
}

Map<String, String> _readSums(String text) => {
  for (final line in const LineSplitter().convert(text))
    if (line.trim().isNotEmpty)
      line.split(RegExp(r'\s+')).last: line.split(RegExp(r'\s+')).first,
};

Never _fail(String message) {
  stderr.writeln(message);
  exit(1);
}
