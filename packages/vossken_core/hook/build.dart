// Build hook: bundles libvossken for the platform being built.
//
// The library comes from the core's GitHub release named in libvossken.lock. To
// try a core you built yourself, name its folder in the `libvossken_dir`
// user-define (in the workspace pubspec). Every file is checked against
// libvossken.lock before it is used, so a changed or swapped library fails the
// build. The checked bytes are kept in the hook's own output folder, and that
// copy is what ends up in the app. So each file is downloaded only once.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:code_assets/code_assets.dart';
import 'package:crypto/crypto.dart';
import 'package:hooks/hooks.dart';

import 'release.dart';

/// The asset name is the bindings' library path, so the `@Native` functions in
/// that library find the asset without an explicit asset ID.
const _assetName = 'src/ffi/libvossken.g.dart';

Future<void> main(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) return;

    final lockUri = input.packageRoot.resolve('libvossken.lock');
    output.dependencies.add(lockUri);
    final lock = _readLock(File.fromUri(lockUri));

    final target = _releaseFile(input.config.code);
    // No library for this OS: FfiVosskenCore.load fails closed.
    if (target == null) return;
    final (:release, :bundled) = target;
    final expected =
        lock.files[release] ?? _fail('$release is not in libvossken.lock');

    final dir = input.userDefines.path('libvossken_dir');
    Uint8List? local;
    if (dir != null) {
      final source = File.fromUri(Directory.fromUri(dir).uri.resolve(release));
      if (!source.existsSync()) _fail('${source.path} does not exist');
      output.dependencies.add(source.uri);
      local = source.readAsBytesSync();
      _check(release, local, expected);
    }

    // Stored under its hash, so a new lock never picks up an older copy.
    final copy = File.fromUri(
      input.outputDirectoryShared.resolve('libvossken/$expected/$bundled'),
    );
    if (!copy.existsSync() ||
        sha256.convert(copy.readAsBytesSync()).toString() != expected) {
      final bytes = local ?? await _download(lock.tag, release);
      _check(release, bytes, expected);
      copy.parent.createSync(recursive: true);
      copy.writeAsBytesSync(bytes, flush: true);
    }

    output.assets.code.add(
      CodeAsset(
        package: input.packageName,
        name: _assetName,
        linkMode: DynamicLoadingBundled(),
        file: copy.uri,
      ),
    );
  });
}

/// The release file for the target, and the name it gets in the app. Every
/// Apple target uses the same name, as Flutter's framework packaging needs.
({String release, String bundled})? _releaseFile(CodeConfig code) {
  final arch = code.targetArchitecture;
  switch (code.targetOS) {
    case OS.macOS:
      final release = switch (arch) {
        Architecture.arm64 => 'libvossken-macos-arm64.dylib',
        Architecture.x64 => 'libvossken-macos-x86_64.dylib',
        _ => _fail('no macOS library for $arch'),
      };
      return (release: release, bundled: 'libvossken.dylib');
    case OS.iOS:
      final sdk = code.iOS.targetSdk;
      final release = switch ((sdk, arch)) {
        (IOSSdk.iPhoneOS, Architecture.arm64) => 'libvossken-ios-arm64.dylib',
        (IOSSdk.iPhoneSimulator, Architecture.arm64) =>
          'libvossken-ios-simulator-arm64.dylib',
        (IOSSdk.iPhoneSimulator, Architecture.x64) =>
          'libvossken-ios-simulator-x86_64.dylib',
        _ => _fail('no iOS library for $sdk $arch'),
      };
      return (release: release, bundled: 'libvossken.dylib');
    case OS.android:
      final abi = switch (arch) {
        Architecture.arm64 => 'arm64-v8a',
        Architecture.arm => 'armeabi-v7a',
        Architecture.x64 => 'x86_64',
        _ => _fail('no Android library for $arch'),
      };
      return (release: 'libvossken-android-$abi.so', bundled: 'libvossken.so');
    default:
      return null;
  }
}

Future<Uint8List> _download(String? tag, String release) async {
  if (tag == null) {
    _fail(
      'libvossken.lock names no release, so it is for a core you built '
      'yourself. Set hooks.user_defines.vossken_core.libvossken_dir in the '
      'workspace pubspec to the folder with its files',
    );
  }
  return downloadReleaseFile(tag, release);
}

void _check(String release, Uint8List bytes, String expected) {
  final got = sha256.convert(bytes).toString();
  if (got == expected) return;
  _fail(
    '$release does not match libvossken.lock\n'
    '  expected $expected\n'
    '  got      $got',
  );
}

({String? tag, Map<String, String> files}) _readLock(File file) {
  final json = jsonDecode(file.readAsStringSync());
  if (json case {'files': final Map<String, Object?> files}) {
    return (
      tag: json['release'] as String?,
      files: {
        for (final MapEntry(:key, :value) in files.entries)
          if (value is String) key: value,
      },
    );
  }
  _fail('libvossken.lock has no "files" map');
}

Never _fail(String message) => throw StateError('vossken_core: $message');
