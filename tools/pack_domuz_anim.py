"""Kül Domuzu'nun karelerini oyuna paketler: bütün hareketler tek sayfada, süreler ve göz yerleri tek .tres dosyasında.

Kaynakta her karenin kökü aynı yerdedir: hepsi aynı pencereyle kesilir, hiçbir kare kaydırılmaz.
Göz ışığı ayrı küçük resimdir; göz çukurunun yeri yalnız gözün yandığı karelerde (bekle, firlama, kosu) bulunur.
Demir yüz ayrı küçük resimlerdir (kırmak): bare_face.png demiri kırık yüz, iron_face.png kızaran pikseller ve ışığın orada ne kadar parladığı.
İkisi de yalnız yüzün çevresindeki kareyi taşır; gölgelendirici bunları sayfanın üstüne pikseli pikseline koyar (boar_body.gdshader).
Sonunda sayfa geri okunur, her kare kaynağıyla piksel piksel karşılaştırılır.
Çalıştırma: python tools/pack_domuz_anim.py
"""
import json
import math
from pathlib import Path
from PIL import Image, ImageChops

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "art_src/enemies/kul_bozkiri/domuz/klip"
BARE = SRC.parent / "klip_ciplak"
IRON = SRC.parent / "klip_demir"
OUT = ROOT / "assets/character/domuz"
DATA = ROOT / "data/enemies/boar_clips.tres"
NAMES = {"bosta": "idle", "yurume": "walk", "hazirlik": "windup", "bekle": "hold", "firlama": "launch",
         "kosu": "run", "durus": "skid", "soluk": "pant", "darbe": "hurt", "sersem": "stun", "sahlan": "rear"}
LIT = ("bekle", "firlama", "kosu")
WINDOW = (48, 16, 552, 368)          # kaynak tuvalde kesilen pencere
COLUMNS = 8
FACE = 96                            # demir yüzü saran karenin kenarı
FACE_COLUMNS = 12
SPECK = 40                           # bundan küçük demir lekesi kızarmaz: yanaktaki tek tük pikseller
WALK_START = 15                      # duruşa en benzeyen yürüyüş karesi; geri yürüyüş buradan tersine başlar
EYE_AREA = (125, 215, 180, 290)      # göz çukurunun ortası hep bu alanda
EYE_DARK = 75                        # r + g + b bundan azsa çukurun içi
# Işık: Körmös'ünkiyle aynı turkuazın üç tonu. Her satır 2x2 kaynak pikseli (ekranda bir piksel); '.' boş
EYE_COLORS = {"o": (16, 92, 100, 170), "m": (38, 190, 196, 255), "c": (190, 255, 250, 255)}
EYE = ["....oooooo....",
       "..oommmmmmoo..",
       ".oommmccmmmoo.",
       "oommmccccmmmoo",
       "oommmccccmmmoo",
       ".oommmccmmmoo.",
       "..oommmmmmoo..",
       "....oooooo...."]


def eye_socket(image: Image.Image) -> tuple:
    """Göz çukuru: demir yüzün içinde, çevresi kapalı koyu leke"""
    pixels = image.load()
    dark = lambda x, y: pixels[x, y][3] == 255 and sum(pixels[x, y][:3]) < EYE_DARK
    seen, found = set(), []
    for y in range(EYE_AREA[1], EYE_AREA[3]):
        for x in range(EYE_AREA[0], EYE_AREA[2]):
            if (x, y) in seen or not dark(x, y):
                continue
            blob, queue = [], [(x, y)]
            seen.add((x, y))
            while queue:
                at = queue.pop()
                blob.append(at)
                for near in ((at[0] + 1, at[1]), (at[0] - 1, at[1]), (at[0], at[1] + 1), (at[0], at[1] - 1)):
                    if near not in seen and dark(*near):
                        seen.add(near)
                        queue.append(near)
            width, height = (max(p[i] for p in blob) - min(p[i] for p in blob) + 1 for i in (0, 1))
            if 18 <= width <= 28 and 14 <= height <= 24 and len(blob) > 200:
                found.append((sum(p[0] for p in blob) / len(blob), sum(p[1] for p in blob) / len(blob)))
    assert len(found) == 1, f"göz bulunamadı: {found}"
    return found[0]


def iron_light(iron: Image.Image) -> Image.Image:
    """Demir pikselleri; değer, çarpılan yerden (alın) uzaklaştıkça azalan ışık (domuz_tav.py, kizdir)"""
    solid, light = iron.getchannel("A").load(), Image.new("L", iron.size)
    left, top, right, bottom = iron.getbbox()
    out, seen = light.load(), set()
    for y in range(top, bottom):
        for x in range(left, right):
            if (x, y) in seen or not solid[x, y]:
                continue
            blob, queue = [], [(x, y)]
            seen.add((x, y))
            while queue:
                at = queue.pop()
                blob.append(at)
                for near in ((at[0] + i, at[1] + j) for i in (-1, 0, 1) for j in (-1, 0, 1)):
                    if near not in seen and left <= near[0] < right and top <= near[1] < bottom and solid[near]:
                        seen.add(near)
                        queue.append(near)
            if len(blob) >= SPECK:
                for a, b in blob:
                    away = math.hypot(a - left - 32, b - top - 36)
                    out[a, b] = round(255 * min(1.0, max(0.35, 1.25 - away / 85)))
    return light


