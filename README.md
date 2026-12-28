<p align="center">
  <img src="assets/vossken_logo.svg" alt="The Vossken fox" width="110">
</p>

<h1 align="center">Vossken</h1>

<p align="center">
  <b>Your passwords and secrets, locked on your own devices.</b><br>
  For Android, iPhone and Mac. Free and open source.
</p>

<p align="center">
  <a href="#what-is-vossken">What is it?</a> ·
  <a href="#how-does-it-protect-me">How it protects you</a> ·
  <a href="#use-it-on-all-your-devices">Sync</a> ·
  <a href="#good-to-know">Good to know</a> ·
  <a href="#for-developers">For developers</a>
</p>

> [!WARNING]
> Vossken is still being built. It isn't in the app stores yet, and no outside
> expert has checked its security so far. Please don't use it for your real
> passwords yet.

This page starts simple and goes deeper step by step. Stop reading wherever you
like. You don't need any technical knowledge for the first half.

## What is Vossken?

Vossken is a password manager. Think of it as a safe for everything you have to
keep secret. You remember **one** password, and Vossken remembers the rest.

It can keep:

- **Logins** with username, password and website
- **2FA codes**, the six digits that change every few seconds
- **Passkeys**, the new way to sign in without a password
- **Notes, PINs and dates**
- **Keys and recovery words**, for developers and crypto wallets

And it helps you every day:

- **Fills in your logins** on websites and in apps
- **Makes strong passwords**, so you never have to invent one
- **Opens with your fingerprint or face**
- **Keeps things tidy** with folders and a fast search
- **Brings your passwords along** from Apple Passwords, Google Password Manager,
  Bitwarden, Chrome, Safari, Firefox and others

You don't need an account or an email address. Your safe is created on your
device, and it stays there unless you decide otherwise.

## How does it protect me?

We call your safe the **vault**. Everything in it is encrypted. That means it is
scrambled so well that it looks like random noise to anyone without the right
keys.

### Your vault needs two keys

| | What it is | Where it is |
|---|---|---|
| 🔑 **Master password** | The one password you choose and remember | Only in your head |
| 🗝️ **Secret Key** | A long random code that Vossken makes for you | On your device, and in your Emergency Kit |

One key alone opens nothing. If someone finds out your master password, they
still need your Secret Key. If someone finds your Secret Key, they still need
your master password.

### Your Emergency Kit

When you create a vault, Vossken shows you your Secret Key and lets you save it as
a PDF. This is your Emergency Kit. Print it or keep it somewhere safe, but never
together with your master password.

You need it when you get a new phone, or when you restore a backup.

> [!IMPORTANT]
> There is no "forgot my password" button. Nobody can open your vault without
> both keys, and that includes us. This is what keeps it safe, so please take
> good care of both.

### What happens when you save a password

1. You type a password into Vossken and tap **Save**.
2. Vossken encrypts it right there, on your device.
3. Only the scrambled version is written to your phone or computer.
4. When you want to see it again, you unlock the vault, and Vossken unscrambles
   it for you.

Vossken never stores the readable version.

### Protection in everyday life

- **It locks itself.** After 5 minutes without use, and always when you lock your
  device. You can change the 5 minutes in the settings.
- **Secrets stay hidden.** Passwords show up as dots until you tap to see them.
- **Fake websites get nothing on their own.** Vossken suggests a login only where
  the address matches.
- **Copied passwords don't linger.** iPhones delete them from the clipboard after 30
  seconds. You can change this time.
- **Your screen is covered.** Android blocks screenshots of secrets. On iPhone
  they are hidden while the screen is recorded or mirrored. On a Mac, Vossken
  asks the system to leave its window out of captures, but some apps can still
  record it.
- **It asks for your master password now and then.** Every 14 days and after a
  restart, so you don't forget it and a fingerprint alone isn't enough forever.
- **No tracking.** There are no ads, no analytics and no usage statistics.

## Use it on all your devices

Vossken works completely without a server. If you want the same vault on your
phone and your computer, you can turn on **sync**.

