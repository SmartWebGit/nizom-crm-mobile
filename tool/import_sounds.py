#!/usr/bin/env python3
"""Imports the interface sounds into assets/sounds/ from UI SFX (https://uisfx.com), feel "Zen".

Run from the repository root:  python tool/import_sounds.py
Needs only Python. Re-run it when PACK_VERSION, FEEL or a cue below changes.

What it writes:
  assets/sounds/<cue>.mp3        the sound as UI SFX ships it (mono, 44.1 kHz), not re-encoded
  assets/sounds/LICENSE-uisfx.txt the audio license (CC0, credit is not required)

What it prints: the volume of each cue for `_Cue` in lib/core/theme/app_sounds.dart. UI SFX ships
every file at the same peak and keeps the balance of a feel in the manifest (`defaultVolume`: a
quiet step, a fuller success), so the app plays each cue at its share of the loudest one here.

The team chose UI SFX, feel "Zen" (paper folds, soft brush, warm wood, quiet chimes). The files come
from the npm package `uisfx` of a pinned version, so a re-run gives the same bytes. Where each cue
plays: DESIGN.md, "Движение, вибро и звук"; the code is lib/core/theme/app_sounds.dart.
"""
import io
import json
import tarfile
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "sounds"

PACK_VERSION = "0.4.0"
PACK_URL = f"https://registry.npmjs.org/uisfx/-/uisfx-{PACK_VERSION}.tgz"
FEEL = "zen"

# The cues the app plays (the names of UI SFX). Adding one: a name here and a method in AppSounds.
CUES = (
    # Important: the result of an action, the network, signing in and out.
    "success",
    "error",
    "warning",
    "info",
    "connect",
    "disconnect",
    "unlock",
    "lock",
    # The rest: windows, choices, switches, attendance, steps, retry.
    "open",
    "close",
    "select",
    "deselect",
    "toggle-on",
    "toggle-off",
    "swipe",
    "check",
    "progress-step",
    "retry",
)


def download_pack() -> tarfile.TarFile:
    with urllib.request.urlopen(PACK_URL, timeout=60) as response:
        return tarfile.open(fileobj=io.BytesIO(response.read()), mode="r:gz")


def read(pack: tarfile.TarFile, path: str) -> bytes:
    member = pack.extractfile(f"package/{path}")
    if member is None:
        raise SystemExit(f"{path} is not in uisfx {PACK_VERSION}")
    return member.read()


def volumes(pack: tarfile.TarFile) -> dict[str, float]:
    """The manifest's default volume of each cue, as a share of the loudest of CUES."""
    manifest = json.loads(read(pack, "manifest.json"))
    default = {
        asset["cue"]: asset["defaultVolume"]
        for asset in manifest["assets"]
        if asset["pack"] == FEEL and asset["cue"] in CUES
    }
    loudest = max(default.values())
    return {cue: round(default[cue] / loudest, 2) for cue in CUES}


def main() -> None:
    pack = download_pack()
    OUT.mkdir(parents=True, exist_ok=True)
    for cue in CUES:
        data = read(pack, f"sounds/{FEEL}/{cue}.mp3")
        (OUT / f"{cue}.mp3").write_bytes(data)
        print(f"{cue:13s} <- {FEEL}/{cue}.mp3  {len(data)} bytes")
    (OUT / "LICENSE-uisfx.txt").write_bytes(read(pack, "LICENSE-AUDIO"))
    print("\nVolumes for _Cue (lib/core/theme/app_sounds.dart):")
    for cue, volume in volumes(pack).items():
        print(f"  {cue:13s} {volume}")


if __name__ == "__main__":
    main()
