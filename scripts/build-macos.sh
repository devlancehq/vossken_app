#!/usr/bin/env bash
# Builds the signed Mac app for App Store Connect. It uploads nothing.
#
#   scripts/build-macos.sh v1.2.0-beta.1
#
# Needs Xcode, signed in to the team that owns the app, see CONTRIBUTING.md.
set -euo pipefail

cd "$(dirname "$0")/.."
tag=${1:?usage: $0 <tag>}
versions=$(scripts/app-version.sh "$tag")
version=$(sed -n 's/^version=//p' <<<"$versions")
name=$(sed -n 's/^name=//p' <<<"$versions")
number=$(sed -n 's/^number=//p' <<<"$versions")
archive=build/macos/archive/Runner.xcarchive

# The build itself needs no certificate. Only the export at the end signs the app for the App Store.
flutter build macos --release --config-only \
	--build-name="$name" --build-number="$number" --dart-define=VOSSKEN_VERSION="$version"
rm -rf "$archive" build/macos/pkg
xcodebuild archive -workspace macos/Runner.xcworkspace -scheme Runner -configuration Release \
	-destination "generic/platform=macOS" -archivePath "$archive" -derivedDataPath build/macos \
	CODE_SIGNING_ALLOWED=NO -quiet

# The export takes the entitlements from the app in the archive, so they have to be in there already.
app=$archive/Products/Applications/Vossken.app
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
team=$(/usr/libexec/PlistBuddy -c "Print :teamID" macos/ExportOptions.plist)
sed "s/\$(AppIdentifierPrefix)/$team./" macos/AutoFill/AutoFill.entitlements >"$work/autofill.entitlements"
sed "s/\$(AppIdentifierPrefix)/$team./" macos/Runner/Release.entitlements >"$work/app.entitlements"
codesign --force --sign - "$app"/Contents/Frameworks/*.framework
codesign --force --sign - --entitlements "$work/autofill.entitlements" "$app"/Contents/PlugIns/*.appex
codesign --force --sign - --entitlements "$work/app.entitlements" "$app"

options=(-exportOptionsPlist macos/ExportOptions.plist -allowProvisioningUpdates)
if [ -n "${EXPORT_OPTIONS:-}" ]; then options=(-exportOptionsPlist "$EXPORT_OPTIONS"); fi
xcodebuild -exportArchive -archivePath "$archive" -exportPath build/macos/pkg "${options[@]}"

# Xcode can write a letter like "ä" in the team name differently than the certificate does. The app then looks
# signed, but App Store Connect refuses it.
pkgutil --expand-full build/macos/pkg/*.pkg "$work/pkg"
signed=$(find "$work/pkg" -name Vossken.app -type d -prune)
for part in "$signed"/Contents/{Frameworks/*.framework,PlugIns/*.appex} "$signed"; do
	result=$(codesign --verify --strict -vv "$part" 2>&1) || true
	if [[ $result != *"satisfies its Designated Requirement"* ]]; then
		echo "$result" >&2
		echo "The signature is not valid. Is there an Apple Distribution certificate in the keychain?" >&2
		exit 1
	fi
done
pkgutil --check-signature build/macos/pkg/*.pkg

echo "Version $version, build number $number"
