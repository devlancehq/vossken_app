#!/usr/bin/env python3
"""Writes the list of browsers that may name the website they ask for.

Reads Google's published list of trusted browsers and keeps the ones below.
Every browser in the result can speak for any website, so before adding one,
compare its fingerprints with a list from its own maker:

  Firefox  https://accounts.firefox.com/.well-known/assetlinks.json
  Edge     https://login.microsoftonline.com/.well-known/assetlinks.json
  Brave    https://brave.com/.well-known/assetlinks.json

Run it by hand from this package and review the difference:

  curl -fsSO https://www.gstatic.com/gpm-passkeys-privileged-apps/apps.json
  python3 tool/update_browsers.py apps.json
"""

import json
import pathlib
import re
import sys

BROWSERS = [
    "com.android.chrome",
    "com.chrome.beta",
    "com.brave.browser",
    "com.microsoft.emmx",
    "org.mozilla.firefox",
]
FINGERPRINT = re.compile(r"([0-9A-F]{2}:){31}[0-9A-F]{2}")
OUT = pathlib.Path(__file__).parent.parent / "android/src/main/res/raw/vossken_browsers.json"

published = {
    app["info"]["package_name"]: app["info"]["signatures"]
    for app in json.loads(pathlib.Path(sys.argv[1]).read_text())["apps"]
    if app["type"] == "android"
}
apps = []
for name in BROWSERS:
    signatures = [s for s in published[name] if s["build"] == "release"]
    assert signatures, name
    assert all(FINGERPRINT.fullmatch(s["cert_fingerprint_sha256"]) for s in signatures), name
    apps.append({"type": "android", "info": {"package_name": name, "signatures": signatures}})
OUT.write_text(json.dumps({"apps": apps}, indent=2) + "\n")
