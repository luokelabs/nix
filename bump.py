#!/usr/bin/env python3
"""Point sources.json at the latest release of luokelabs/luoke-engine.

    ./bump.py        rewrites sources.json if the release or its checksum changed; prints what it did

Needs gh (GH_TOKEN, or a logged-in gh). The checksum is the one published beside the archive.
"""
import json
import pathlib
import re
import subprocess
import sys
import urllib.request

REPO = "luokelabs/luoke-engine"
SOURCES = pathlib.Path(__file__).with_name("sources.json")


def latest():
    tag = subprocess.run(
        ["gh", "api", f"repos/{REPO}/releases/latest", "-q", ".tag_name"], check=True, capture_output=True, text=True
    ).stdout.strip()
    if not re.fullmatch(r"v\d+\.\d+\.\d+", tag):
        sys.exit(f"unexpected tag: {tag}")
    version = tag[1:]
    url = f"https://github.com/{REPO}/releases/download/{tag}/luoke-engine-{version}-macos-arm64.tar.gz"
    with urllib.request.urlopen(url + ".sha256", timeout=60) as answer:
        words = answer.read().decode().split()
    sha256 = words[0] if words else ""
    if not re.fullmatch(r"[0-9a-f]{64}", sha256):
        sys.exit(f"unexpected checksum for {url}: {sha256}")
    return {"version": version, "url": url, "sha256": sha256}


def main():
    sources = json.loads(SOURCES.read_text())
    now = latest()
    if sources.get("luoke-engine") == now:
        print(f"already at {now['version']} ({now['sha256']})")
        return
    sources["luoke-engine"] = now
    SOURCES.write_text(json.dumps(sources, indent=2) + "\n")
    print(f"updated to {now['version']} ({now['sha256']})")


if __name__ == "__main__":
    main()
