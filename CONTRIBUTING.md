# Contributing to the Vossken app

Thank you for helping! This page tells you how we work, so that your change can be
merged without surprises. Please read it before you start. Changes that don't follow it
can't be merged, even if the code works.

**On this page**

1. [The way from idea to merge](#the-way-from-idea-to-merge)
2. [Set up the project](#set-up-the-project)
3. [The architecture](#the-architecture)
4. [Each platform feels at home](#each-platform-feels-at-home)
5. [Add a screen, step by step](#add-a-screen-step-by-step)
6. [Tests](#tests)
7. [The version](#the-version)
8. [Handle secrets with care](#handle-secrets-with-care)
9. [Code style](#code-style)
10. [What we can't merge](#what-we-cant-merge)
11. [Checklist for your pull request](#checklist-for-your-pull-request)

> [!IMPORTANT]
> Did you find a security problem? Please don't open an issue. Report it privately, as
> described in the
> [security policy](SECURITY.md).

## The way from idea to merge

1. **Talk to us first.** For anything bigger than a small fix, open an issue. We agree on
   the idea before you spend time on it. This matters most for new screens and design
   changes.
2. **Create a branch from `alpha`.** Call it `feature/<name>` or `fix/<name>`. Keep it to
   one topic.

   ```bash
   git switch alpha && git pull && git switch -c feature/my-change
   ```

3. **Write the code and its tests.** The rest of this page shows how.
4. **Run the [checks](#checklist-for-your-pull-request).**
5. **Open a pull request against `alpha`**, never against `main`. Say what changes and why.
   For a visible change, add screenshots from every platform it affects.
6. **Agree to the [Contributor License Agreement](CLA.md).** You do this once, with a
   comment in your first pull request. You keep the copyright to your work.

| Branch | What it's for |
|---|---|
| `main` | Released versions. It only gets merges from `alpha` |
| `alpha` | Finished work comes together here |
| `feature/…`, `fix/…` | One piece of work. Deleted after the merge |

## Set up the project

The [README](README.md#build-and-run) shows how to build the core and start the app. You
need Flutter with Dart 3.14 or newer.

Some files are generated:

| You changed | Run | Commit the result? |
|---|---|---|
| A model with `@freezed` | `dart run build_runner build` | Yes |
| Texts in `lib/l10n/app_en.arb` | Nothing. `flutter run` does it | No |

## The architecture

We follow
[Flutter's official architecture guide](https://docs.flutter.dev/app-architecture). Our
model is its example app,
[Compass](https://github.com/flutter/samples/tree/main/compass_app). If you're not sure how
to do something, look there first.

The app has layers. Each layer only talks to the one below it:

```mermaid
flowchart TD
  V["<b>View</b><br>shows things, takes taps"] -- "runs a command" --> VM["<b>View model</b><br>state and logic of one screen"]
  VM --> U["<b>Use case</b> (only if needed)<br>combines repositories"]
  VM --> R["<b>Repository</b><br>the one source for a kind of data"]
  U --> R
  R --> S["<b>Service or plugin</b><br>core library, files, system"]
```

Data comes back up the same way. The repository gives it to the view model. The view model
tells the view that something changed, and the view draws it.

### What belongs where

| Part | Its job | It must never |
|---|---|---|
| **View**<br>`lib/ui/<feature>/widgets/` | Layout, animation, showing or hiding things | Contain logic, or import anything from `lib/data/` |
| **View model**<br>`lib/ui/<feature>/view_models/` | Holds the state of a screen and offers commands | Import widgets or services |
| **Use case**<br>`lib/domain/use_cases/` | Combines several repositories, or logic that several view models need | Exist just to pass a call on |
| **Model**<br>`lib/domain/models/` | Data that can't be changed, made with freezed | Know anything about Flutter or the data layer |
| **Repository**<br>`lib/data/repositories/` | The only place that reads and changes one kind of data | Know another repository, or throw errors at the layers above |
| **Service**<br>`lib/data/services/` | A thin layer around one outside source | Keep app state that a repository should own |

Everything is connected in `lib/config/dependencies.dart` with `provider`. The routes are in
`lib/routing/`, with `go_router`.

### How it looks in code

The password generator is a good small example.

**The repository** is an abstract class. It returns a `Result`, which is either `Ok` or `Error`:

```dart
abstract class GeneratorRepository {
  Future<Result<String>> generate(PasswordOptions options);
}
```

**The view model** gets the repository from outside and offers a command. This is shortened:

```dart
class GeneratorViewModel extends ChangeNotifier {
  GeneratorViewModel({required this._generatorRepository}) {
    generate = Command0(_generate);
  }

  final GeneratorRepository _generatorRepository;
  late final Command0<void> generate;

  String? _password;
  String? get password => _password;
}
```

**The view** listens to the view model and runs `viewModel.generate.execute()` when someone taps
the button. The command knows if it is running, finished or failed. It also ignores a second tap
while it's running.

You find the full version in `lib/ui/generator/` and `lib/data/repositories/generator/`.

### No encryption in Dart

Encryption, the vault file, search, passwords and sync belong to the
[core](https://github.com/devlancehq/vossken_core). The app only asks for the result. If the core is
missing something, add it there first, in a pull request of its own.

### Please don't bring another architecture

We use `provider`, `ChangeNotifier` and the `Command` and `Result` classes in `lib/utils/`. Bloc,
Riverpod, GetX, get_it and similar packages are good tools, but two ways of doing the same thing would
make the app hard to understand.

## Each platform feels at home

An Android app should feel like Android, and an iPhone app like iPhone. So every screen has three
versions. They all share **one** view model.

| Platform | Built with | Folder |
|---|---|---|
| Android | `material_ui` | `widgets/android/` |
| iPhone | `cupertino_ui` | `widgets/ios/` |
| Desktop | `shadcn_ui`, with the same look on every system | `widgets/desktop/` |

Some rules for the design:

- **Use the platform's own widgets.** Build your own only if there is nothing that fits.
- **Take colours and text styles from the theme** in `lib/ui/core/themes/`. Don't write colour values
  into a widget. On iPhone, the system colours from `CupertinoColors` are fine, too.
- **Reuse before you build.** Look in `lib/ui/core/ui/` first. If a second screen needs your widget, move
  it there.
- **Show errors where they happen.** If something typed is wrong, the message belongs at that field, not
  in a snackbar or a dialog.
- **Put every text in `lib/l10n/app_en.arb`**, never into the code. Write short and simple sentences.
- **Think of everyone.** The screen has to work with large text, a small window and a screen reader.
- **No logos of other companies.** We write their names instead.

## Add a screen, step by step

Let's say you add a screen called "tips".

1. **Data.** Does it need something new? Add the model, then the repository with its abstract class,
   and register it in `lib/config/dependencies.dart`.
2. **Fake.** Add a stand-in for the repository in `testing/fakes/repositories/`.
3. **View model.** Write `lib/ui/tips/view_models/tips_viewmodel.dart` and its tests.
4. **Views.** Build the three versions and the widget that picks the right one:

   ```
   lib/ui/tips/
     view_models/tips_viewmodel.dart
     widgets/tips_screen.dart                  picks the platform
     widgets/android/tips_screen_android.dart
     widgets/ios/tips_screen_ios.dart
     widgets/desktop/tips_screen_desktop.dart
   ```

5. **Route.** Add it in `lib/routing/`. The view model is created there and handed to the screen.
6. **Widget tests.** Test the screen on all three platforms.

`lib/ui/unlock/` and `test/ui/unlock/` show how the finished result looks.

## Tests

Every change needs tests. For a bug fix, write a test that fails without your fix.

| You changed | Test it with |
|---|---|
| A view model | The real view model and fake repositories |
| A screen | The real view model and fake repositories, on Android, iOS and desktop |
| A repository | Fake services and a fake core |
| A use case | Fake repositories |

The fakes are in `testing/`. We write them by hand and don't use mocks. The folder `test/` has the same
structure as `lib/`.

For native code:

| Code | Where to run it | Command |
|---|---|---|
| AutoFill on iPhone and Mac | `packages/vossken_credentials/darwin/VosskenProvider` | `swift test` |
| The other Swift code for it | `packages/vossken_credentials/darwin/tests` | `swift test` |
| Autofill on Android | `android` | `./gradlew :vossken_credentials:testDebugUnitTest` |

GitHub runs the tests for every pull request, builds the app for Android and scans for secrets. We only merge a pull
request when everything is green.

The checks that need a Mac run later, because GitHub has few of them: for pull requests from `alpha` to `main` and for
version tags. They test the Swift code, run the tests with the real core and build the app for iPhone and Mac. Did you
change something there? Then run them on your Mac before you open the pull request:

```sh
grep -rl "@TestOn('mac-os')" test | xargs flutter test
for p in packages/*/; do (cd "$p" && flutter test); done
git ls-files 'packages/*Package.swift' | xargs grep -l testTarget | while read -r file; do
  (cd "$(dirname "$file")" && swift test </dev/null)
done
flutter build ios --debug --no-codesign
flutter build macos --debug
```

## The version

You never change the version by hand. It comes from the tag of a release, for example `v1.2.0-beta.1`. The number in
`pubspec.yaml` is only a placeholder. An app you build yourself shows the version `dev`.

`scripts/app-version.sh` turns the tag into the three versions the app needs:

```sh
scripts/app-version.sh v1.2.0-beta.1
```

| Value | Example | Why |
|---|---|---|
| `version` | `1.2.0-beta.1` | The app shows it in the settings |
| `name` | `1.2.0` | Apple allows only three numbers |
| `number` | `10200301` | The stores want a higher number for every new version |

### Publish a release

Only the owners of Vossken can create a version tag. The tag starts everything else:

```sh
git switch alpha
git pull
git tag v1.2.0-beta.1
git push origin v1.2.0-beta.1
```

| Step | What happens |
|---|---|
| 1. Tag | A tag like `v1.2.0-beta.1` must be on `alpha`, a tag like `v1.2.0` on `main` |
| 2. Checks | All checks run again |
| 3. Approval | GitHub waits until one of us approves the release |
| 4. Android | The app goes to the internal testers on Google Play. We bring a release to everyone by hand in Play Console |
| 5. iPhone and Mac | Both apps go to TestFlight. We send a release to Apple's review in App Store Connect |
| 6. GitHub | A draft with the Android app that Google signed. We look at it and publish it by hand |

The workflow is in `.github/workflows/release.yml`. The keys are stored in the GitHub environment `release`, never in
the code.

The next two parts explain how to build the same files on your own computer.

### Sign a release for Android

Only the people who publish Vossken need this. Without a key, `flutter run --release` uses the debug key, and
that's fine for trying things out.

1. Create the file `android/key.properties`. Git ignores it, so it never gets uploaded:

   ```properties
   storeFile=/path/to/your/upload.jks
   storePassword=the password of the key
   keyAlias=upload
   ```

2. Build the app bundle for Google Play. This uploads nothing:

   ```sh
   scripts/build-android.sh v1.2.0-beta.1
   ```

### Build a release for iPhone

This is also only for the people who publish Vossken. You need two things:

1. Xcode must be signed in to our Apple team.
2. An **Apple Distribution** certificate must be on your Mac. Create it in Xcode under **Settings**, **Accounts**,
   **Manage Certificates**.

```sh
scripts/build-ios.sh v1.2.0-beta.1
```

The finished file is in `build/ios/ipa`. This uploads nothing.

Does your change use a new system function that Apple wants a reason for? Then add it to `PrivacyInfo.xcprivacy` in
`ios/Runner` and `macos/Runner`, and only with a reason that is true.

### Build a release for Mac

You need the same two things as for the iPhone, and one more: a **Mac Installer Distribution** certificate. You create it
in the same place in Xcode.

```sh
scripts/build-macos.sh v1.2.0-beta.1
```

The finished installer is in `build/macos/pkg`. This uploads nothing.

## Handle secrets with care

This is a password manager. One careless line can leak someone's passwords.

- **Never log, print or save a secret.** This also counts for a quick test.
- **Keep it short.** Hold a secret only as long as you need it, as bytes where possible.
- **Clear it when the vault locks.** Nothing from the vault may stay on the screen or in a view model.
- **Protect the screen.** A screen that shows a secret uses `ScreenProtectionRepository`.
- **Use only made-up data** in tests, screenshots and issues.
- **Don't add network calls.** The app doesn't talk to anyone except through the core. There is no tracking.

## Code style

- `dart format` and `flutter analyze` decide. There must be no warnings.
- File names use small letters and underscores: `tips_viewmodel.dart`, `tips_screen.dart`.
- The class names match: `TipsViewModel`, `TipsScreen`, `TipsRepository`, `TipsRepositoryLocal`.
- Write a comment only if the code can't explain itself. Say **why**, not what.
- Commit messages say what the change does: "Add a tips screen", "Fix the wrong date in backups".

### New packages

Ask in an issue first. Every package is more code that people have to trust. Its license must fit the
AGPL-3.0. For native code, add the license to `third_party/`. Flutter finds the licenses of Dart packages by
itself.

## What we can't merge

- Code that skips the layers, such as a widget that uses a repository
- Another way to manage state or dependencies
- Encryption or vault logic in Dart
- A screen that is missing on one of the platforms, unless we agreed on it in the issue
- Changes without tests, or with failing checks
- Texts or colour values written directly into widgets
- Anything that logs secrets, tracks people or adds network calls
- New packages that we haven't talked about
- Several topics in one pull request
- Work from someone who hasn't agreed to the [Contributor License Agreement](CLA.md)

If something here stops you, don't give up. Ask in the issue, and we'll find a way together.

## Checklist for your pull request

Run these three commands. Run them one after another, because two Flutter commands at once disturb each
other.

```bash
dart format lib test testing integration_test
```

```bash
flutter analyze
```

```bash
flutter test
```

Then check:

- [ ] My branch started from `alpha`, and the pull request goes to `alpha`
- [ ] It has one topic
- [ ] The code follows the [architecture](#the-architecture)
- [ ] I tried it on Android, iPhone and desktop, or wrote which ones I couldn't try
- [ ] There are tests for my change
- [ ] There are no secrets or real data in the code, tests and screenshots
- [ ] I agreed to the [CLA](CLA.md)

## License

Vossken is licensed under the [AGPL-3.0](LICENSE). Your contribution will be, too.
The [CLA](CLA.md) also allows Devlance to publish it under other licenses, for example in app stores.
