"""Yeni baltalı Körmös'ün oyun sayfalarını, efekt katmanlarını, ölüm klibini, göz ışığı atlasını ve klip verilerini yazar.

Kaynak: design/dusman_gorunus/kormos_sahne/ (yalnız okunur). Kare listeleri oradaki *_goster.py GIF'leriyle aynı.
Çıktı: assets/character/kormos_yeni/*.png ve data/enemies/kormos_yeni_*.tres. Eski Körmös'ün dosyalarına dokunmaz.
Kaynak resim sağa bakar; oyunda Körmös'ün kuralı "kaynak sola bakar" (KormosVisual.face), bu yüzden her şey aynalanarak paketlenir.
Bütün gövde sayfaları AYNI hücre boyunda ve AYNI ayak hizasında: hareketler arasında zıplama olmasın.
Çalıştırma (proje kökünden): python -X utf8 -B tools/pack_kormos_yeni.py
"""
import json
import math
import os

from PIL import Image, ImageChops as C, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SRC = os.path.join(ROOT, "design", "dusman_gorunus", "kormos_sahne")
OUT = os.path.join(ROOT, "assets", "character", "kormos_yeni")
DATA = os.path.join(ROOT, "data", "enemies")

W, H = 1280, 800                     # kaynak tuvali (720'lik kareler 80 px aşağı kaydırılır, GIF'lerdeki gibi)
FEET = (570, 720)                    # kaynakta ayak hizasının ortası (sağa bakarken)
UNIT = 43.0 / 500.0                  # bir kaynak pikseli kaç birim: 500 px'lik boy = 43 birim (ekranda 172 px)
SCALE = UNIT / 0.125                 # sayfa pikseli / kaynak pikseli (Figure ölçeği eski Körmös'le aynı: 0,125)
MIRROR_FEET = (W - FEET[0], FEET[1])
ORIGIN = (MIRROR_FEET[0] * SCALE, MIRROR_FEET[1] * SCALE)

WALK_SPEED, RUN_SPEED = 28.0, 85.0
WALK_FRAMES = list(range(17, 57))                    # 40 kare, 2 adım; GIF 1,5 kat oynatıyor
WALK_LOOP = 40 / 24 / 1.5                            # sn
RUN_FRAMES = list(range(185, 209))                   # 24 kare, 2 adım
RUN_DISTANCE = 24 * 33.3 * UNIT                      # basan ayak karede ~33 px: ayak kaymaz

# Vuruş: (kareler, toplam sn). Süreler oyundaki: kaldırma .45, donma .15, vuruş .10, saplı .60, sökme .20.
# Savurmanın çoğu donmanın SONUNA konur: hasar STRIKE'ın ilk karesinde işler, balta o anda inmiş olmalı.
ATTACK = [
    ([10, 12, 14, 16, 18, 20, 23, 25, 28, 30, 32], 0.45),
    ([33, 34, 36, 37], 0.07),
    ([41, 43, 44, 45], 0.08),
    ([46], 0.03), ([47], 0.03), ([48], 0.04),
    ([49, 50] + list(range(52, 73, 2)), 0.60),
    ([74, 78, 82, 86, 90], 0.20),
]
TRAIL = {41: 41, 43: 43, 44: 44, 45: 45, 46: 46, 47: 47, 48: 48, 49: 49}     # videodaki iz; 48-49'da söner
HURT_LIGHT = [42, 46]
HURT_HEAVY = [96, 98, 100, 104, 107, 110, 110, 110, 114, 114, 118, 122, 126, 130, 134, 138]
REEL_THROW = [17, 20, 22, 25, 28, 31, 33, 35, 37, 40]
REEL_DAZE = [44, 50, 56, 60, 64, 68, 72]
REEL_RECOVER = [80, 83, 86, 88, 90, 92, 94, 96, 98, 101]
GUARD_FORM = [4, 6, 8, 10, 12]
GUARD_HOLD = [14, 20, 28, 36, 44, 52, 44, 36, 28, 20]      # gidip gelir: nefes, atlama yok
GUARD_BOUNCE = [88]
GUARD_PUSH = [107, 108, 109, 110, 112, 114]
LIFT = 0.86                                           # gövde ton eğrisi (1: kaynağın kendisi)
STANCE = 110                                          # parry2 110: GIF'lerin boştaki duruşu