Sync needs a [Vossken server](https://github.com/devlancehq/vossken_server) that
you run yourself, or that someone you trust runs for you.

```mermaid
flowchart LR
  A["📱 Your phone<br>encrypts"] -- scrambled data --> S["🖥️ Your server<br>only stores"]
  S -- scrambled data --> B["💻 Your computer<br>decrypts"]
```

Your data is encrypted **before** it leaves your device. The server only passes on
scrambled data. It can't read your passwords, and neither can anyone who breaks
into it. The server's page lists
[exactly what it can see](https://github.com/devlancehq/vossken_server#what-can-the-server-see).

If you lose a device, you can sign it out from another one. Change your master
password too, because the copy on the lost device stays there.

## Good to know

### What does it run on?

| | Works from | Fills in logins from | Passkeys from |
|---|---|---|---|
| **Android** | Android 7 | Android 11 | Android 14 |
| **iPhone** | iOS 15 | iOS 17 | iOS 17 |
| **Mac** | macOS 12 | macOS 14 | macOS 14 |

On an older system, Vossken tells you what isn't available and why.
On a Mac you copy your 2FA codes from the app. On Android and iPhone (from iOS
18) Vossken can fill them in too.

### What can't Vossken protect me from?

No password manager can do everything. It's fair that you know the limits:

- **A hacked device.** If harmful software controls your phone or computer, it can
  see what you see while the vault is open.
- **A weak master password.** The Secret Key helps a lot, but your master password
  still matters on your own device. Choose a long one. At least 10 characters are
  required.
- **Forgetting your master password.** Then nobody can open your vault again. The same
  goes for a new device or a backup if you don't have your Secret Key.
- **Losing your only device without a backup.** Make a backup now and then under
  **Settings › Export backup**. It is encrypted, too.

### What if Vossken disappears one day?

Your vault is on your device, not with us. It keeps working. The full source code
is public, so others could carry on with it.

## A closer look

From here on it gets a bit more technical.

### How the keys work together

```mermaid
flowchart TD
  P["Master password"] --> M["Master key"]
  S["Secret Key"] --> M
  M -- unlocks --> A["Account key"]
  A -- unlocks --> I1["Key for item 1"] --> D1["Item 1"]
  A -- unlocks --> I2["Key for item 2"] --> D2["Item 2"]
```

1. Your master password goes through **Argon2id**, a calculation that is slow and
   needs a lot of memory on purpose. This makes guessing passwords expensive.
2. The result is mixed with your Secret Key. Together they make the **master key**.
3. The master key unlocks the **account key**, which is random.
4. The account key unlocks a **separate random key for every item**.
5. Each item is encrypted with **XChaCha20-Poly1305**. It also detects changes: if
   someone edits even one character of the stored data, Vossken notices and refuses
   to use it.

Because of the account key, changing your master password is quick. Only the
account key gets a new lock, and your items stay as they are.

### How fingerprint and face unlock work

Vossken keeps the master key in encrypted form on your device. Only the device's
security hardware can unlock it, and only after it recognized your fingerprint or
face. If someone adds a new fingerprint or face to your device, this stops working.
You then need your master password and have to turn it on again.

### When does the app go online?

- **To sync**, only with your own server, and only if you turned it on.
- **On Android, to check an app.** Before Vossken fills in a login in an app, it can
  ask the website if that app really belongs to it. No personal data is sent.

That's all. The core library has a test that fails if any other part of it tries
to use the network.

### The three parts of Vossken

| Part | What it does |
|---|---|
| **vossken_app** (you are here) | Everything you see and tap |
| [**vossken_core**](https://github.com/devlancehq/vossken_core) | The engine: encryption, storage, search and sync |
| [**vossken_server**](https://github.com/devlancehq/vossken_server) | The optional server for sync |

The app never encrypts anything itself. It hands everything to the core. So there
is only one place where the security has to be right, and only one place to check.
All details are in the core's
[cryptography page](https://github.com/devlancehq/vossken_core/blob/main/docs/crypto.md).

## For developers

The app is built with Flutter. The core is a native library written in Go.

### Build and run

```bash
flutter run
```

You don't have to build the core. The first build downloads it from its
[release on GitHub](https://github.com/devlancehq/vossken_core/releases) and checks that nobody changed
the file. If you work on the core yourself,
[you can use your own build](packages/vossken_core/README.md#use-a-core-you-built-yourself).

### Test

```bash
flutter test
```

On a device or simulator, to check that the core is included and works:

```bash
flutter test integration_test -d <device>
```

The AutoFill extension for iPhone and Mac has its own tests:

```bash
cd packages/vossken_credentials/darwin/VosskenProvider && swift test
```

### Where to find things

| Folder | What's inside |
|---|---|
| `lib/` | The app |
| `packages/vossken_core/` | The connection to the core library |
| `packages/` | Small plugins for autofill, biometrics, the camera and more |
| `testing/` | Stand-ins that the tests use |
| `integration_test/` | Tests that run on a real device |

## Join in

Ideas, bug reports and code are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) explains
how it works.

Did you find a security problem? Please don't post it publicly. Report it as
described in the
[security policy](SECURITY.md).

## License

Copyright (C) 2026 Devlance UG (haftungsbeschränkt)

Vossken is open source under the
[GNU Affero General Public License v3.0](LICENSE) (AGPL-3.0-only). In short: you may
use, study, change and share it. If you distribute a changed version, or offer it
over a network, you must give its users the source code under the same license.

The licenses of the libraries it includes are in [third_party](third_party) and on
the app's license page.
