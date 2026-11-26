#!/usr/bin/env python3
"""Refresh Casks/natcatty.rb from the latest stable Natcatty release.

The release tag determines the download URL; the version inside the tag's
mygo.json determines the asset filenames and the cask's version. Checksums come
from the release's SHA256SUMS, and the minimum macOS version comes from the same
mygo.json. Only those fields are rewritten; the rest of the cask is left alone.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
import urllib.request
from pathlib import Path

REPO = "mslxl/Natcatty"
LATEST_URL = f"https://github.com/{REPO}/releases/latest"
RAW_URL = f"https://raw.githubusercontent.com/{REPO}"
DOWNLOAD_URL = f"https://github.com/{REPO}/releases/download"
USER_AGENT = "mslxl-homebrew-tap-cask-updater"

MACOS_CODENAMES = {
    "13": "ventura",
    "14": "sonoma",
    "15": "sequoia",
    "26": "tahoe",
}


def fetch(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=120) as response:
        return response.read()


def latest_stable_tag() -> str:
    request = urllib.request.Request(LATEST_URL, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=120) as response:
        final_url = response.geturl()
    tag = final_url.rstrip("/").rsplit("/", 1)[-1]
    if not re.fullmatch(r"v\d+\.\d+\.\d+", tag):
        raise SystemExit(f"latest release is not a stable tag: {final_url}")
    return tag


def release_fields(tag: str) -> tuple[str, str, str, str]:
    manifest = json.loads(fetch(f"{RAW_URL}/{tag}/mygo.json"))
    version = manifest.get("version")
    if version != tag.removeprefix("v"):
        raise SystemExit(
            f"tag {tag} does not match mygo.json version {version!r}"
        )

    minimum = manifest.get("macos", {}).get("minimumSystemVersion")
    if not minimum:
        raise SystemExit("mygo.json does not declare macos.minimumSystemVersion")
    codename = MACOS_CODENAMES.get(minimum.split(".", 1)[0])
    if not codename:
        raise SystemExit(f"no Homebrew macOS codename is known for {minimum}")

    sums_text = fetch(f"{DOWNLOAD_URL}/{tag}/SHA256SUMS").decode()
    sums: dict[str, str] = {}
    for line in sums_text.splitlines():
        parts = line.split()
        if len(parts) == 2:
            sums[parts[1]] = parts[0]

    arm_asset = f"natcatty-{version}-macos-arm64.dmg"
    intel_asset = f"natcatty-{version}-macos-amd64.dmg"
    try:
        arm = sums[arm_asset]
        intel = sums[intel_asset]
    except KeyError as error:
        raise SystemExit(f"SHA256SUMS has no entry for {error}") from error
    for checksum in (arm, intel):
        if not re.fullmatch(r"[0-9a-f]{64}", checksum):
            raise SystemExit(f"invalid checksum in SHA256SUMS: {checksum!r}")

    return version, arm, intel, codename


def render(cask: str, version: str, arm: str, intel: str, codename: str) -> str:
    replacements = [
        (r'(?m)^  version "[^"]*"$', f'  version "{version}"'),
        (r'(?m)^  sha256 arm:\s+"[0-9a-f]{64}",$', f'  sha256 arm:   "{arm}",'),
        (r'(?m)^\s+intel: "[0-9a-f]{64}"$', f'         intel: "{intel}"'),
        (r'(?m)^  depends_on macos: :[a-z_]+$', f"  depends_on macos: :{codename}"),
    ]
    for pattern, replacement in replacements:
        cask, count = re.subn(pattern, replacement, cask, count=1)
        if count != 1:
            raise SystemExit(f"cask does not contain a line matching {pattern!r}")
    return cask


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cask", default="Casks/natcatty.rb")
    args = parser.parse_args()

    tag = latest_stable_tag()
    version, arm, intel, codename = release_fields(tag)

    path = Path(args.cask)
    original = path.read_text()
    updated = render(original, version, arm, intel, codename)
    if updated == original:
        print(f"natcatty {version} is already current")
        return 0

    path.write_text(updated)
    print(f"updated {path} to natcatty {version} ({tag})")
    print(f"  sha256 arm:   {arm}")
    print(f"  sha256 intel: {intel}")
    print(f"  depends_on macos: :{codename}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
