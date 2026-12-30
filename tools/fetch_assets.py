"""
Paraverse Asset Organizer & Optional Free CC0/CC-BY Pack Fetcher.

Maintains the runtime assets/ directory layout and downloads external raw CC0 packs
into the gitignored assets/packs/ staging directory (separate from normalized runtime
assets under assets/models/, assets/textures/, assets/audio/).
"""

from __future__ import annotations

import argparse
import io
import json
import sys
import urllib.request
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
PACKS = ASSETS / "packs"

RUNTIME_DIRECTORIES = [
    ASSETS / "models" / "ships",
    ASSETS / "models" / "stations",
    ASSETS / "models" / "environment",
    ASSETS / "textures" / "planets",
    ASSETS / "icons",
    ASSETS / "audio" / "sfx",
    ASSETS / "audio" / "bgm",
    ASSETS / "ui",
    ASSETS / "shaders",
]

CC0_PACKS = {
    "kenney_space_station": {
        "name": "Kenney Space Station Kit (CC0)",
        "url": "https://kenney.nl/media/pages/assets/space-station-kit/a69ef124f2-1677667794/kenney_space-station-kit.zip",
        "dest": PACKS / "kenney_space_station",
        "license": "CC0",
        "page": "https://kenney.nl/assets/space-station-kit",
    },
    "kenney_space_kit": {
        "name": "Kenney Space Kit (CC0)",
        "url": "https://kenney.nl/media/pages/assets/space-kit/3989167054-1677667891/kenney_space-kit.zip",
        "dest": PACKS / "kenney_space_kit",
        "license": "CC0",
        "page": "https://kenney.nl/assets/space-kit",
    },
    "kenney_scifi_sounds": {
        "name": "Kenney Sci-Fi Sounds (CC0)",
        "url": "https://kenney.nl/media/pages/assets/sci-fi-sounds/3a81e70d69-1677696114/kenney_sci-fi-sounds.zip",
        "dest": PACKS / "kenney_scifi_sounds",
        "license": "CC0",
        "page": "https://kenney.nl/assets/sci-fi-sounds",
    },
}


def ensure_layout() -> None:
    for d in RUNTIME_DIRECTORIES:
        d.mkdir(parents=True, exist_ok=True)
        keep = d / ".gitkeep"
        if not any(d.iterdir()):
            keep.write_text("", encoding="utf-8")


def download_pack(key: str, info: dict) -> dict:
    dest: Path = info["dest"]
    if dest.exists() and any(dest.iterdir()):
        return {"pack": key, "status": "already_present", "path": str(dest)}

    req = urllib.request.Request(
        info["url"],
        headers={"User-Agent": "ParaverseAssetFetcher/0.2 (+https://kenney.nl)"},
    )
    try:
        with urllib.request.urlopen(req, timeout=20) as resp:
            data = resp.read()
        dest.mkdir(parents=True, exist_ok=True)
        with zipfile.ZipFile(io.BytesIO(data)) as zf:
            zf.extractall(dest)
        return {"pack": key, "status": "downloaded", "bytes": len(data), "path": str(dest)}
    except Exception as exc:
        return {
            "pack": key,
            "status": "manual_download_needed",
            "page": info["page"],
            "error": str(exc),
        }


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Prepare Paraverse runtime asset folders and optionally fetch raw CC0 packs into assets/packs/."
    )
    parser.add_argument("--download", action="store_true", help="Attempt to download free CC0 Kenney packs.")
    args = parser.parse_args()

    ensure_layout()
    report = {"layout_ready": True, "packs_dir": str(PACKS), "packs": []}

    if args.download:
        PACKS.mkdir(parents=True, exist_ok=True)
        for key, info in CC0_PACKS.items():
            report["packs"].append(download_pack(key, info))

    print(json.dumps(report, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
