"""Yeni Okçu'nun (kare_otomatik ve nisan.py çıktıları) oyun sayfalarını ve klip verisini yazar.

Kaynak: art_src/enemies/kul_bozkiri/okcu_yeni/ (hazirla.py ve nisan.py). Çıktı: assets/character/okcu_yeni/*.png,
data/enemies/okcu_yeni_*.tres. Eski Okçu'nun dosyalarına dokunmaz.
Bütün sayfalar AYNI hücre boyunda ve AYNI ayak hizasında: karelerin arasında zıplama olmasın.
Çalıştırma (proje kökünden): python -W ignore tools/pack_okcu_yeni.py
"""
import glob
import json
import math
import os
import sys

from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
KUL = os.path.join(ROOT, "art_src", "enemies", "kul_bozkiri", "okcu_yeni")
sys.path.insert(0, KUL)
import nisan  # noqa: E402

OUT = os.path.join(ROOT, "assets", "character", "okcu_yeni")
DATA = os.path.join(ROOT, "data", "enemies")
FEET = (300, 430)                    # tuvalde ayak hizası (hazirla.py KOK)
TUVAL = (640, 460)
SCALE = 0.125                        # Figure ölçeği (eski Okçu ile aynı): 340 tuval pikseli = 42,5 birim boy; kamera 4× ile ekranda 170 px
PATROL_SPEED = 28.0                  # data/enemies/okcu_yeni_awareness.tres patrol_speed: onaylanan yürüyüş
CHASE_SPEED = 60.0                   # kovalama: ArcherStats.walk_speed
WALK_LOOP = 0.947                    # yürüyüş döngüsü (tarif)
RUN_LOOP = 1.01                      # koşu döngüsü (tarif)
ANGLES = nisan.ANGLES                # -60 … +60, 10'ar
with open(os.path.join(KUL, "kare_otomatik", "klipler.json"), encoding="utf8") as f:
    KIRIS = json.load(f)["atis"]["kiris"]           # atış karelerinin kiriş noktaları (hazirla.py)
COVER = list(range(5, 14))           # nişanın kapsadığı atış kareleri (ham 6–14)
ATIS_MS = [60, 40, 60, 60, 60, 60, 60, 60, 50, 50, 50, 50, 50, 90, 60] + [30] * 6 + [25] * 5 + [20, 25]   # germe 800, bırakış 60, toparlanma 350
VUR_MS = [30, 90, 50, 50, 40, 40]
SAK_MS = [180] * 8


def frames(folder: str) -> list:
    names = sorted(glob.glob(os.path.join(KUL, "kare_otomatik", folder, "*.png")))
    return [Image.open(n).convert("RGBA") for n in names]


def cover_frames() -> list:
    """Nişanın kapsadığı karelerin 13 açıdaki hâli: [açı][kare]"""
    atis = sorted(glob.glob(os.path.join(KUL, "kare_otomatik", "atis_kirissiz", "*.png")))
    out = []
    for A in ANGLES:
        row = []
        for i in COVER:
            kare = max(i, COVER[2])                 # ilk iki karede ok aşağı eğik, kalıplara oturmaz: ilk düz oklu kare
            layers = nisan.parts(atis[kare], KIRIS[kare])
            row.append(nisan.tuval(nisan.pose(layers, A)))
        out.append(row)
    return out


def bounds(images: list) -> tuple:
    x0 = y0 = 10 ** 9
    x1 = y1 = -10 ** 9
    for im in images:
        b = im.getchannel("A").getbbox()
        if b:
            x0, y0 = min(x0, b[0]), min(y0, b[1])
            x1, y1 = max(x1, b[2]), max(y1, b[3])
    return x0, y0, x1, y1


