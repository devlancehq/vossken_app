# Privacy policy for the Vossken app

**Effective date: December 29, 2026**

This policy covers the Vossken app for Android, iPhone and Mac.

## In short

- Your passwords and other secrets stay on your device, encrypted.
- We have no accounts, ads, analytics or tracking.
- We never receive your vault, your master password or your Secret Key.
- Sync is optional. It uses a server that you choose, not one of ours.

## Who is responsible

Devlance UG (haftungsbeschränkt)\
Friedrichstraße 155\
10117 Berlin, Germany

Represented by the managing director: Mohamed Al Kainai\
Commercial register: Amtsgericht Charlottenburg, HRB 293172 B\
Email: privacy@vossken.com

We have not appointed a data protection officer, as we are not legally required to do so.

## What stays on your device

Vossken keeps everything you save in an encrypted vault on your device. This includes logins, passkeys, 2FA codes, notes, keys and folders.

- **Your master password** is never stored and never sent anywhere.
- **Your Secret Key** is kept in the protected storage of your device: the Android Keystore protects it on Android, and the Keychain on iPhone and Mac.
- **Fingerprint and face unlock** are handled by your device. Vossken only learns whether it recognized you. It never receives your fingerprint or face data.
- **The camera** is used only to read QR codes that you point it at. Pictures are not saved or sent.
- **The vault is left out of the automatic backups** of your phone and Mac. You can export an encrypted backup yourself and choose where to save it.

We have no access to any of this. If you lose your master password or Secret Key, we cannot recover your vault.

## When data leaves your device

### Sync, if you turn it on

Sync is off until you turn it on. It connects only to the server whose address you enter. You run this server yourself, or someone you trust runs it for you. Devlance does not run it and receives no data from it.

Your items, folders and device names are encrypted on your device before they are sent. The server cannot read them. The connection itself is encrypted too.

To work, the server also handles some information that it can read:

- a random ID for your vault and a random ID for each device
- the public half of your login key, and the technical settings needed to open the vault with your keys
- how many entries there are, how big they are and when they change
- the day a device was added and the day it was last seen
- when a device logs in, and its IP address

The Vossken server software uses the IP address only to limit failed attempts and does not write it to its logs. Whoever runs the server is responsible for it and for any other systems in front of it. Please ask them if you have questions about that server.

### Checking an app on Android

Before Vossken fills in a login in an Android app, it can ask the website whether that app really belongs to it. To do this, it loads a public file from the website. Nothing about you or your vault is sent. As with every visit to a website, the website can see your IP address.

### When you use your data somewhere

Some things leave Vossken because you ask for it:

- **Filling in a login or 2FA code** passes it to the app or website you are signing in to.
- **Using a passkey** sends that website what it needs to sign you in, but never the secret part of the passkey.
- **Copying** puts a value on your device's clipboard.
- **Opening a link** opens it in your browser or another app.
- **Saving a backup or your Emergency Kit** writes a file to the place you choose. The Emergency Kit contains your readable Secret Key, so keep it safe.

What happens to the data there depends on the app, website or storage service you use.

## App stores and crash reports

If you get Vossken from Google Play or the App Store, Google or Apple processes data about the download under its own privacy policy.

Vossken contains no crash reporting service of its own. If you allowed your device to share usage and crash information with app developers, Google or Apple may show us statistics and technical crash reports. They are not meant to identify you, and we use them only to find and fix problems. You can turn this off in your device's settings. The legal basis is our legitimate interest in a stable and secure app (Art. 6(1)(f) GDPR).

- [Google's privacy policy](https://policies.google.com/privacy)
- [Apple's privacy policy](https://www.apple.com/legal/privacy/)

## When you read this policy online

This page is hosted on GitHub, and the address vossken.com/privacy forwards you there through Cloudflare. As with every visit to a website, both can see technical data such as your IP address. The legal basis is our legitimate interest in making this policy available (Art. 6(1)(f) GDPR).

- [GitHub's privacy statement](https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement)
- [Cloudflare's privacy policy](https://www.cloudflare.com/privacypolicy/)

## When you write to us

If you email us, we process your address, your message and anything you attach, so that we can answer you. **Please never send us your master password, your Secret Key or any other secret.**

The legal basis is Art. 6(1)(b) GDPR if your message is about a contract, and otherwise our legitimate interest in answering you (Art. 6(1)(f) GDPR).

We use Google Workspace for email, provided by Google Cloud EMEA Limited, 70 Sir John Rogerson's Quay, Dublin 2, Ireland. Google processes the messages for us. It cannot be ruled out that data is also transferred to Google LLC in the USA. Such transfers are covered by the EU-U.S. Data Privacy Framework and the EU standard contractual clauses.

We delete your message once it has been dealt with and is no longer needed, unless the law requires us to keep it longer.

## We do not sell or share your data

We do not sell personal data, use it for advertising or build profiles. We make no automated decisions about you.

## How to delete your data

**On your device:** open **Settings** in Vossken and choose **Delete vault from this phone** (or **from this computer**). This deletes your items, your folders and the Secret Key saved on that device. Do this before you uninstall the app, so that nothing is left behind.

**On your sync server:** do this first if you use sync. Open **Settings › Sync**, choose **Turn off sync** and then **Delete everything from the server**. This deletes the encrypted vault, the list of its devices and their logins from the server. Your other devices stop syncing, but each keeps its own copy until you delete the vault there too.

Neither step can be undone. Backups you exported, your Emergency Kit and backups made by whoever runs the server are not deleted. You have to remove your own copies yourself, and ask the person who runs the server about theirs.

There is no account with us to delete. If you want us to delete emails you sent us, write to privacy@vossken.com.

## Your rights

Under the GDPR, you have the right to:

- know what personal data we hold about you, and get a copy of it
- have wrong data corrected
- have your data deleted, or its use restricted
- receive data you gave us in a common format
- **object to processing that is based on our legitimate interest**, for reasons that arise from your particular situation

To use these rights, write to privacy@vossken.com. We cannot give you access to your vault or restore it, because we do not have it.

You can also complain to a data protection authority. Ours is:

Berliner Beauftragte für Datenschutz und Informationsfreiheit\
Alt-Moabit 59–61\
10555 Berlin, Germany

## Children

Vossken is meant for adults and is not directed at children.

## Changes to this policy

We update this policy when the app or the law changes. The current version is always on this page, with the date it took effect.