# Fark etme (.30 sn = notice_time; fark_etme_goster.py): (klasör, kare, sn). Sonra koşu 189. kareden
NOTICE = [("parry2", 110, 0.05)] + [("savunma", n, t) for n, t in ((4, 0.025), (5, 0.025), (6, 0.03), (7, 0.03), (109, 0.03), (121, 0.05), (120, 0.035), (7, 0.025))]
NOTICE_RUN = 189                                     # fark etmeden sonra koşunun ilk karesi (kaynak)
EYE_CELL, EYE_COLUMNS = 112, 16                      # göz ışığı atlasının hücresi (sayfa pikseli) ve sütunu
EYE_DEATH = 10                                       # ölümde göz ilk bu kadar karede söner
# Balta ağzının kutusu (kaynak): karşılık baltasının parlaması için ayrı, görünmez bir sayfa
BLADES = {10: (735, 285, 862, 440), 12: (725, 265, 855, 410), 14: (710, 230, 850, 375), 16: (675, 190, 810, 325), 18: (625, 145, 765, 272),
          20: (565, 95, 705, 225), 23: (465, 40, 605, 170), 25: (405, 40, 545, 175), 28: (340, 70, 468, 218), 30: (300, 115, 430, 258),
          32: (295, 150, 405, 288), 33: (268, 163, 395, 305), 34: (268, 170, 400, 305), 36: (268, 182, 395, 300), 37: (290, 180, 405, 318)}
# Ölüm (olum_goster.py'nin dizilişi; kareler olum_katman, hepsi tek resimde): (kareler, toplam sn)
DEATH = [
    ([6, 8], 0.09), ([10, 12, 14, 16], 0.09), ([20, 24, 28, 30], 0.16), ([32, 34], 0.05), (list(range(36, 49, 2)), 0.15),
    (list(range(50, 65, 2)), 0.18), (list(range(66, 81, 2)), 0.18), ([82, 84, 86, 88, 92, 96], 0.14), ([96], 0.25), ([100, 104, 108, 112], 0.35),
]
AXE_HEAD = (255, 714, 410, 768)     # yerde yatan baltanın ağzı (kaynak): ayak hizasının ~4 birim altına iniyor
AXE_FLOOR = 724                      # ağız bu satıra kadar yassılır: zemine gömük durmasın


# ---------------- Kare okuma ----------------

def path(folder: str, n: int, suffix: str = "") -> str:
    return os.path.join(SRC, folder, f"{n:03d}{suffix}.png")


def keyed(folder: str, n: int) -> Image.Image:
    """Yeşil zeminli 720'lik kare (yürüyüş, koşu): GIF'lerdeki anahtarlama, 80 px aşağı"""
    f = Image.open(path(folder, n)).convert("RGB")
    r, g, b = f.split()
    a = C.subtract(g, C.lighter(r, b)).point(lambda v: 0 if v > 14 else 255)
    f = Image.merge("RGB", (r, C.darker(g, C.lighter(r, b)), b)).convert("RGBA")
    f.putalpha(a)
    out = Image.new("RGBA", (W, H))
    out.paste(f, (0, 80))
    return despeckle(out)


def despeckle(image: Image.Image, least: int = 300) -> Image.Image:
    """Gövdeden kopuk ufak lekeler atılır"""
    a = image.getchannel("A").point(lambda v: 255 if v > 128 else 0)
    px = a.load()
    seen = bytearray(W * H)
    bbox = a.getbbox()
    for y0 in range(bbox[1], bbox[3]):
        for x0 in range(bbox[0], bbox[2]):
            if seen[y0 * W + x0] or not px[x0, y0]:
                continue
            stack, found = [(x0, y0)], []
            seen[y0 * W + x0] = 1
            while stack:
                x, y = stack.pop()
                found.append((x, y))
                for u, v in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if 0 <= u < W and 0 <= v < H and not seen[v * W + u] and px[u, v]:
                        seen[v * W + u] = 1
                        stack.append((u, v))
            if len(found) < least:
                for x, y in found:
                    px[x, y] = 0
    image.putalpha(C.multiply(image.getchannel("A"), a))
    return image


