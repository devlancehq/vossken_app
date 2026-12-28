#!/usr/bin/env python3
"""Uploads the signed app bundle to Google Play and downloads the APK that Google signed.

  scripts/upload-android.py v1.2.0-beta.1 app-release.aab Vossken.apk

Every version goes to the internal testers only. A person brings a release from there to everyone in Play Console, so
the account behind PLAY_TOKEN needs no right to publish for everyone. PLAY_TOKEN is an access token for the Google Play
Developer API.
"""

import json
import os
import subprocess
import sys
import time
import urllib.error
import urllib.request

PACKAGE = "com.vossken.app"
HOST = os.environ.get("PLAY_HOST", "https://androidpublisher.googleapis.com")
APP = f"/androidpublisher/v3/applications/{PACKAGE}"


class PlayError(Exception):
    pass


def call(method, path, body=None, content_type="application/json", raw=False):
    if body is not None and not isinstance(body, bytes):
        body = json.dumps(body).encode()
    request = urllib.request.Request(HOST + path, data=body, method=method)
    request.add_header("Authorization", "Bearer " + os.environ["PLAY_TOKEN"])
    if body is not None:
        request.add_header("Content-Type", content_type)
    try:
        with urllib.request.urlopen(request, timeout=600) as response:
            data = response.read()
    except urllib.error.HTTPError as error:
        text = error.read().decode(errors="replace")
        try:
            text = json.loads(text)["error"]["message"]
        except (ValueError, KeyError, TypeError):
            pass
        raise PlayError(f"Google Play answered {error.code}: {text}") from None
    return data if raw else json.loads(data or b"{}")


def publish(edit, track, release):
    call("PUT", f"{APP}/edits/{edit}/tracks/{track}", {"track": track, "releases": [release]})
    call("POST", f"{APP}/edits/{edit}:commit", b"")


def build_number(tag):
    script = os.path.join(os.path.dirname(os.path.abspath(__file__)), "app-version.sh")
    lines = subprocess.run([script, tag], check=True, capture_output=True, text=True).stdout.split()
    return int(dict(line.split("=", 1) for line in lines)["number"])


def upload(tag, bundle):
    edit = call("POST", f"{APP}/edits", {})["id"]
    # A second try after a failed download must not upload the same build again.
    known = call("GET", f"{APP}/edits/{edit}/bundles").get("bundles", [])
    if build_number(tag) in [b["versionCode"] for b in known]:
        print("Google Play already has this build.")
        return build_number(tag)
    with open(bundle, "rb") as file:
        code = call(
            "POST",
            f"/upload{APP}/edits/{edit}/bundles?uploadType=media",
            file.read(),
            "application/octet-stream",
        )["versionCode"]

    release = {"name": tag.removeprefix("v"), "versionCodes": [str(code)], "status": "draft"}
    # Google calls the track for internal testing "internal" or "qa".
    tracks = {t["track"] for t in call("GET", f"{APP}/edits/{edit}/tracks").get("tracks", [])}
    track = "qa" if "qa" in tracks and "internal" not in tracks else "internal"
    try:
        publish(edit, track, release | {"status": "completed"})
        print(f"Build {code} is available to the internal testers.")
    except PlayError as error:
        # Until the app has its first public release, Google may accept only drafts.
        if "draft app" not in str(error):
            raise
        publish(edit, track, release)
        print(f"Build {code} is a draft for the internal testers. Publish it in Play Console.")
    return code


def download(code, target):
    # Google needs a moment to sign the APKs.
    for _ in range(20):
        try:
            keys = call("GET", f"{APP}/generatedApks/{code}").get("generatedApks", [])
        except PlayError as error:
            if "answered 404" not in str(error):
                raise
            keys = []
        ids = [k["generatedUniversalApk"]["downloadId"] for k in keys if "generatedUniversalApk" in k]
        if ids:
            path = f"{APP}/generatedApks/{code}/downloads/{ids[0]}:download?alt=media"
            with open(target, "wb") as file:
                file.write(call("GET", path, raw=True))
            print(f"Saved the APK as {target}.")
            return
        time.sleep(float(os.environ.get("PLAY_WAIT", "15")))
    raise PlayError("The upload worked, but Google has no signed APK yet.")


def main():
    if len(sys.argv) != 4:
        sys.exit(f"usage: {sys.argv[0]} <tag> <bundle> <apk>")
    tag, bundle, apk = sys.argv[1:]
    try:
        download(upload(tag, bundle), apk)
    except PlayError as error:
        sys.exit(f"!! {error}")


if __name__ == "__main__":
    main()
