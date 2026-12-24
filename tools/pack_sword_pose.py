"""Kılıcın her karedeki yerini çırağın katman resimlerinden ölçer: Damga işareti ve kından dökülen ateş buna tutunur.
Resimlere dokunmaz, yalnız okur. Katmanlar yeniden paketlenince yeniden çalıştırılır.

Kullanım: python tools/pack_sword_pose.py
Çıktı:    data/damga/sword_pose.tres (ölçü: kaynak pikseli, ayak noktasına göre)
"""
import math
import re
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
BASE = ROOT / "assets/character/player_demirci"
OUT = ROOT / "data/damga/sword_pose.tres"
SOLID = 128          # bundan saydam piksel sayılmaz
MIN_PIXELS = 24      # daha azı görünüyorsa ölçülmez


def read_skin(layer):
    text = (BASE / f"base/{layer}.tres").read_text(encoding="utf8")
    paths = {ident: path for path, ident in re.findall(r'path="res://([^"]+\.png)" id="([^"]+)"', text)}
    sheets = {}
    for clip, texture, columns, cell in re.findall(
            r'clip_name = &"(\w+)"\ntexture = ExtResource\("([^"]+)"\)\ncolumns = (\d+)\ncell = Rect2i\(([^)]+)\)', text):
        sheets[clip] = (Image.open(ROOT / paths[texture]).convert("RGBA"), int(columns), [int(v) for v in cell.split(",")])
    return sheets


def pixels(sheet, index):
    image, columns, (left, top, wide, high) = sheet
    x0, y0 = index % columns * wide, index // columns * high
    alpha = image.crop((x0, y0, x0 + wide, y0 + high)).getchannel("A").load()
    return [(left + x + 0.5, top + y + 0.5) for y in range(high) for x in range(wide) if alpha[x, y] >= SOLID]


def ends(points):
    """Uzun eksenin iki ucu"""
    n = len(points)
    mx, my = sum(p[0] for p in points) / n, sum(p[1] for p in points) / n
    xx = sum((p[0] - mx) ** 2 for p in points)
    yy = sum((p[1] - my) ** 2 for p in points)
    xy = sum((p[0] - mx) * (p[1] - my) for p in points)
    angle = 0.5 * math.atan2(2 * xy, xx - yy)
    dx, dy = math.cos(angle), math.sin(angle)
    along = [(p[0] - mx) * dx + (p[1] - my) * dy for p in points]
    return (mx + dx * min(along), my + dy * min(along)), (mx + dx * max(along), my + dy * max(along))


def middle(points):
    return sum(p[0] for p in points) / len(points), sum(p[1] for p in points) / len(points)


def distance(a, b):
    return math.hypot(a[0] - b[0], a[1] - b[1])


def main():
    blade, hilt, scabbard = read_skin("blade"), read_skin("sword"), read_skin("scabbard")
    drawn, sheathed = {}, {}
    for path in sorted((BASE / "clips").glob("*.tres")):
        clip = path.stem
        text = path.read_text(encoding="utf8")
        count = len(re.search(r"frame_ms = PackedInt32Array\(([^)]*)", text)[1].split(","))
        cells = re.search(r"frame_cells = PackedInt32Array\(([^)]*)", text)
        if cells:
            count = max(int(v) for v in cells[1].split(",")) + 1
        blades, hilts = [], []
        for cell in range(count):
            grip = pixels(hilt[clip], cell) if clip in hilt else []
            steel = pixels(blade[clip], cell) if clip in blade else []
            pose = [(0.0, 0.0)] * 2
            if len(steel) >= MIN_PIXELS:
                pose = list(ends(steel))
                if grip:
                    pose.sort(key=lambda end: distance(end, middle(grip)))
                elif blades and blades[-1] != (0.0, 0.0):   # kabza görünmüyor: önceki karenin yönü
                    pose.sort(key=lambda end: distance(end, blades[-2]))
            blades += pose
            pose = [(0.0, 0.0)] * 2
            if len(steel) < MIN_PIXELS and len(grip) >= MIN_PIXELS:
                pose = sorted(ends(grip))                   # kında: iç uç (kının ağzı) solda, topuz sağda
                sheath = pixels(scabbard[clip], cell) if clip.startswith("wall_") and clip in scabbard else []
                if sheath:                                  # duvarda kabzanın yalnız topuzu görünür, dik durur: ağız, kına yakın uç
                    pose.sort(key=lambda end: distance(end, middle(sheath)))
            hilts += pose
        if any(p != (0.0, 0.0) for p in blades):
            drawn[clip] = blades
        if any(p != (0.0, 0.0) for p in hilts):
            sheathed[clip] = hilts
    tip, mouth = sorted(ends(pixels(scabbard["dash"], 0)))

    def table(poses):
        rows = [f'&"{clip}": PackedVector2Array({", ".join(f"{v:.1f}" for p in points for v in p)})' for clip, points in poses.items()]
        return "{\n" + ",\n".join(rows) + "\n}"

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(f'''[gd_resource type="Resource" script_class="SwordPose" format=3]

[ext_resource type="Script" path="res://scripts/damga/sword_pose.gd" id="1_pose"]

[resource]
script = ExtResource("1_pose")
blade = {table(drawn)}
hilt = {table(sheathed)}
dash_tip = Vector2({tip[0]:.1f}, {tip[1]:.1f})
dash_mouth = Vector2({mouth[0]:.1f}, {mouth[1]:.1f})
''', encoding="utf8", newline="\n")
    for clip in sorted(set(drawn) | set(sheathed)):
        size = [round(distance(drawn[clip][i], drawn[clip][i + 1])) for i in range(0, len(drawn.get(clip, [])), 2)]
        print(f"{clip}: namlu {size}, kında {len(sheathed.get(clip, [])) // 2}")
    print("kın", tip, mouth)


if __name__ == "__main__":
    main()
