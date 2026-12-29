#!/usr/bin/env bash
# Uploads a signed app to TestFlight. Made for GitHub, not for your own Mac.
#
#   scripts/upload-testflight.sh ios build/ios/ipa/Vossken.ipa
#   scripts/upload-testflight.sh macos build/macos/pkg/Vossken.pkg
#
# Needs KEY, KEY_ID and ISSUER_ID, a key for App Store Connect that belongs to one user.
set -euo pipefail

platform=${1:?usage: $0 ios|macos <file>}
file=${2:?usage: $0 ios|macos <file>}
: "${KEY:?}" "${KEY_ID:?}" "${ISSUER_ID:?}"
umask 077
export API_PRIVATE_KEYS_DIR="${RUNNER_TEMP:?this script is only for GitHub}/keys"
trap 'rm -rf "$API_PRIVATE_KEYS_DIR"' EXIT
mkdir "$API_PRIVATE_KEYS_DIR"
printf '%s\n' "$KEY" >"$API_PRIVATE_KEYS_DIR/AuthKey_$KEY_ID.p8"
# The key belongs to a user who can only reach this app. Apple's team keys reach every app.
xcrun altool --upload-app -f "$file" -t "$platform" \
	--api-key "$KEY_ID" --api-key-subject user --api-issuer "$ISSUER_ID"