def sheet(name: str, images: list, columns: int, cell: tuple, origin: tuple) -> None:
    rows = -(-len(images) // columns)
    w, h = cell
    img = Image.new("RGBA", (w * columns, h * rows))
    for i, im in enumerate(images):
        img.paste(im.crop((origin[0], origin[1], origin[0] + w, origin[1] + h)), ((i % columns) * w, (i // columns) * h))
    img.save(os.path.join(OUT, f"{name}.png"))
    print(f"{name}.png: {columns} x {rows} kare, hücre {w}x{h}")


def foot_gap(image: Image.Image) -> int:
    """Ayakların aralığı: en alttaki 6 satırda iki ayrı yığın varsa aralarındaki boşluk, yoksa 0 (ayaklar bitişik)"""
    a = image.getchannel("A").load()
    w, _ = image.size
    cols = sorted({x for x in range(w) for y in range(FEET[1] - 8, FEET[1] + 1) if a[x, y]})
    if len(cols) < 2:
        return 0
    gaps = [cols[i + 1] - cols[i] - 1 for i in range(len(cols) - 1)]
    return max(gaps)


def eye_places() -> list:
    """Göz yarığının ortası her açıda (tuval pikseli, ayağa göre): baş boyundan açının %60'ı döner, gövdeyle kayar"""
    eye = (157.0, 72.5)                       # 320x230 ölçeğinde, gerili karede (tuvalde 314, 145)
    neck = (60 + 690 / 8, 30 + 440 / 8)
    shoulder_y = 30 + 510 / 8
    out = []
    for A in ANGLES:
        lean = A * 0.22
        sx = -math.tan(math.radians(lean)) * max(0, nisan.BEL - shoulder_y) * min(1, max(0, nisan.BEL - shoulder_y) / 20)
        x, y = nisan.pt(eye, A * 0.6, neck)
        out.append((2 * (x + round(sx)) - FEET[0], 2 * y - FEET[1]))
    return out


def resource(name: str, script_class: str, script: str, lines: list) -> None:
    body = "\n".join(lines)
    text = (f'[gd_resource type="Resource" script_class="{script_class}" format=3]\n\n'
            f'[ext_resource type="Script" path="res://scripts/data/{script}.gd" id="1_clip"]\n\n'
            f'[resource]\nscript = ExtResource("1_clip")\n{body}\n')
    with open(os.path.join(DATA, f"okcu_yeni_{name}.tres"), "w", encoding="utf8", newline="\n") as f:
        f.write(text)


def seconds(ms: list) -> str:
    return "durations = PackedFloat32Array(" + ", ".join(f"{v / 1000:g}" for v in ms) + ")"


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    walk, run = frames("yuruyus"), frames("kosu")
    idle, shot, hurt = frames("bekleme"), frames("atis"), frames("vurulma")
    aim = cover_frames()
    flat_aim = [im for row in aim for im in row]
    everything = walk + run + idle + shot + hurt + flat_aim
    x0, y0, x1, y1 = bounds(everything)
    origin = (x0, y0)
    cell = (x1 - x0, y1 - y0)
    print("hücre", cell, "köke göre sol üst", (x0 - FEET[0], y0 - FEET[1]))
    sheet("walk", walk, 8, cell, origin)
    sheet("run", run, 7, cell, origin)
    sheet("idle", idle, 4, cell, origin)
    sheet("shot", shot, 7, cell, origin)
    sheet("hurt", hurt, 6, cell, origin)
    sheet("aim", flat_aim, len(COVER), cell, origin)
    off = f"Vector2({x0 - FEET[0]}, {y0 - FEET[1]})"
    with open(os.path.join(OUT, "OFFSET.txt"), "w", encoding="utf8", newline="\n") as f:
        f.write(off + "\n")
    # Yürüyüş: ayakların bitişik olduğu karelerde dur (ArcherVisual.halt_frames)
    gaps = [foot_gap(im) for im in walk]
    low = min(gaps)
    halt = [i for i, g in enumerate(gaps) if g <= low]
    print("yürüyüş ayak aralığı en az", low, "durma kareleri", halt)
    resource("idle", "TimedClip", "timed_clip", [seconds(SAK_MS)])
    resource("shot", "TimedClip", "timed_clip", [seconds(ATIS_MS)])
    resource("hurt", "TimedClip", "timed_clip", [seconds(VUR_MS), "hold_frame = 1"])
    resource("walk", "WalkCycle", "walk_cycle", [f"distance = {PATROL_SPEED * WALK_LOOP:g}", f"frame_count = {len(walk)}", f"start_frame = {halt[0]}"])
    resource("run", "WalkCycle", "walk_cycle", [f"distance = {CHASE_SPEED * RUN_LOOP:g}", f"frame_count = {len(run)}", "start_frame = 0"])
    resource("aim", "AimPose", "aim_pose", [
        f"first_frame = {COVER[0]}",
        "waist = PackedVector2Array(" + ", ".join("0, 0" for _ in COVER) + ")",
        "shoulder = PackedVector2Array(" + ", ".join("0, 0" for _ in COVER) + ")",
        "lowest = PackedFloat32Array(" + ", ".join("-90" for _ in COVER) + ")",
        "eye = PackedVector2Array(" + ", ".join(f"{x:.1f}, {y:.1f}" for x, y in eye_places()) + ")",     # sıra: açı satırı
        "waist_height = 30.3125",
        "joint = Vector2(-0.9375, 0)",
        "tip = Vector2(19.9375, 1.6875)",
    ])
    print("tamam: açılar", ANGLES, "kapsanan kareler", COVER)


if __name__ == "__main__":
    main()
