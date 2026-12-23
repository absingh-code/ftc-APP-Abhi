#!/usr/bin/env python3
"""Rasterize the minimal HubMark geometry into the opaque 1024x1024 app icon PNG.

The polygons mirror `HubMark` in Core/DesignSystem/DS.swift. The icon is a
deep obsidian field with a whisper-soft titanium sheen and a small alabaster
mark in the center, so the brand stays minimal and crisp at every size. No
third-party imaging library is needed on any host.

Usage:
    python3 scripts/make-app-icon.py
    python3 scripts/make-app-icon.py --ascii
"""

from __future__ import annotations

import argparse
import math
import struct
import zlib
from pathlib import Path

SIZE = 1024
SUPERSAMPLE = 4
MARK_SCALE = 0.46   # mark box relative to the icon edge
MARK_INSET = (1.0 - MARK_SCALE) / 2.0

# Obsidian field with a soft titanium sheen that fades to near black at the edges.
SHEEN_CENTER = (20, 21, 27)
SHEEN_EDGE = (6, 6, 9)
MARK_COLOR = (243, 243, 246)

# 64-unit mark box: two slim chamfered monoliths joined by a rising beam.
POLYGONS = [
    [(14, 15), (20, 9), (20, 55), (14, 55)],
    [(44, 9), (50, 9), (50, 49), (44, 55)],
    [(20, 38), (44, 23), (44, 29), (20, 44)],
]


def scaled_polygons(canvas: int, supersample: int) -> list[list[tuple[float, float]]]:
    scale = canvas * MARK_SCALE / 64.0 * supersample
    offset = canvas * MARK_INSET * supersample
    return [[(offset + x * scale, offset + y * scale) for x, y in polygon] for polygon in POLYGONS]


def fill_mask(canvas: int, supersample: int) -> bytearray:
    side = canvas * supersample
    mask = bytearray(side * side)
    for polygon in scaled_polygons(canvas, supersample):
        ys = [y for _, y in polygon]
        y_start = max(0, int(min(ys)))
        y_end = min(side - 1, int(max(ys)) + 1)
        edges = list(zip(polygon, polygon[1:] + polygon[:1]))
        for y in range(y_start, y_end + 1):
            scan = y + 0.5
            crossings = []
            for (x1, y1), (x2, y2) in edges:
                if (y1 <= scan < y2) or (y2 <= scan < y1):
                    crossings.append(x1 + (scan - y1) * (x2 - x1) / (y2 - y1))
            crossings.sort()
            row = y * side
            for index in range(0, len(crossings) - 1, 2):
                left = max(0, int(crossings[index] + 0.5))
                right = min(side, int(crossings[index + 1] + 0.5))
                if right > left:
                    mask[row + left:row + right] = b"\x01" * (right - left)
    return mask


def background_rows() -> list[list[tuple[int, int, int]]]:
    """Per-row background field: a soft top-centered titanium sheen."""
    rows: list[list[tuple[int, int, int]]] = []
    for y in range(SIZE):
        v = (y + 0.5) / SIZE - 0.42
        row: list[tuple[int, int, int]] = []
        for x in range(SIZE):
            u = (x + 0.5) / SIZE - 0.5
            t = min(1.0, math.sqrt(u * u + v * v) / 0.78)
            t = t * t * (3 - 2 * t)
            row.append(tuple(
                round(SHEEN_CENTER[channel] + (SHEEN_EDGE[channel] - SHEEN_CENTER[channel]) * t)
                for channel in range(3)
            ))
        rows.append(row)
    return rows


def render() -> bytes:
    side = SIZE * SUPERSAMPLE
    mask = fill_mask(SIZE, SUPERSAMPLE)
    blocks = SIZE * SIZE
    coverage = bytearray(blocks)
    for y in range(SIZE):
        out_row = y * SIZE
        for sample in range(SUPERSAMPLE):
            row_start = (y * SUPERSAMPLE + sample) * side
            for x in range(SIZE):
                start = row_start + x * SUPERSAMPLE
                coverage[out_row + x] += mask[start:start + SUPERSAMPLE].count(1)
    background = background_rows()
    raw = bytearray()
    full = SUPERSAMPLE * SUPERSAMPLE
    for y in range(SIZE):
        raw.append(0)
        for x in range(SIZE):
            count = coverage[y * SIZE + x]
            base = background[y][x]
            if count:
                for channel in range(3):
                    raw.append(base[channel] + (MARK_COLOR[channel] - base[channel]) * count // full)
            else:
                raw.extend(base)
    return bytes(raw)


def png_chunk(tag: bytes, data: bytes) -> bytes:
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)


def encode_png(raw: bytes) -> bytes:
    header = struct.pack(">IIBBBBB", SIZE, SIZE, 8, 2, 0, 0, 0)
    return (b"\x89PNG\r\n\x1a\n"
            + png_chunk(b"IHDR", header)
            + png_chunk(b"IDAT", zlib.compress(raw, 9))
            + png_chunk(b"IEND", b""))


def ascii_preview(width: int = 40) -> str:
    height = width // 2
    lines = []
    for row in range(height):
        line = []
        for column in range(width):
            x = (column + 0.5) / width * 64
            y = (row + 0.5) / height * 64
            inside = False
            for polygon in POLYGONS:
                for (x1, y1), (x2, y2) in zip(polygon, polygon[1:] + polygon[:1]):
                    if (y1 > y) != (y2 > y) and x < (x2 - x1) * (y - y1) / (y2 - y1) + x1:
                        inside = not inside
            line.append("#" if inside else " ")
        lines.append("".join(line))
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ascii", action="store_true", help="print a terminal preview and do not write files")
    args = parser.parse_args()
    if args.ascii:
        print(ascii_preview())
        return 0
    root = Path(__file__).resolve().parents[1]
    png = encode_png(render())
    target = root / "Resources/Assets.xcassets/AppIcon.appiconset/ftc-team-hub-app-icon.png"
    target.write_bytes(png)
    print(f"Wrote {target.relative_to(root)} ({len(png)} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