def grounded(image: Image.Image) -> Image.Image:
    """Yürüyüş: basan ayak her karede zemine otursun (uzak ayak 8-10 px yukarıda basıyordu)"""
    low = image.getchannel("A").point(lambda v: 255 if v > 128 else 0).getbbox()[3]
    out = Image.new("RGBA", (W, H))
    out.paste(image, (0, FEET[1] - low))
    return out


def layer(folder: str, n: int, suffix: str = "") -> Image.Image:
    return Image.open(path(folder, n, suffix)).convert("RGBA")


def trail(n: int) -> Image.Image:
    f = layer("vurus_izi", TRAIL[n])
    a = f.getchannel("A").point(lambda v: 0 if v < 14 else min(255, int(255 * (v / 255) ** 0.5 * 1.12)))
    out = Image.new("RGBA", f.size, (255, 251, 240, 0))
    out.putalpha(a)
    return out


# ---------------- Sayfaya çevirme ----------------

def lighter(image: Image.Image) -> Image.Image:
    """Zırh oyun boyunda koyu kalıyordu (yuruyus_v1_not): orta tonlar biraz açılır, saydamlığa dokunulmaz"""
    r, g, b, a = image.split()
    curve = [round(255 * (v / 255) ** LIFT) for v in range(256)]
    return Image.merge("RGBA", (r.point(curve), g.point(curve), b.point(curve), a))


def body(image: Image.Image) -> Image.Image:
    return game(lighter(image))


def game(image: Image.Image, edge: int = 128) -> Image.Image:
    """Aynala, oyun sayfasının ölçüsüne küçült; edge: saydamlık eşiği (0: yumuşak kalsın)"""
    f = image.transpose(Image.FLIP_LEFT_RIGHT).resize((round(W * SCALE), round(H * SCALE)), Image.BOX)
    if edge:
        f.putalpha(f.getchannel("A").point(lambda v: 255 if v >= edge else 0))
    return f


def bounds(images: list) -> tuple:
    boxes = [im.getchannel("A").getbbox() for im in images]
    boxes = [b for b in boxes if b]
    return (min(b[0] for b in boxes), min(b[1] for b in boxes), max(b[2] for b in boxes), max(b[3] for b in boxes))


