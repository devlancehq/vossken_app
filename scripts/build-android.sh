#!/usr/bin/env bash
# Builds the signed app bundle for Google Play. It uploads nothing.
#
#   scripts/build-android.sh v1.2.0-beta.1
#
# Needs android/key.properties, see CONTRIBUTING.md.
set -euo pipefail

cd "$(dirname "$0")/.."
tag=${1:?usage: $0 <tag>}
versions=$(scripts/app-version.sh "$tag")
version=$(sed -n 's/^version=//p' <<<"$versions")
name=$(sed -n 's/^name=//p' <<<"$versions")
number=$(sed -n 's/^number=//p' <<<"$versions")

if [ ! -f android/key.properties ]; then
	echo "!! android/key.properties is missing, so there is no key to sign with" >&2
	exit 1
fi
flutter build appbundle --release \
	--build-name="$name" --build-number="$number" --dart-define=VOSSKEN_VERSION="$version"
echo "Version $version, build number $number"
