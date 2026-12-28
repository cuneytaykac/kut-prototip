"""Tutuşan düşmanın alevleri nereye oturacak: her karede sırtın ve arka bacağın gövde çizgisini ölçer.
Alev gövdeyle birlikte eğilir, havada kalmaz; yüze ve silaha konmaz. Resimlere dokunmaz, yalnız okur.
Düşmanın sayfası değişince ya da resimli yeni düşman gelince yeniden çalıştırılır (yeni sahne ENEMIES'e yazılır).

Kullanım: python tools/pack_burn_spots.py [denetim.png]
Çıktı:    data/damga/burn_spots.tres (ölçü: kaynak pikseli, sprite'ın kendi düzleminde)
"""
import re
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "data/damga/burn_spots.tres"
SOLID = 128
STEADY = 3.0         # kareden kareye oynamanın bedeli: büyüdükçe alev gövdede yerinde durur
THICK = 44           # bu kadar kalın olmayan yer (balta sapı, kuyruk) gövde sayılmaz

# Resimler sola bakar, arka sağdadır. Nokta: (sütun: 0 gövdenin ortası, 1 arkası, -1 önü; aramanın başladığı yükseklik, piksel;
# alevin boyu: 1 tam; yelede mi: gövdenin arkasından kesintisiz yükselen kütlenin taban çizgisi. Ötekiler gövdenin önünde küçük alev)
ENEMIES = {
    "kormos": [(1.0, 290, 0.85, True), (0.6, 290, 1.1, True), (0.15, 290, 1.0, True), (-0.3, 290, 0.75, True), (0.55, 136, 0.55, False), (0.7, 96, 0.7, False), (-0.45, 104, 0.55, False)],
    "boar": [(1.0, 300, 0.75, True), (0.8, 300, 0.9, True), (0.55, 300, 1.0, True), (0.3, 300, 1.0, True), (0.05, 300, 0.9, True), (-0.3, 300, 0.75, True),
             (0.8, 300, 0.5, False), (0.42, 300, 0.5, False), (0.7, 100, 0.75, False)],
}


def read_bodies(scene):
    text = (ROOT / f"scenes/{scene}.tscn").read_text(encoding="utf8")
    paths = {ident: path for path, ident in re.findall(r'path="res://([^"]+\.png)" id="([^"]+)"', text)}
    for block in re.findall(r'\[node name="Body" type="Sprite2D"[^\]]*\]\n(.*?)\n\n', text, re.S):
        value = dict(re.findall(r"^(\w+) = (.*)$", block, re.M))
        texture = paths[re.search(r'"([^"]+)"', value["texture"])[1]]
        offset = [int(v) for v in re.search(r"\(([^)]*)\)", value["offset"])[1].split(",")]
        yield texture, offset, int(value["hframes"]), int(value["vframes"])


def candidates(cell, foot, wanted):
    """Karede her alev için aday noktalar: [(x, y, isteğe uzaklık)]"""
    alpha = cell.getchannel("A").load()
    wide, high = cell.size

    def top(x, start):
        """start'tan aşağı ilk kalın gövde pikseli"""
        for y in range(max(start, 0), min(foot, high) - THICK):
            if all(alpha[x, y + step] >= SOLID for step in range(0, THICK, 4)):
                return y
        return None

    tall = max(height for _, height, _, _ in wanted)
    mass = [x for x in range(0, wide, 4) if top(x, foot - tall) is not None]
    if not mass:
        return [[] for _ in wanted]
    middle = sum(mass) / len(mass)
    found = []
    for share, height, _, _ in wanted:
        edge = mass[int(len(mass) * (0.97 if share >= 0 else 0.12))]
        wish = middle + abs(share) * (edge - middle)
        tops = [(x, top(x, foot - height)) for x in range(0, wide, 4)]
        # Sütunda gövde çok aşağıdaysa (kol kalkmış) ortaya doğru kayar: alev sırttan bacağa düşmez
        found.append([(x, y, y + 1.5 * abs(x - wish)) for x, y in tops if y is not None])
    return found


