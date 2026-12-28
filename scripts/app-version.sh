#!/usr/bin/env bash
# Turns a version tag into the versions the app needs.
#
#   scripts/app-version.sh v1.2.0-beta.1
#
#   version=1.2.0-beta.1   shown in the app
#   name=1.2.0             the stores and Apple allow only three numbers
#   number=10200301        the build number, higher for every newer version
#
# The build number is made of the version: 1 02 00 301. The last three digits are 001 to 299 for
# alpha, 301 to 599 for beta, 601 to 899 for rc and 999 for the release itself.
set -euo pipefail

tag=${1:?usage: $0 <tag>}
n='(0|[1-9][0-9]*)'
if [[ ! $tag =~ ^v$n\.$n\.$n(-(alpha|beta|rc)\.$n)?$ ]]; then
	echo "!! '$tag' is not a version like v1.2.0 or v1.2.0-beta.1" >&2
	exit 1
fi
major=${BASH_REMATCH[1]} minor=${BASH_REMATCH[2]} patch=${BASH_REMATCH[3]}
stage=${BASH_REMATCH[5]:-} count=${BASH_REMATCH[6]:-}
case $stage in
alpha) base=0 ;;
beta) base=300 ;;
rc) base=600 ;;
*) base=999 count=0 ;;
esac
if [ -n "$stage" ] && { [ "$count" -lt 1 ] || [ "$count" -gt 299 ]; }; then
	echo "!! the number after $stage has to be between 1 and 299" >&2
	exit 1
fi
if [ "$major" -gt 200 ] || [ "$minor" -gt 99 ] || [ "$patch" -gt 99 ]; then
	echo "!! $tag is too high for a build number" >&2
	exit 1
fi
echo "version=${tag#v}"
echo "name=$major.$minor.$patch"
echo "number=$((major * 10000000 + minor * 100000 + patch * 1000 + base + count))"
