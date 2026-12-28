# vossken_core for Dart

This package connects the Vossken app to its engine, the
[Vossken core](https://github.com/devlancehq/vossken_core). The core does all
the encryption, storage, search, import and sync. It is a native library called
**libvossken**.

The app reaches the vault only through this package. It never opens the vault
file and never encrypts anything itself.

The package uses Dart FFI and has no code of its own for each platform. It works
with plain `dart test` and depends only on packages from the Dart team.

## Use it

```dart
final core = await FfiVosskenCore.load();
final (:handle, :secretKey) = await core.create(path, password);
```

1. `load()` finds the library. If it is missing or doesn't fit this package
   (another ABI than `libvosskenAbi`, which is 1), you get `LibvosskenUnavailable`.
2. Every function of the library is a method here. `create` makes a new vault.
   You get a **handle**, a number that stands for the open vault, and the new
   Secret Key.

Answers are JSON objects (`Json`). What's in them is described next to each
function in `cmd/libvossken` of the core. The app's data layer turns them into
models.

If something goes wrong, you get a `VosskenException`. Its `error` tells you what
happened. Its `message` is a fixed text without secrets, so you can show it.

For tests, `VosskenCore` is an interface. You can write your own stand-in for
`FfiVosskenCore`.

## Handle secrets with care

**What you pass in is used up.** Give passwords, keys, tokens, invites, item data and
search queries as `Uint8List`. The package copies them for the library and sets
your list to zero at once. When the call is over, the copy is wiped too, even if
the call failed.

**Answers don't linger.** They are read directly from the library's memory. The
library wipes it before freeing it.

**Slow calls don't block the screen.** Unlocking, backups, imports and everything with
the network run in the background (`Isolate.run`). The background worker only gets the
address of a secret, never a copy.

**Nothing is logged**, neither what you pass in nor what comes back.

### What it can't do

Dart can't wipe text (`String`) from memory. These stay there until Dart cleans up by
itself:

- values from `reveal` and `copy`, generated passwords and 2FA codes
- the Secret Key from `create`, and the refresh tokens from sync
- everything people type into a text field

So keep them only as long as you need them, and clear the text fields when the vault
locks.

## How the library gets into the app

You don't have to do anything. `hook/build.dart` runs with every `flutter run`,
`flutter build` and `dart test`. It does three things:

1. It downloads the file for your platform from the core's
   [release on GitHub](https://github.com/devlancehq/vossken_core/releases). `libvossken.lock` says which release.
   This happens once, then it uses its own copy.
2. It compares the file with the checksum in `libvossken.lock`. If they differ, the build
   stops.
3. It puts the checked file into the app.

| Platform | File | In the app |
|---|---|---|
| macOS (arm64, x64) | `libvossken-macos-{arm64,x86_64}.dylib` | `vossken.framework` |
| iPhone (arm64) | `libvossken-ios-arm64.dylib` | `vossken.framework` |
| iPhone simulator (arm64, x64) | `libvossken-ios-simulator-{arm64,x86_64}.dylib` | `vossken.framework` |
| Android (arm64, arm, x64) | `libvossken-android-{arm64-v8a,armeabi-v7a,x86_64}.so` | `lib/<abi>/libvossken.so` |

Other platforms get no library, and `load()` fails there.

## Update the library

Do this when there is a new release of the core.

1. In this folder, take it over with its tag. This checks every file, copies the header to
   `include/` and updates `libvossken.lock`:

   ```bash
   dart tool/update_lock.dart v0.1.0-beta.1
   ```

2. Did the header change? Then create the bindings again and commit
   `lib/src/ffi/libvossken.g.dart`. You need Xcode or LLVM for this:

   ```bash
   dart run tool/ffigen.dart
   ```

3. Are there new functions? Add them to `VosskenCore` and `FfiVosskenCore`.

## Use a core you built yourself

This is for trying out changes in the core before they are released.

1. Put `vossken_core` next to `vossken_app`. In `vossken_core`, build the files:

   ```bash
   make libs && scripts/package-release.sh macos ios android sums
   ```

2. In this folder, update the lock with your files:

   ```bash
   dart tool/update_lock.dart ../../../vossken_core/dist
   ```

3. In the app's `pubspec.yaml`, turn on the lines that are commented out at the end:

   ```yaml
   hooks:
     user_defines:
       vossken_core:
         libvossken_dir: ../vossken_core/dist
   ```

Don't commit these changes. Other people don't have your files, so their build would stop.

## Test

```bash
dart test
```

| Test | What it checks |
|---|---|
| `errors_test.dart` | The error codes |
| `package_test.dart` | The header fits the lock file, and all 71 functions are connected |
| `ffi_vossken_core_test.dart` | The real library on a Mac: create, unlock, wrong password, wiped memory, items, biometric unlock, backup and restore |
