#!/usr/bin/env python3
"""Builds the app icons (Android + iOS) from assets/brand/nizom_mark.png.

Run from the repository root:  python tool/generate_brand_assets.py
Needs Pillow (pip install pillow). Re-run it whenever the mark changes.

What it writes:
  Android legacy icons       android/app/src/main/res/mipmap-*/ic_launcher.png
  Android adaptive (API 26+) mipmap-*/ic_launcher_foreground.png, mipmap-anydpi-v26/ic_launcher.xml,
                             values/ic_launcher_background.xml
  iOS                        ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png (opaque, no alpha)
"""
import json
import re
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
MARK = ROOT / "assets" / "brand" / "nizom_mark.png"
ANDROID_RES = ROOT / "android" / "app" / "src" / "main" / "res"
IOS_ICONS = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"

# Soft blue tile behind the mark (same family as the web `secondary` token), so the icon does not
# dissolve on a white home screen.
BACKGROUND = (234, 241, 255, 255)
BACKGROUND_HEX = "#EAF1FF"

# Share of the icon's side the mark may take.
LEGACY_MARK_SHARE = 0.74  # legacy square icon
IOS_MARK_SHARE = 0.72  # iOS rounds the corners itself
ADAPTIVE_MARK_SHARE = 0.56  # adaptive: the visible circle is 66/108 of the canvas, keep the mark inside

ANDROID_DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def load_mark() -> Image.Image:
    return Image.open(MARK).convert("RGBA")


def place_mark(size: int, share: float, background: tuple | None) -> Image.Image:
    """Square canvas of `size` px with the mark centred, on `background` (or transparent)."""
    canvas = Image.new("RGBA", (size, size), background or (0, 0, 0, 0))
    side = round(size * share)
    mark = load_mark().resize((side, side), Image.LANCZOS)
    offset = (size - side) // 2
    canvas.paste(mark, (offset, offset), mark)
    return canvas


def write_android() -> None:
    for density, scale in ANDROID_DENSITIES.items():
        folder = ANDROID_RES / f"mipmap-{density}"
        folder.mkdir(parents=True, exist_ok=True)
        place_mark(round(48 * scale), LEGACY_MARK_SHARE, BACKGROUND).save(folder / "ic_launcher.png", optimize=True)
        place_mark(round(108 * scale), ADAPTIVE_MARK_SHARE, None).save(
            folder / "ic_launcher_foreground.png", optimize=True
        )

    adaptive = ANDROID_RES / "mipmap-anydpi-v26"
    adaptive.mkdir(parents=True, exist_ok=True)
    (adaptive / "ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
        "</adaptive-icon>\n",
        encoding="utf-8",
    )
    (ANDROID_RES / "values" / "ic_launcher_background.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        "<resources>\n"
        f'    <color name="ic_launcher_background">{BACKGROUND_HEX}</color>\n'
        "</resources>\n",
        encoding="utf-8",
    )


def write_ios() -> None:
    pattern = re.compile(r"Icon-App-(\d+(?:\.\d+)?)x\1@(\d)x\.png")
    contents = json.loads((IOS_ICONS / "Contents.json").read_text(encoding="utf-8"))
    for entry in contents["images"]:
        match = pattern.fullmatch(entry["filename"])
        if not match:
            raise SystemExit(f"Unexpected icon file name: {entry['filename']}")
        pixels = round(float(match.group(1)) * int(match.group(2)))
        # The App Store rejects icons with an alpha channel, so flatten to RGB.
        place_mark(pixels, IOS_MARK_SHARE, BACKGROUND).convert("RGB").save(
            IOS_ICONS / entry["filename"], optimize=True
        )


if __name__ == "__main__":
    write_android()
    write_ios()
    print("Icons written.")