def steady_path(frames):
    """Bir alevin bütün karelerdeki yolu: isteğe yakın kalırken kareden kareye en az oynayan"""
    path = [(0, 0)] * len(frames)
    filled = [i for i, spots in enumerate(frames) if spots]
    total = [cost for _, _, cost in frames[filled[0]]]
    back = []
    for before, now in zip(filled, filled[1:]):
        costs, links = [], []
        for x, y, cost in frames[now]:
            reach = [total[i] + STEADY * ((x - px) ** 2 + (y - py) ** 2) ** 0.5 for i, (px, py, _) in enumerate(frames[before])]
            best = min(range(len(reach)), key=reach.__getitem__)
            costs.append(reach[best] + cost)
            links.append(best)
        total = costs
        back.append(links)
    pick = min(range(len(total)), key=total.__getitem__)
    for step in range(len(filled) - 1, -1, -1):
        path[filled[step]] = frames[filled[step]][pick][:2]
        if step:
            pick = back[step - 1][pick]
    return path


def main():
    rows, sizes, behind, tiles = [], [], [], []
    for scene, wanted in ENEMIES.items():
        for texture, (left, up), columns, lines in read_bodies(scene):
            sheet = Image.open(ROOT / texture).convert("RGBA")
            wide, high = sheet.width // columns, sheet.height // lines
            cells = []
            for index in range(columns * lines):
                x0, y0 = index % columns * wide, index // columns * high
                cells.append(sheet.crop((x0, y0, x0 + wide, y0 + high)))
            choices = [candidates(cell, -up, wanted) for cell in cells]
            paths = [steady_path([choice[k] for choice in choices]) for k in range(len(wanted))]
            points = []
            for index, cell in enumerate(cells):
                found = [path[index] for path in paths]
                points += [(x + left, y + up) if (x, y) != (0, 0) else (0, 0) for x, y in found]
                tile = Image.new("RGBA", cell.size, (41, 46, 61, 255))
                tile.alpha_composite(cell)
                pen = ImageDraw.Draw(tile)
                for x, y in found:
                    pen.ellipse((x - 9, y - 9, x + 9, y + 9), fill=(255, 120, 20))
                tiles.append(tile.convert("RGB").resize((240, 240 * high // wide)))
            rows.append(f'"res://{texture}": PackedVector2Array({", ".join(f"{v}" for p in points for v in p)})')
            sizes.append(f'"res://{texture}": PackedFloat32Array({", ".join(str(spot[2]) for spot in wanted)})')
            behind.append(f'"res://{texture}": PackedInt32Array({", ".join(str(int(spot[3])) for spot in wanted)})')
            print(texture, columns * lines, "kare, boş nokta", points.count((0, 0)))
    counts = ", ".join(str(len(w)) for w in ENEMIES.values())
    OUT.write_text(f'''[gd_resource type="Resource" script_class="BurnSpots" format=3]

[ext_resource type="Script" path="res://scripts/damga/burn_spots.gd" id="1_spots"]

[resource]
script = ExtResource("1_spots")
sheets = {{
{",\n".join(rows)}
}}
sizes = {{
{",\n".join(sizes)}
}}
mane = {{
{",\n".join(behind)}
}}
''', encoding="utf8", newline="\n")
    print("kare başına nokta", counts)
    import pack_guard_burn                   # savunma pozu katman katman, sahnede tek sayfalık "Body" değil: satırını o ekler
    pack_guard_burn.main()
    import pack_kormos_yeni_burn             # yeni baltalının sayfaları: kendi satırlarını ekler
    pack_kormos_yeni_burn.main()
    if len(sys.argv) > 1:
        step = max(t.height for t in tiles)
        page = Image.new("RGB", (240 * 12, step * ((len(tiles) + 11) // 12)))
        for q, tile in enumerate(tiles):
            page.paste(tile, (q % 12 * 240, q // 12 * step))
        page.save(sys.argv[1])


if __name__ == "__main__":
    main()
