#!/usr/bin/env python3
"""Export named App Store screenshot attachments from an xcresult export.

`xcrun xcresulttool export attachments` writes the image files and a
`manifest.json` to a folder. This script maps attachment names to stable
file names, validates every PNG against the App Store Connect pixel sizes for
the chosen device class, and copies only the valid screenshots to the output
folder.

Usage:
    python3 scripts/export-xcresult-screenshots.py --input build/raw --output build/exported --device iphone
    python3 scripts/export-xcresult-screenshots.py --input build/raw --output build/exported --device iphone-medium
"""

from __future__ import annotations

import argparse
import json
import re
import shutil
import struct
import sys
from pathlib import Path

ACCEPTED_SIZES = {
    "iphone": {(1320, 2868), (1290, 2796), (1260, 2736)},
    "iphone-medium": {(1206, 2622), (1179, 2556)},
    "ipad": {(2064, 2752), (2048, 2732)},
}
MIN_SCREENSHOTS = 10


def png_size(path: Path) -> tuple[int, int]:
    data = path.read_bytes()[:24]
    if len(data) < 24 or data[:8] != b"\x89PNG\r\n\x1a\n" or data[12:16] != b"IHDR":
        raise ValueError(f"{path.name} is not a PNG image")
    return struct.unpack(">II", data[16:24])


def normalize_name(raw: str) -> str:
    name = Path(raw.strip()).name
    if name.lower().endswith(".png"):
        name = name[:-4]
    name = re.sub(r"_\d+_[0-9A-Fa-f-]{36}$", "", name)
    name = re.sub(r"_\d+$", "", name)
    return name.strip()


def attachment_name(item: dict) -> str:
    for key in ("suggestedHumanReadableName", "humanReadableName", "name"):
        value = item.get(key)
        if isinstance(value, str) and value.strip():
            return normalize_name(value)
    return ""


def collect_attachments(manifest: object) -> list[dict]:
    groups: list[dict] = []
    if isinstance(manifest, list):
        groups = [group for group in manifest if isinstance(group, dict)]
    elif isinstance(manifest, dict):
        groups = [manifest]
    attachments: list[dict] = []
    for group in groups:
        items = group.get("attachments")
        if isinstance(items, list):
            attachments.extend(item for item in items if isinstance(item, dict))
    return attachments


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", type=Path, required=True, help="xcresulttool export attachments folder")
    parser.add_argument("--output", type=Path, required=True, help="folder for the renamed App Store PNGs")
    parser.add_argument("--device", choices=sorted(ACCEPTED_SIZES), required=True)
    args = parser.parse_args()

    manifest_path = args.input / "manifest.json"
    if not manifest_path.is_file():
        print(f"[FAIL] xcresult attachment manifest missing: {manifest_path}", file=sys.stderr)
        return 1
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    accepted = ACCEPTED_SIZES[args.device]
    seen: set[str] = set()
    exported: list[tuple[str, tuple[int, int]]] = []
    failures: list[str] = []

    args.output.mkdir(parents=True, exist_ok=True)
    for item in collect_attachments(manifest):
        name = attachment_name(item)
        file_name = item.get("exportedFileName") or item.get("filename")
        if not name or not isinstance(file_name, str):
            continue
        source = args.input / file_name
        if not source.is_file() or source.suffix.lower() not in {".png", ".jpg", ".jpeg"}:
            continue
        if name in seen:
            continue
        seen.add(name)
        if source.suffix.lower() != ".png":
            failures.append(f"{name}: expected a PNG screenshot, found {source.name}")
            continue
        try:
            size = png_size(source)
        except ValueError as error:
            failures.append(str(error))
            continue
        if size not in accepted:
            failures.append(f"{name}: {size[0]}x{size[1]} is not an accepted App Store size for {args.device}")
            continue
        destination = args.output / f"{name}.png"
        shutil.copy2(source, destination)
        exported.append((destination.name, size))

    for name, (width, height) in sorted(exported):
        print(f"[PASS] {name}: {width}x{height}")
    if failures:
        for failure in failures:
            print(f"[FAIL] {failure}", file=sys.stderr)
        return 1
    if len(exported) < MIN_SCREENSHOTS:
        print(f"[FAIL] expected at least {MIN_SCREENSHOTS} screenshots, exported {len(exported)}", file=sys.stderr)
        return 1
    print(f"Exported {len(exported)} App Store screenshots for {args.device}.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
