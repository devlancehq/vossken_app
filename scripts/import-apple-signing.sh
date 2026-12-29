#!/usr/bin/env bash
# Prepares a Mac without an Xcode account to sign the app for Apple. Made for GitHub, not for your own Mac.
#
#   scripts/import-apple-signing.sh ios
#   scripts/import-apple-signing.sh macos
#
# Needs these variables, the files as base64:
#   APPLE_CERTIFICATE, APPLE_CERTIFICATE_PASSWORD   the Apple Distribution certificate with its key (.p12)
#   APPLE_PROFILE_APP, APPLE_PROFILE_AUTOFILL       the App Store profiles for this platform
# Only for macos:
#   APPLE_INSTALLER_CERTIFICATE, APPLE_INSTALLER_CERTIFICATE_PASSWORD
#                                                   the Mac Installer Distribution certificate with its key (.p12)
#
# Prints the path of the export options for scripts/build-ios.sh or scripts/build-macos.sh.
set -euo pipefail

cd "$(dirname "$0")/.."
platform=${1:-}
case $platform in
ios) id_key=application-identifier extension=mobileprovision ;;
macos)
	id_key=com.apple.application-identifier extension=provisionprofile
	: "${APPLE_INSTALLER_CERTIFICATE:?}" "${APPLE_INSTALLER_CERTIFICATE_PASSWORD:?}"
	;;
*)
	echo "usage: $0 ios|macos" >&2
	exit 1
	;;
esac
: "${APPLE_CERTIFICATE:?}" "${APPLE_CERTIFICATE_PASSWORD:?}" "${APPLE_PROFILE_APP:?}" "${APPLE_PROFILE_AUTOFILL:?}"
work=${RUNNER_TEMP:?this script is only for GitHub}
umask 077

keychain=$work/signing.keychain-db
password=$(openssl rand -hex 24)
security create-keychain -p "$password" "$keychain"
security set-keychain-settings -lut 3600 "$keychain"
security unlock-keychain -p "$password" "$keychain"
add_certificate() {
	base64 --decode <<<"$1" >"$work/certificate.p12"
	security import "$work/certificate.p12" -P "$2" -f pkcs12 -k "$keychain" \
		-T /usr/bin/codesign -T /usr/bin/security -T /usr/bin/productbuild >&2
	rm "$work/certificate.p12"
}
add_certificate "$APPLE_CERTIFICATE" "$APPLE_CERTIFICATE_PASSWORD"
if [ "$platform" = macos ]; then
	add_certificate "$APPLE_INSTALLER_CERTIFICATE" "$APPLE_INSTALLER_CERTIFICATE_PASSWORD"
fi
security set-key-partition-list -S apple-tool:,apple: -s -k "$password" "$keychain" >/dev/null
security list-keychains -d user -s "$keychain" login.keychain-db

options=$work/ExportOptions.plist
cp "$platform/ExportOptions.plist" "$options"
/usr/libexec/PlistBuddy -c "Set :signingStyle manual" -c "Add :signingCertificate string Apple Distribution" \
	-c "Add :provisioningProfiles dict" "$options"
if [ "$platform" = macos ]; then
	# The older name of "Mac Installer Distribution", and the one inside the certificate.
	/usr/libexec/PlistBuddy -c "Add :installerSigningCertificate string 3rd Party Mac Developer Installer" "$options"
fi

profiles="$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles"
mkdir -p "$profiles"
add_profile() {
	local id=$1 file="$work/$1.$extension" plist="$work/$1.plist" uuid
	base64 --decode <<<"$2" >"$file"
	security cms -D -i "$file" -o "$plist"
	if [ "$(/usr/libexec/PlistBuddy -c "Print :Entitlements:$id_key" "$plist")" != "933LZAMY8Z.$id" ]; then
		echo "!! the profile for $id belongs to another app or platform" >&2
		exit 1
	fi
	uuid=$(/usr/libexec/PlistBuddy -c "Print :UUID" "$plist")
	mv "$file" "$profiles/$uuid.$extension"
	/usr/libexec/PlistBuddy -c "Add :provisioningProfiles:$id string $uuid" "$options"
	rm "$plist"
}
add_profile com.vossken.app "$APPLE_PROFILE_APP"
add_profile com.vossken.app.autofill "$APPLE_PROFILE_AUTOFILL"
echo "$options"