def pack_faces(frames: list, sources: list) -> list:
    """Yüz karelerini yazar, her birinin hücredeki köşesini verir"""
    rows = -(-len(frames) // FACE_COLUMNS)
    bare_sheet = Image.new("RGBA", (FACE_COLUMNS * FACE, rows * FACE))
    iron_sheet = Image.new("L", bare_sheet.size)
    corners = []
    for k, (name, i) in enumerate(frames):
        bare = Image.open(BARE / name / f"{i:02d}.png").convert("RGBA")
        iron = Image.open(IRON / name / f"{i:02d}.png").convert("RGBA")
        box = iron.getbbox()
        assert box[2] - box[0] <= FACE and box[3] - box[1] <= FACE
        corner = ((box[0] + box[2] - FACE) // 2, (box[1] + box[3] - FACE) // 2)
        area = (*corner, corner[0] + FACE, corner[1] + FACE)
        assert WINDOW[0] <= area[0] and WINDOW[1] <= area[1] and area[2] <= WINDOW[2] and area[3] <= WINDOW[3], (name, i, area)
        at = (k % FACE_COLUMNS * FACE, k // FACE_COLUMNS * FACE)
        bare_sheet.paste(bare.crop(area), at)
        iron_sheet.paste(iron_light(iron).crop(area), at)
        patched = sources[k].copy()
        patched.paste(bare.crop(area), corner)
        assert ImageChops.difference(patched, bare).getbbox() is None, f"{name} {i}: çıplak kare yüzün dışında da farklı"
        corners.append((corner[0] - WINDOW[0], corner[1] - WINDOW[1]))
    bare_sheet.save(OUT / "bare_face.png")
    iron_sheet.save(OUT / "iron_face.png")
    # Ölüm darbenin ilk karesinden dağılır
    Image.open(BARE / "darbe/00.png").convert("RGBA").crop(WINDOW).save(OUT / "bare_death.png")
    return corners


def main() -> None:
    info = json.loads((SRC / "klip.json").read_text(encoding="utf8"))
    root, clips = info["kok"], info["klip"]
    assert set(clips) == set(NAMES)
    cell = (WINDOW[2] - WINDOW[0], WINDOW[3] - WINDOW[1])
    frames = [(name, i) for name in clips for i in range(clips[name]["kare"])]   # klasörde fazla dosya olabilir: sayı klip.json'dan
    sources = [Image.open(SRC / name / f"{i:02d}.png").convert("RGBA") for name, i in frames]
    sheet = Image.new("RGBA", (cell[0] * COLUMNS, cell[1] * -(-len(frames) // COLUMNS)))
    for k, image in enumerate(sources):
        assert image.size == tuple(info["tuval"]), f"{frames[k]} tuvali {image.size}"
        sheet.paste(image.crop(WINDOW), (k % COLUMNS * cell[0], k // COLUMNS * cell[1]))
    OUT.mkdir(parents=True, exist_ok=True)
    sheet.save(OUT / "body.png")

    eye = Image.new("RGBA", (len(EYE[0]) * 2, len(EYE) * 2))
    for y, row in enumerate(EYE):
        for x, key in enumerate(row):
            if key != ".":
                eye.paste(EYE_COLORS[key], (x * 2, y * 2, x * 2 + 2, y * 2 + 2))
    eye.save(OUT / "eye_glow.png")

    faces = pack_faces(frames, sources)
    packed = Image.open(OUT / "body.png")
    for k, image in enumerate(sources):
        back = Image.new("RGBA", image.size)
        x, y = k % COLUMNS * cell[0], k // COLUMNS * cell[1]
        back.paste(packed.crop((x, y, x + cell[0], y + cell[1])), WINDOW[:2])
        assert back.tobytes() == image.tobytes(), f"{frames[k]} kaynakla aynı değil"

    parts, first, timed, cycles = [], [], [], []
    for name, clip in clips.items():
        key = NAMES[name]
        first.append(f'&"{key}": {frames.index((name, 0))}')
        if clip["sure_ms"]:
            assert len(clip["sure_ms"]) == clip["kare"]
            lines = "durations = PackedFloat32Array(" + ", ".join(f"{ms / 1000:g}" for ms in clip["sure_ms"]) + ")"
            timed.append(f'&"{key}": SubResource("{key}")')
            script = "timed"
        else:
            lines = f"distance = {clip['yol_birim']}\nframe_count = {clip['kare']}" + (f"\nstart_frame = {WALK_START}" if key == "walk" else "")
            cycles.append(f'&"{key}": SubResource("{key}")')
            script = "cycle"
        parts.append(f'[sub_resource type="Resource" id="{key}"]\nscript = ExtResource("{script}")\n{lines}\n')
    eyes = [f"{k}: Vector2({x - root[0]:.1f}, {y - root[1]:.1f})" for k, (name, _) in enumerate(frames) if name in LIT
            for x, y in [eye_socket(sources[k])]]
    DATA.write_text("\n".join([
        '[gd_resource type="Resource" script_class="SheetClips" format=3]\n',
        '[ext_resource type="Script" path="res://scripts/data/sheet_clips.gd" id="sheet"]',
        '[ext_resource type="Script" path="res://scripts/data/timed_clip.gd" id="timed"]',
        '[ext_resource type="Script" path="res://scripts/data/walk_cycle.gd" id="cycle"]\n',
        *parts,
        '[resource]\nscript = ExtResource("sheet")',
        "first = Dictionary[StringName, int]({%s})" % ", ".join(first),
        'timed = Dictionary[StringName, ExtResource("timed")]({%s})' % ", ".join(timed),
        'cycles = Dictionary[StringName, ExtResource("cycle")]({%s})' % ", ".join(cycles),
        "eyes = Dictionary[int, Vector2]({%s})" % ", ".join(eyes),
        "faces = PackedVector2Array(%s)" % ", ".join(f"{x}, {y}" for x, y in faces), ""]), encoding="utf8", newline="\n")
    print(f"{len(frames)} kare, sayfa {sheet.size}, hücre {cell}, kök {(root[0] - WINDOW[0], root[1] - WINDOW[1])}; hepsi kaynakla aynı")


if __name__ == "__main__":
    main()