def sheet(name: str, images: list, columns: int, box: tuple) -> None:
    w, h = box[2] - box[0], box[3] - box[1]
    rows = -(-len(images) // columns)
    img = Image.new("RGBA", (w * columns, h * rows))
    for i, im in enumerate(images):
        img.paste(im.crop(box), ((i % columns) * w, (i // columns) * h))
    img.save(os.path.join(OUT, f"{name}.png"))
    print(f"{name}.png: {len(images)} kare, {columns} x {rows}, hücre {w}x{h}, ofset {box[0] - round(ORIGIN[0])},{box[1] - round(ORIGIN[1])}")


def unsooted(image: Image.Image) -> Image.Image:
    """107-109'da gövdede kalan köz lekesi: kızıl pikseller kendi açıklığında griye döner"""
    r, g, b, a = image.split()
    ember = C.multiply(C.subtract(r, g).point(lambda v: 255 if v > 28 else 0), C.subtract(r, b).point(lambda v: 255 if v > 40 else 0))
    grey = image.convert("L").point(lambda v: round(v * 0.7))
    out = image.copy()
    out.paste(Image.merge("RGBA", (grey, grey, grey.point(lambda v: round(v * 1.1)), a)), (0, 0), ember)
    return out


def blade_image(n: int, body: Image.Image) -> Image.Image:
    """Vuruş karesinden yalnız balta ağzı (tahta sap elenir); parlama bunun biçimini yakar"""
    out = Image.new("RGBA", (W, H))
    if n in BLADES:
        cut = body.crop(BLADES[n])
        r, _, b, a = cut.split()
        steel = C.subtract(r, b).point(lambda v: 0 if v > 14 else 255)
        cut.putalpha(C.multiply(a, steel))
        out.paste(cut, BLADES[n][:2])
    return game(out)


# ---------------- Efektler ----------------

def spark(source: Image.Image, scale: float, angle: float, squash: float, at: tuple, to: tuple) -> Image.Image:
    """parry2_goster.ef: kaynakta `at` noktası tuvalde `to` noktasına; kılıcın yönüne (angle) yatık, enine ezik"""
    c, s = math.cos(math.radians(angle)), math.sin(math.radians(angle))
    a, b = 1 / scale, 1 / (scale * squash)
    p, q, t = c * c * a + s * s * b, c * s * (a - b), s * s * a + c * c * b
    mx, my = at
    hx, hy = to
    return game(source.transform((W, H), Image.AFFINE, (p, q, mx - p * hx - q * hy, q, t, my - q * hx - t * hy), Image.BICUBIC), 40)


def hot(image: Image.Image) -> Image.Image:
    """Yalnız sıcak kıvılcım: koyu ve mavimsi balta artığı atılır (savunma_iki_el_2_goster.sicak)"""
    r, _, b, a = image.split()
    mask = C.multiply(r.point(lambda v: 255 if v > 150 else 0), C.subtract(r, b, 1, 0).point(lambda v: 255 if v > 12 else 0))
    image.putalpha(C.multiply(a, mask))
    return image


def effects() -> dict:
    light = [layer("vurus_yeme_katman", n, "_efekt") for n in (28, 32, 34, 36, 38, 42, 46)]
    heavy = [layer("vurus_yeme_katman", n, "_efekt") for n in (88, 90, 92, 94, 96, 98, 100, 104, 107, 110, 114, 118, 122, 126)]
    parry = [layer("parry2_katman", n, "_efekt") for n in (5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 28, 31)]
    bounce = [hot(layer("savunma_katman", n, "_efekt")) for n in (92, 93, 94, 95, 96, 97, 98, 99, 100, 102, 104)]
    return {
        "fx_light_a": [spark(f, 0.55, 70, 0.6, (640, 380), (620, 380)) for f in light],
        "fx_light_b": [spark(f, 0.55, -60, 0.6, (640, 380), (620, 380)) for f in light],
        "fx_heavy": [spark(f, 0.95, 65, 0.8, (640, 380), (620, 380)) for f in heavy],
        "fx_parry": [spark(f, 1.0, 0, 1.0, (830, 370), (915, 365)) for f in parry],
        "fx_bounce": [spark(f, 0.62, 0, 1.0, (754, 326), (765, 335)) for f in bounce],
    }


# ---------------- Ölüm ----------------

def rested(image: Image.Image) -> Image.Image:
    """Balta ağzının zeminin altına inen parçası yassıltılır (olum_v1_not: paketlerken kaldır)"""
    head = image.crop(AXE_HEAD)
    box = head.getchannel("A").point(lambda v: 255 if v > 128 else 0).getbbox()
    if not box or AXE_HEAD[1] + box[3] <= AXE_FLOOR:
        return image
    out = image.copy()
    out.paste((0, 0, 0, 0), AXE_HEAD)
    out.alpha_composite(head.crop((0, 0, head.width, box[3])).resize((head.width, AXE_FLOOR - AXE_HEAD[1]), Image.LANCZOS), AXE_HEAD[:2])
    return out


# ---------------- Göz ışığı ----------------

def eye_layers(folder: str, n: int, down: int):
    """goz_isigi maskesinden (kaynak tuvali, sağa bakar) aynalı hücre: R çekirdek, G yakın hale (13), B parlama halesi (30).
    Döner: (hücre, gözün ayağa göre yeri) ya da None (göz örtülü). down: gövdeyle birlikte aşağı kaydırma (yürüyüş)."""
    source = Image.open(os.path.join(SRC, "goz_isigi", f"{folder}_{n:03d}.png")).convert("L")
    if down:
        moved = Image.new("L", (W, H))
        moved.paste(source, (0, down))
        source = moved
    found = source.point(lambda v: 255 if v > 60 else 0).getbbox()
    if not found:
        return None
    size = (round(W * SCALE), round(H * SCALE))
    flip = lambda im: im.transpose(Image.FLIP_LEFT_RIGHT).resize(size, Image.BOX)
    core = flip(source).point(lambda v: min(255, int(v * 1.7)))
    near, far = flip(source.filter(ImageFilter.GaussianBlur(13))), flip(source.filter(ImageFilter.GaussianBlur(30)))
    cx = round((W - (found[0] + found[2]) / 2) * SCALE)
    cy = round((found[1] + found[3]) / 2 * SCALE)
    half = EYE_CELL // 2
    cell = Image.merge("RGB", (core, near, far)).crop((cx - half, cy - half, cx + half, cy + half))
    return cell, (cx - round(ORIGIN[0]), cy - round(ORIGIN[1]))


def eyes(sheets: dict) -> None:
    """sheets: sayfa adı → [(klasör, kare, kaydırma) ya da None]. Aynı kare bir kez paketlenir"""
    cells, places, index, frames = [], [], {}, {}
    for name, keys in sheets.items():
        out = []
        for key in keys:
            if key not in index:
                made = eye_layers(*key) if key else None
                index[key] = -1 if made is None else len(cells)
                if made:
                    cells.append(made[0])
                    places.append(made[1])
            out.append(index[key])
        frames[name] = out
    rows = -(-len(cells) // EYE_COLUMNS)
    atlas = Image.new("RGB", (EYE_CELL * EYE_COLUMNS, EYE_CELL * rows))
    for i, cell in enumerate(cells):
        atlas.paste(cell, ((i % EYE_COLUMNS) * EYE_CELL, (i // EYE_COLUMNS) * EYE_CELL))
    atlas.save(os.path.join(OUT, "eyes.png"))
    sheet_lines = ", ".join(f'&"{name}": {ints(out)}' for name, out in frames.items())
    text = ('[gd_resource type="Resource" script_class="EyeGlowMap" format=3]\n\n'
            '[ext_resource type="Script" path="res://scripts/data/eye_glow_map.gd" id="1"]\n'
            '[ext_resource type="Texture2D" path="res://assets/character/kormos_yeni/eyes.png" id="2"]\n\n'
            '[resource]\nscript = ExtResource("1")\natlas = ExtResource("2")\n'
            f'columns = {EYE_COLUMNS}\nrows = {rows}\n'
            'places = PackedVector2Array(' + ", ".join(f"{x}, {y}" for x, y in places) + ')\n'
            f'sheets = Dictionary[StringName, PackedInt32Array]({{{sheet_lines}}})\n')
    with open(os.path.join(DATA, "kormos_yeni_eyes.tres"), "w", encoding="utf8", newline="\n") as f:
        f.write(text)
    print(f"eyes.png: {len(cells)} göz, {EYE_COLUMNS} x {rows}; örtülü kareler", {name: [i for i, v in enumerate(out) if v < 0] for name, out in frames.items() if name != "death" and -1 in out})


def tough(blades: list, box: tuple) -> None:
    """Sert düşman kuralı: eski Körmös'ünkü (kormos_tough.tres); yalnız parlayan balta ağzının yerleri bu çizimin"""
    with open(os.path.join(DATA, "kormos_tough.tres"), encoding="utf8") as f:
        text = f.read()
    rects = []
    for im in blades:
        b = im.crop(box).getchannel("A").getbbox()
        if not b:
            break                                   # savurma karelerinde parlama yok
        rects.append(f"Rect2({b[0]}, {b[1]}, {b[2] - b[0]}, {b[3] - b[1]})")
    start = text.index("blades = ")
    end = text.index("\n", start)
    text = text[:start] + f"blades = Array[Rect2]([{', '.join(rects)}])" + text[end:]
    with open(os.path.join(DATA, "kormos_yeni_tough.tres"), "w", encoding="utf8", newline="\n") as f:
        f.write(text)
    print("parlayan kare", len(rects))


# ---------------- Klip verisi ----------------

def resource(name: str, script_class: str, script: str, lines: list) -> None:
    text = (f'[gd_resource type="Resource" script_class="{script_class}" format=3]\n\n'
            f'[ext_resource type="Script" path="res://scripts/data/{script}.gd" id="1_clip"]\n\n'
            f'[resource]\nscript = ExtResource("1_clip")\n' + "\n".join(lines) + "\n")
    with open(os.path.join(DATA, f"kormos_yeni_{name}.tres"), "w", encoding="utf8", newline="\n") as f:
        f.write(text)


def floats(values: list) -> str:
    return "PackedFloat32Array(" + ", ".join(f"{v:.5g}" for v in values) + ")"


def ints(values: list) -> str:
    return "PackedInt32Array(" + ", ".join(str(v) for v in values) + ")"


def likeness(a: Image.Image, b: Image.Image) -> float:
    """Bacakların örtüşmesi (ayak hizasından 14 birim yukarıya): 1 aynı"""
    y1 = round(ORIGIN[1])
    cut = (0, y1 - 110, a.width, y1 + 2)
    p, q = (im.crop(cut).getchannel("A").point(lambda v: 255 if v > 128 else 0) for im in (a, b))
    both = sum(C.darker(p, q).histogram()[255:])
    either = sum(C.lighter(p, q).histogram()[255:])
    return both / max(either, 1)


def settle(name: str, frames: list, stance_image: Image.Image) -> int:
    """Bacakları duruşa en yakın karelerde duruşa geçilir (-1: adım sürer). En yakın kareyi döner"""
    like = [likeness(im, stance_image) for im in frames]
    low = sorted(like, reverse=True)[len(like) // 6]
    resource(f"settle_{name}", "TimedClip", "timed_clip", [
        "durations = PackedFloat32Array(0.05)",
        "entry_frames = " + ints([0 if v >= low else -1 for v in like]),
    ])
    print(name, "duruşa geçilen kareler", [(i, round(v, 2)) for i, v in enumerate(like) if v >= low])
    return like.index(max(like))


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    stance = [body(layer("parry2_katman", STANCE, "_govde"))]
    walked = [keyed("yuruyus_kare", n) for n in WALK_FRAMES]
    drops = [FEET[1] - im.getchannel("A").point(lambda v: 255 if v > 128 else 0).getbbox()[3] for im in walked]    # göz de aynı kayar
    walk = [body(grounded(im)) for im in walked]
    run = [body(keyed("kosu_kare", n)) for n in RUN_FRAMES]
    order = [n for frames, _ in ATTACK for n in frames]
    bodies = {n: layer("vurus_temiz", n) for n in order}
    attack = [body(bodies[n]) for n in order]
    trails = [game(trail(n), 0) if n in TRAIL else Image.new("RGBA", attack[0].size) for n in order]
    blades = [blade_image(n, bodies[n]) for n in order]
    hurt = [body(layer("vurus_yeme_katman", n, "_govde")) for n in HURT_LIGHT + HURT_HEAVY]
    reel = [body(layer("parry2_katman", n, "_govde")) for n in REEL_THROW + REEL_DAZE + REEL_RECOVER]
    guard_frames = GUARD_FORM + GUARD_HOLD + GUARD_BOUNCE + GUARD_PUSH
    guard = [body(unsooted(layer("savunma_katman", n, "_govde")) if n in (107, 108, 109) else layer("savunma_katman", n, "_govde")) for n in guard_frames]
    notice = [body(unsooted(layer(f"{folder}_katman", n, "_govde")) if n == 109 else layer(f"{folder}_katman", n, "_govde")) for folder, n, _ in NOTICE]

    box = bounds(stance + walk + run + attack + trails + hurt + reel + guard + notice)
    for name, images, columns in (("stance", stance, 1), ("walk", walk, 8), ("run", run, 6), ("attack", attack, 8), ("attack_trail", trails, 8),
                                  ("attack_blade", blades, 8), ("hurt", hurt, 6), ("reel", reel, 7), ("guard", guard, 6), ("notice", notice, len(notice))):
        sheet(name, images, columns, box)
    for name, images in effects().items():
        fx_box = bounds(images)
        sheet(name, images, len(images), fx_box)
        areas = [(b[2] - b[0]) * (b[3] - b[1]) for b in (im.getchannel("A").getbbox() for im in images) if b]
        print("   en geniş hali (birim kare)", round(max(areas) / 64))
    tough(blades, box)
    resource("notice", "TimedClip", "timed_clip", ["durations = " + floats([t for _, _, t in NOTICE])])
    died = [n for frames, _ in DEATH for n in frames]
    eyes({"stance": [("parry2_kare", STANCE, 0)],
          "walk": [("yuruyus_kare", n, drop) for n, drop in zip(WALK_FRAMES, drops)],
          "run": [("kosu_kare", n, 0) for n in RUN_FRAMES],
          "attack": [("vurus_kare", n, 0) for n in order],
          "hurt": [("vurus_yeme_kare", n, 0) for n in HURT_LIGHT + HURT_HEAVY],
          "reel": [("parry2_kare", n, 0) for n in REEL_THROW + REEL_DAZE + REEL_RECOVER],
          "guard": [("savunma_kare", n, 0) for n in guard_frames],
          "notice": [(f"{folder}_kare", n, 0) for folder, n, _ in NOTICE],
          "death": [("olum_kare", n, 0) if i < EYE_DEATH else None for i, n in enumerate(died)]})
    print("fark etmeden sonra koşu dizini", RUN_FRAMES.index(NOTICE_RUN), "fark etme", round(sum(t for _, _, t in NOTICE), 3), "sn")

    # Ölüm ayrı sayfa (hücresi geniş: yığın ~85 birim); ince kıvılcımlar kaybolmasın diye saydamlık eşiği düşük
    death = [game(lighter(rested(layer("olum_katman", n))), 60) for frames, _ in DEATH for n in frames]
    death_box = bounds(death)
    sheet("death", death, 8, death_box)
    resource("death", "TimedClip", "timed_clip", ["durations = " + floats([total / len(frames) for frames, total in DEATH for _ in frames])])
    print("ölüm yığını birim: önde %.1f, arkada %.1f" % ((round(MIRROR_FEET[0] * SCALE) - death_box[0]) * 0.125, (death_box[2] - round(MIRROR_FEET[0] * SCALE)) * 0.125))

    # Klipler
    for name, images, distance in (("walk", walk, WALK_SPEED * WALK_LOOP), ("run", run, RUN_DISTANCE)):
        start = settle(name, images, stance[0])
        resource(name, "WalkCycle", "walk_cycle", [f"distance = {distance:.4g}", f"frame_count = {len(images)}", f"start_frame = {start}"])
    durations = [total / len(frames) for frames, total in ATTACK for _ in frames]
    resource("attack", "TimedClip", "timed_clip", ["durations = " + floats(durations), f"lit_frames = {order.index(46) + 1}"])
    resource("idle", "TimedClip", "timed_clip", ["durations = PackedFloat32Array(0.9)"])
    heavy = len(HURT_HEAVY)
    resource("hurt", "TimedClip", "timed_clip", ["durations = " + floats([0.06, 0.06] + [0.3 / heavy] * heavy), f"hold_frame = {len(HURT_LIGHT) + 5}"])
    t, z, r = len(REEL_THROW), len(REEL_DAZE), len(REEL_RECOVER)
    resource("reel", "ReelClip", "reel_clip", [
        "throw_frames = " + ints(list(range(t))), "throw_times = " + floats([0.18 / t] * t),
        f"daze_start = {t}", "daze_times = " + floats([0.42 / z] * z),
        "recover_frames = " + ints(list(range(t + z, t + z + r))), "recover_times = " + floats([0.2 / r] * r),
        "resume_frame = 0",
    ])
    tip = max(x for x in range(W) if any(bodies[56].getchannel("A").getpixel((x, y)) > 128 for y in range(560, 721)))
    print("vuruş: kare sayısı", len(order), "isabet (48) dizini", order.index(48), "parry donması (46) dizini", order.index(46))
    print("saplı baltanın ucu", round((tip - FEET[0]) * UNIT, 1), "birim; savurmada en uzak uç",
          round((max(bodies[n].getchannel("A").point(lambda v: 255 if v > 128 else 0).getbbox()[2] for n in (45, 46, 47, 48)) - FEET[0]) * UNIT, 1), "birim")
    print("kalkanla dizinler: form 0..%d duruş %d..%d sekme %d itme %d..%d" % (len(GUARD_FORM) - 1, len(GUARD_FORM), len(GUARD_FORM) + len(GUARD_HOLD) - 1,
          len(GUARD_FORM) + len(GUARD_HOLD), len(GUARD_FORM) + len(GUARD_HOLD) + 1, len(guard) - 1))
    print("hücre ofseti", box[0] - round(ORIGIN[0]), box[1] - round(ORIGIN[1]), "boyu", box[2] - box[0], box[3] - box[1])


if __name__ == "__main__":
    main()
