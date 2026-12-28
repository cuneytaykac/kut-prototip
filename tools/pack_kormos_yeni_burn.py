"""Yeni baltalının alev noktaları: data/damga/burn_spots.tres'e sayfa başına satır ekler (varsa yeniler), öteki satırlara dokunmaz.
Ölçü pack_burn_spots.py ile aynı; boylar yeni figüre göre büyütülür (ayakta 345 piksel, eskisi 328). Resimleri yalnız okur.
pack_burn_spots.py sonunda bunu da çağırır; yeni baltalının sayfaları yeniden paketlenince bu yeniden çalıştırılır.

Kullanım: python tools/pack_kormos_yeni_burn.py [denetim.png]
"""
import re
import sys
from pathlib import Path

from PIL import Image, ImageDraw

import pack_burn_spots as spots

ROOT = Path(__file__).resolve().parents[1]
TALLER = 345 / 328
FOOT = (294, 457)                            # hücrede kök: scenes/kormos_yeni.tscn, offset'in tersi
CELL = (606, 459)
SHEETS = {                                   # sayfa: (sütun, satır); ölüm sayfası yok: ölü yanmaz, alev son yerinde söner
    "stance": (1, 1), "walk": (8, 5), "run": (6, 4), "attack": (8, 5), "hurt": (6, 3), "reel": (7, 4), "guard": (6, 4), "notice": (9, 1),
}


def main(preview=None):
    wanted = [(share, round(height * TALLER), size, mane) for share, height, size, mane in spots.ENEMIES["kormos"]]
    text = spots.OUT.read_text(encoding="utf8")
    tiles = []
    for name, (columns, lines) in SHEETS.items():
        key = f"res://assets/character/kormos_yeni/{name}.png"
        sheet = Image.open(ROOT / key[6:]).convert("RGBA")
        assert (sheet.width, sheet.height) == (CELL[0] * columns, CELL[1] * lines), (name, sheet.size)
        cells = []
        for index in range(columns * lines):
            x0, y0 = index % columns * CELL[0], index // columns * CELL[1]
            cells.append(sheet.crop((x0, y0, x0 + CELL[0], y0 + CELL[1])))
        choices = [spots.candidates(cell, FOOT[1], wanted) for cell in cells]
        paths = [spots.steady_path([choice[k] for choice in choices]) for k in range(len(wanted))]
        points = []
        for index, cell in enumerate(cells):
            found = [path[index] for path in paths]
            points += [(x - FOOT[0], y - FOOT[1]) if (x, y) != (0, 0) else (0, 0) for x, y in found]
            if preview:
                tile = Image.new("RGBA", cell.size, (41, 46, 61, 255))
                tile.alpha_composite(cell)
                pen = ImageDraw.Draw(tile)
                for k, (x, y) in enumerate(found):
                    if (x, y) != (0, 0):
                        pen.ellipse((x - 9, y - 9, x + 9, y + 9), fill=(255, 120, 20) if wanted[k][3] else (90, 220, 255))
                pen.text((6, 6), f"{name} {index}", fill=(255, 255, 255))
                tiles.append(tile.convert("RGB").resize((202, 153)))
        rows = {
            "sheets": f'"{key}": PackedVector2Array({", ".join(str(v) for p in points for v in p)})',
            "sizes": f'"{key}": PackedFloat32Array({", ".join(str(spot[2]) for spot in wanted)})',
            "mane": f'"{key}": PackedInt32Array({", ".join(str(int(spot[3])) for spot in wanted)})',
        }
        for block_name, row in rows.items():
            block = re.search(rf"^{block_name} = \{{\n(.*?)\n\}}", text, re.S | re.M)
            kept = [line for line in block[1].split(",\n") if not line.startswith(f'"{key}"')]
            text = text[:block.start(1)] + ",\n".join(kept + [row]) + text[block.end(1):]
        print(name, columns * lines, "kare, boş nokta", sum(1 for p in points if p == (0, 0)))
    spots.OUT.write_text(text, encoding="utf8", newline="\n")
    if preview:
        across = 10
        page = Image.new("RGB", (202 * across, 153 * ((len(tiles) + across - 1) // across)))
        for q, tile in enumerate(tiles):
            page.paste(tile, (q % across * 202, q // across * 153))
        page.save(preview)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else None)
