"""Savunan Körmös'ün savunma pozu için alev noktaları: data/damga/burn_spots.tres'e tek satır ekler (varsa yeniler).
Poz katman katmandır (assets/character/kormos/guard); gövde çizgisi body + cloth + iron + head üst üste konarak ölçülür,
noktalar gövde katmanının (body.png) adına yazılır. Ölçü pack_burn_spots.py ile aynı; o çalışınca bunu da çağırır.

Kullanım: python tools/pack_guard_burn.py [denetim.png]
"""
import re
import sys
from pathlib import Path

from PIL import Image, ImageDraw

import pack_burn_spots as spots

ROOT = Path(__file__).resolve().parents[1]
POSE = ROOT / "assets/character/kormos/guard"
KEY = "res://assets/character/kormos/guard/body.png"
MASS = ["body", "cloth", "iron", "head"]     # silah ve eller gövde sayılmaz
FOOT = (266, 371)                            # kök: scenes/kormos_guard_pose.tscn, offset'in tersi


def main(preview=None):
    wanted = spots.ENEMIES["kormos"]
    cell = Image.new("RGBA", Image.open(POSE / "body.png").size)
    for layer in MASS:
        cell.alpha_composite(Image.open(POSE / f"{layer}.png").convert("RGBA"))
    found = [spots.steady_path([choice])[0] for choice in spots.candidates(cell, FOOT[1], wanted)]
    points = [(x - FOOT[0], y - FOOT[1]) for x, y in found]
    rows = {
        "sheets": f'"{KEY}": PackedVector2Array({", ".join(str(v) for p in points for v in p)})',
        "sizes": f'"{KEY}": PackedFloat32Array({", ".join(str(spot[2]) for spot in wanted)})',
        "mane": f'"{KEY}": PackedInt32Array({", ".join(str(int(spot[3])) for spot in wanted)})',
    }
    text = spots.OUT.read_text(encoding="utf8")
    for name, row in rows.items():
        block = re.search(rf"^{name} = \{{\n(.*?)\n\}}", text, re.S | re.M)
        kept = [line for line in block[1].split(",\n") if not line.startswith(f'"{KEY}"')]
        text = text[:block.start(1)] + ",\n".join(kept + [row]) + text[block.end(1):]
    spots.OUT.write_text(text, encoding="utf8", newline="\n")
    print("savunma pozu", len(points), "nokta:", points)
    if preview:
        tile = Image.new("RGBA", cell.size, (41, 46, 61, 255))
        tile.alpha_composite(cell)
        for layer in ["weapon", "hands"]:
            tile.alpha_composite(Image.open(POSE / f"{layer}.png").convert("RGBA"))
        pen = ImageDraw.Draw(tile)
        for x, y in found:
            pen.ellipse((x - 9, y - 9, x + 9, y + 9), fill=(255, 120, 20))
        tile.convert("RGB").save(preview)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else None)
