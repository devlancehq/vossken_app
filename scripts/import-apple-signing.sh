#!/usr/bin/env bash
# Prepares a Mac without an Xcode account to sign the iPhone app. Made for GitHub, not for your own Mac.
#
# Needs these variables, the files as base64:
#   APPLE_CERTIFICATE, APPLE_CERTIFICATE_PASSWORD   the Apple Distribution certificate with its key (.p12)
#   APPLE_PROFILE_APP, APPLE_PROFILE_AUTOFILL       the App Store profiles (.mobileprovision)
#
# Prints the path of the export options for scripts/build-ios.sh.
set -euo pipefail

cd "$(dirname "$0")/.."
: "${APPLE_CERTIFICATE:?}" "${APPLE_CERTIFICATE_PASSWORD:?}" "${APPLE_PROFILE_APP:?}" "${APPLE_PROFILE_AUTOFILL:?}"
work=${RUNNER_TEMP:?this script is only for GitHub}
umask 077

keychain=$work/signing.keychain-db
password=$(openssl rand -hex 24)
base64 --decode <<<"$APPLE_CERTIFICATE" >"$work/certificate.p12"
security create-keychain -p "$password" "$keychain"
security set-keychain-settings -lut 3600 "$keychain"
security unlock-keychain -p "$password" "$keychain"
security import "$work/certificate.p12" -P "$APPLE_CERTIFICATE_PASSWORD" -f pkcs12 -k "$keychain" \
	-T /usr/bin/codesign -T /usr/bin/security >&2
rm "$work/certificate.p12"
security set-key-partition-list -S apple-tool:,apple: -s -k "$password" "$keychain" >/dev/null
security list-keychains -d user -s "$keychain" login.keychain-db

options=$work/ExportOptions.plist
cp ios/ExportOptions.plist "$options"
/usr/libexec/PlistBuddy -c "Set :signingStyle manual" -c "Add :signingCertificate string Apple Distribution" \
	-c "Add :provisioningProfiles dict" "$options"

profiles="$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles"
mkdir -p "$profiles"
add_profile() {
	local id=$1 file="$work/$1.mobileprovision" plist="$work/$1.plist" uuid
	base64 --decode <<<"$2" >"$file"
	security cms -D -i "$file" -o "$plist"
	if [ "$(/usr/libexec/PlistBuddy -c "Print :Entitlements:application-identifier" "$plist")" != "933LZAMY8Z.$id" ]; then
		echo "!! the profile for $id belongs to another app" >&2
		exit 1
	fi
	uuid=$(/usr/libexec/PlistBuddy -c "Print :UUID" "$plist")
	mv "$file" "$profiles/$uuid.mobileprovision"
	/usr/libexec/PlistBuddy -c "Add :provisioningProfiles:$id string $uuid" "$options"
	rm "$plist"
}
add_profile com.vossken.app "$APPLE_PROFILE_APP"
add_profile com.vossken.app.autofill "$APPLE_PROFILE_AUTOFILL"
echo "$options"
