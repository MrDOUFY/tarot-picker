#!/usr/bin/env python3
"""Copy card scans into the asset catalog.

Usage:
    python3 scripts/import_card_images.py /path/to/my/scans

Every file in the folder whose name (without extension) is a card id from
TarotPicker/Resources/cards.json -- e.g. major_00_fool.jpg, cups_02.png -- is
copied into TarotPicker/Assets.xcassets/Cards/<id>.imageset/ and registered in
that image set's Contents.json, replacing any previous image. Files that don't
match a card id are listed and skipped.
"""
import json
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CARDS_JSON = ROOT / "TarotPicker" / "Resources" / "cards.json"
CARDS_ASSETS = ROOT / "TarotPicker" / "Assets.xcassets" / "Cards"
EXTENSIONS = {".png", ".jpg", ".jpeg", ".heic"}


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__)
        return 1
    source = Path(sys.argv[1]).expanduser()
    if not source.is_dir():
        print(f"Not a folder: {source}")
        return 1

    ids = {card["id"] for card in json.loads(CARDS_JSON.read_text())}
    imported, skipped = [], []

    for path in sorted(source.iterdir()):
        if path.suffix.lower() not in EXTENSIONS:
            continue
        card_id = path.stem
        if card_id not in ids:
            skipped.append(path.name)
            continue
        imageset = CARDS_ASSETS / f"{card_id}.imageset"
        imageset.mkdir(exist_ok=True)
        for old in imageset.iterdir():
            if old.name != "Contents.json":
                old.unlink()
        filename = f"{card_id}{path.suffix.lower()}"
        shutil.copy2(path, imageset / filename)
        contents = {
            "images": [{"idiom": "universal", "filename": filename}],
            "info": {"author": "xcode", "version": 1},
        }
        (imageset / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")
        imported.append(card_id)

    missing = sorted(ids - set(imported) - {
        p.name.removesuffix(".imageset")
        for p in CARDS_ASSETS.glob("*.imageset")
        if any(f.name != "Contents.json" for f in p.iterdir())
    })
    print(f"Imported {len(imported)} image(s).")
    if skipped:
        print("Skipped (name is not a card id): " + ", ".join(skipped))
    if missing:
        print(f"{len(missing)} card(s) still without art: " + ", ".join(missing))
    return 0


if __name__ == "__main__":
    sys.exit(main())
