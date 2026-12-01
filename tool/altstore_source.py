#!/usr/bin/env python3
"""Writes the AltStore / SideStore source (altstore.json) for a release.

Format: https://faq.altstore.io/developers/make-a-source (AltStore Classic:
unsigned IPA, signed on the device with the user's Apple ID).

Run by .github/workflows/release.yml for beta and stable tags; the file is
attached to the GitHub release and served at
https://better-betteruntis.eu/altstore.json (worker/src/altstore.ts).

  python3 tool/altstore_source.py --ipa X.ipa --tag v0.5.12-beta \
      --notes .github/release-notes/v0.5.12-beta.md \
      [--previous old-altstore.json] --out altstore.json

`version` / `buildVersion` / `minOSVersion` and the privacy keys come from
the IPA's Info.plist, because AltStore refuses an install whose values
don't match the IPA. Versions are kept newest first (AltStore takes the
first as the latest), at most MAX_VERSIONS.
"""

import argparse
import datetime
import json
import os
import plistlib
import re
import sys
import zipfile

REPO = "Brandart1/better-betteruntis"
RAW = f"https://raw.githubusercontent.com/{REPO}/main"
MAX_VERSIONS = 10
MAX_NOTES = 3000
SCREENSHOTS = ["week", "day", "contrast", "settings", "lesson", "info", "absences", "exams"]

DESCRIPTION = (
    "A fast, friendly WebUntis timetable app: week and day view with "
    "substitutions, cancellations and exams, the info center (homework, exams, "
    "absences, office hours, messages), notifications for changes, a daily "
    "summary, calendar export, high contrast and large text, and an optional "
    "end-to-end encrypted sync.\n\n"
    "Independent open-source app (GPLv3), not affiliated with Untis GmbH. "
    "Your login data stays on your device.\n\n"
    "With a free Apple ID the app has to be refreshed every 7 days "
    "(AltStore with AltServer, or SideStore on the phone)."
)


def info_plist(ipa_path):
    with zipfile.ZipFile(ipa_path) as z:
        names = [
            n for n in z.namelist()
            if re.fullmatch(r"Payload/[^/]+\.app/Info\.plist", n)
        ]
        if len(names) != 1:
            raise SystemExit(f"expected one Payload/*.app/Info.plist, found {names}")
        return plistlib.loads(z.read(names[0]))


def notes_text(path):
    """The release notes as plain text: the part after the first heading,
    without Markdown emphasis, links reduced to their text."""
    if not path or not os.path.exists(path):
        return ""
    lines = open(path, encoding="utf-8").read().splitlines()
    out, started = [], False
    for line in lines:
        if line.startswith("## "):
            if started and line.startswith("## Install"):
                break
            started = True
            if line.startswith("## New in this release"):
                continue
        if not started:
            continue
        line = re.sub(r"^#+\s*", "", line)
        line = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", line)
        line = line.replace("**", "").replace("`", "")
        line = re.sub(r"^- ", "• ", line)
        out.append(line)
    text = re.sub(r"\n{3,}", "\n\n", "\n".join(out)).strip()
    if len(text) > MAX_NOTES:
        text = text[: MAX_NOTES - 1].rsplit("\n", 1)[0] + "\n…"
    return text


def newest_first(versions):
    """By version number, then build number (a manual rebuild of an older
    tag must not become the latest)."""

    def key(v):
        nums = [int(x) for x in re.findall(r"\d+", str(v.get("version", "")))]
        try:
            b = int(v.get("buildVersion", 0))
        except ValueError:
            b = 0
        return (nums, b)

    return sorted(versions, key=key, reverse=True)


def build(ipa, tag, notes, previous, date):
    plist = info_plist(ipa)
    version = str(plist["CFBundleShortVersionString"])
    build_version = str(plist["CFBundleVersion"])
    bundle_id = str(plist["CFBundleIdentifier"])
    asset = f"better-betteruntis-{tag}-unsigned.ipa"
    if os.path.basename(ipa) != asset:
        raise SystemExit(f"IPA name {os.path.basename(ipa)} != {asset}")
    entry = {
        "version": version,
        "buildVersion": build_version,
        "marketingVersion": tag.lstrip("v"),
        "date": date,
        "localizedDescription": notes_text(notes) or f"Release {tag}.",
        "downloadURL": f"https://github.com/{REPO}/releases/download/{tag}/{asset}",
        "size": os.path.getsize(ipa),
    }
    if plist.get("MinimumOSVersion"):
        entry["minOSVersion"] = str(plist["MinimumOSVersion"])

    older = []
    if previous:
        for app in previous.get("apps", []):
            if app.get("bundleIdentifier") == bundle_id:
                older = [
                    v for v in app.get("versions", [])
                    if (v.get("version"), v.get("buildVersion")) != (version, build_version)
                ]
    privacy = {
        k: str(v) for k, v in sorted(plist.items())
        if k.endswith("UsageDescription")
    }
    return {
        "name": "BetterBetterUntis",
        "subtitle": "WebUntis timetable app",
        "description": "Releases of BetterBetterUntis for iPhone and iPad.",
        "iconURL": f"{RAW}/assets/icon/icon.png",
        "website": "https://better-betteruntis.eu",
        "tintColor": "#3F6FD8",
        "apps": [
            {
                "name": "BetterBetterUntis",
                "bundleIdentifier": bundle_id,
                "developerName": "Brandart1",
                "subtitle": "A fast, friendly WebUntis timetable app.",
                "localizedDescription": DESCRIPTION,
                "iconURL": f"{RAW}/assets/icon/icon.png",
                "tintColor": "#3F6FD8",
                "category": "utilities",
                "screenshots": [
                    {
                        "imageURL": f"{RAW}/docs/screenshots/{s}.png",
                        "width": 1080,
                        "height": 1920,
                    }
                    for s in SCREENSHOTS
                ],
                "versions": newest_first([entry] + older)[:MAX_VERSIONS],
                "appPermissions": {"entitlements": [], "privacy": privacy},
            }
        ],
        "news": [],
    }


def main(argv=None):
    p = argparse.ArgumentParser()
    p.add_argument("--ipa", required=True)
    p.add_argument("--tag", required=True)
    p.add_argument("--notes")
    p.add_argument("--previous", help="the last release's altstore.json (optional)")
    p.add_argument("--date", default=datetime.date.today().isoformat())
    p.add_argument("--out", required=True)
    a = p.parse_args(argv)
    if not re.fullmatch(r"v\d+\.\d+\.\d+(-beta(\.\d+)?)?", a.tag):
        raise SystemExit(f"not a beta or stable tag: {a.tag}")
    previous = None
    if a.previous and os.path.exists(a.previous):
        try:
            previous = json.load(open(a.previous, encoding="utf-8"))
        except ValueError:
            print("previous altstore.json unreadable, starting fresh", file=sys.stderr)
    source = build(a.ipa, a.tag, a.notes, previous, a.date)
    with open(a.out, "w", encoding="utf-8") as f:
        json.dump(source, f, ensure_ascii=False, indent=2)
        f.write("\n")
    v = source["apps"][0]["versions"]
    print(f"{a.out}: {v[0]['version']} ({v[0]['buildVersion']}), {len(v)} version(s)")


if __name__ == "__main__":
    main()
