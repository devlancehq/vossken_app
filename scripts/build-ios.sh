#!/usr/bin/env bash
# Builds the signed iPhone app for App Store Connect. It uploads nothing.
#
#   scripts/build-ios.sh v1.2.0-beta.1
#
# Needs Xcode, signed in to the team that owns the app, see CONTRIBUTING.md.
set -euo pipefail

cd "$(dirname "$0")/.."
tag=${1:?usage: $0 <tag>}
versions=$(scripts/app-version.sh "$tag")
version=$(sed -n 's/^version=//p' <<<"$versions")
name=$(sed -n 's/^name=//p' <<<"$versions")
number=$(sed -n 's/^number=//p' <<<"$versions")

# The build itself needs no certificate. Only the export at the end signs the app for the App Store.
flutter build ipa --release --no-codesign \
	--build-name="$name" --build-number="$number" --dart-define=VOSSKEN_VERSION="$version"

# The export takes the entitlements from the app in the archive, so they have to be in there already.
app=build/ios/archive/Runner.xcarchive/Products/Applications/Runner.app
codesign --force --sign - --entitlements ios/AutoFill/AutoFill.entitlements "$app"/PlugIns/*.appex
codesign --force --sign - --entitlements ios/Runner/Runner.entitlements "$app"

rm -rf build/ios/ipa
options=(-exportOptionsPlist ios/ExportOptions.plist -allowProvisioningUpdates)
if [ -n "${EXPORT_OPTIONS:-}" ]; then options=(-exportOptionsPlist "$EXPORT_OPTIONS"); fi
xcodebuild -exportArchive -archivePath build/ios/archive/Runner.xcarchive -exportPath build/ios/ipa "${options[@]}"

# Xcode can write a letter like "ä" in the team name differently than the certificate does. The app then looks
# signed, but App Store Connect refuses it.
check=$(mktemp -d)
trap 'rm -rf "$check"' EXIT
unzip -q build/ios/ipa/*.ipa -d "$check"
for part in "$check"/Payload/*.app/{Frameworks/*.framework,PlugIns/*.appex} "$check"/Payload/*.app; do
	result=$(codesign --verify --strict -vv "$part" 2>&1) || true
	if [[ $result != *"satisfies its Designated Requirement"* ]]; then
		echo "$result" >&2
		echo "The signature is not valid. Is there an Apple Distribution certificate in the keychain?" >&2
		exit 1
	fi
done

echo "Version $version, build number $number"
