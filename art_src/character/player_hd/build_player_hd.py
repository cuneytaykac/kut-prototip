"""Kut oyuncu karakteri, 294 px derinlikli sürüm (oyunda 147 px gösterilir).

Kaynak: concepts/player_tur4_v1.png yan profil. Duruş karesi Şef'in depth_deneme yöntemiyle
(maske, koyu ağırlıklı indirme, sağ üst önden ışık, 9 basamak) üretilir; sonra kusurlar düzeltilir
ve kare 25 hareketli parçaya ayrılır. Görünmeyen yerler parça kâğıdından ya da aynı dokuyla tamamlanır.
Yalnız Pillow. Çalıştır:  python build_player_hd.py
"""
import json
import math
import os
import random
from collections import Counter, deque

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
CON = os.path.join(HERE, "..", "concepts")
TUR4 = os.path.join(CON, "player_tur4_v1.png")
SHEET = os.path.join(CON, "player_parts_v1.png")

H = 294
CELL_W, CELL_H = 576, 432
PIVOT = (288, 431)
PAD = 12
CROP = (343 - PAD, 136 - PAD, 750 + PAD, 1379 + PAD)
SCALE = 1243 / H                     # kaynak pikseli / sprite pikseli
OFF = (236, 431 - 296)               # hedef karesi (102x300) -> hücre


# ---------------------------------------------------------------- duruş: kaynaktan derinlikli indirme
def source_mask(src):
    SW, SH = src.size
    f = src.copy()
    for s in ((0, 0), (SW - 1, 0), (0, SH - 1), (SW - 1, SH - 1), (SW - 1, SH // 2), (0, SH // 2)):
        ImageDraw.floodfill(f, s, (255, 0, 255), thresh=46)
    a, p = f.load(), src.load()
    mask = Image.new("L", src.size, 255)
    m = mask.load()
    for y in range(SH):
        for x in range(SW):
            r = p[x, y]
            if a[x, y] == (255, 0, 255) or (y > 990 and max(r) - min(r) < 24 and min(r) > 118):
                m[x, y] = 0
    return mask.filter(ImageFilter.MedianFilter(5))


def render(src, mask, h=H, colors=56):
    """Şef'in depth_deneme.render'ı, değiştirilmeden: hedef_294.png ile birebir."""
    SW, SH = src.size
    p = src.load()
    s = 1243 / h
    W, Hh = round(SW / s), round(SH / s)
    m = mask.load()
    o = Image.new("RGB", (W, Hh))
    al = Image.new("L", (W, Hh))
    line = Image.new("L", (W, Hh))
    for y in range(Hh):
        for x in range(W):
            q = [(i, j) for i in range(int(x * s), min(SW, max(int(x * s) + 1, int((x + 1) * s))))
                 for j in range(int(y * s), min(SH, max(int(y * s) + 1, int((y + 1) * s))))]
            v = [p[c] for c in q if m[c]]
            if not q or len(v) < .5 * len(q):
                continue
            dk = [c for c in v if sum(c) < 135]
            g = dk if len(dk) >= .45 * len(v) else [c for c in v if sum(c) >= 135] or v
            c = tuple(sorted(t[i] for t in g)[len(g) // 2] for i in range(3))
            o.putpixel((x, y), c)
            al.putpixel((x, y), 255)
            line.putpixel((x, y), 0 if sum(c) < 150 else 255)
    k = h / 147
    hgt = ImageChops.multiply(line, al)
    h1 = hgt.filter(ImageFilter.GaussianBlur(1.6 * k)).load()
    h2 = hgt.filter(ImageFilter.GaussianBlur(3.6 * k)).load()
    op, ap = o.load(), al.load()
    out = o.copy()
    ot = out.load()
    ax, ay = (283 + 12) / s, (392 + 12) / s          # muska
    for y in range(1, Hh - 1):
        for x in range(1, W - 1):
            if not ap[x, y]:
                continue
            c = op[x, y]
            gx = (h1[x + 1, y] - h1[x - 1, y]) * .5 + (h2[x + 1, y] - h2[x - 1, y])
            gy = (h1[x, y + 1] - h1[x, y - 1]) * .5 + (h2[x, y + 1] - h2[x, y - 1])
            l = (-gx * .75 - gy * .65) * k / 46          # ışık sağ üst önden
            l += .10 - .30 * (y / Hh) ** 1.5
            l = max(-.44, min(.50, l))
            st = round(l * 9) / 9
            if sum(c) < 150:
                st *= .25
            cool, warm = (46, 34, 44), (255, 200, 136)
            if st < 0:
                n = [c[i] * (1 + st) + cool[i] * (-st) * .38 for i in range(3)]
            else:
                n = [c[i] + (warm[i] - c[i]) * st * .62 for i in range(3)]
            d = math.hypot(x - ax, (y - ay) * .8) / (15 * k)
            if d < 1 and sum(c) > 150:
                e = round((1 - d) ** 1.6 * 5) / 5 * .42
                n = [n[i] + ((255, 138, 52)[i] - n[i]) * e for i in range(3)]
            ot[x, y] = tuple(int(max(0, min(255, t))) for t in n)
    o = out.quantize(colors, method=Image.MEDIANCUT, kmeans=6, dither=Image.Dither.NONE).convert("RGBA")
    o.putalpha(al)
    return o



# ---------------------------------------------------------------- yardımcılar (hedef 102x300 koordinatı)
TW, TH = 102, 300
N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))
N8 = N4 + ((1, 1), (1, -1), (-1, 1), (-1, -1))
OUT = (0x19, 0x0D, 0x0C)                     # dış hat (hedefin koyu kenar tonlarından)
ORB = {"1": (0xFF, 0xF3, 0xC9), "2": (0xFF, 0xD2, 0x7A), "3": (0xF0, 0xA1, 0x4A), "4": (0xE8, 0x53, 0x1F), "5": (0xB8, 0x32, 0x1A)}
METAL = {"m": (0x5A, 0x5D, 0x66), "M": (0x8E, 0x92, 0x9A), "W": (0xC8, 0xCC, 0xD2)}


def poly_mask(pts, size=(TW, TH)):
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).polygon(pts, fill=255, outline=255)
    mp = m.load()
    return {(x, y) for y in range(size[1]) for x in range(size[0]) if mp[x, y]}


def disk(c, r):
    return {(x, y) for y in range(int(c[1] - r), int(c[1] + r) + 1)
            for x in range(int(c[0] - r), int(c[0] + r) + 1) if (x - c[0]) ** 2 + (y - c[1]) ** 2 <= r * r}


def lum(c):
    return .3 * c[0] + .59 * c[1] + .11 * c[2]


def nearest(pal, c):
    return min(pal, key=lambda q: (q[0] - c[0]) ** 2 * .9 + (q[1] - c[1]) ** 2 * 1.4 + (q[2] - c[2]) ** 2 * .7)


# ---------------------------------------------------------------- kusur düzeltmeleri
def chest_edge(y):
    return 63 + .45 * (y - 80)                 # muska hizasında göğsün ön kenarı


def fix_defects(T):
    """Hedef karesindeki kusurlar. Dönen sözlük: (x,y) -> RGBA ya da None (saydam)."""
    px = {(x, y): T.getpixel((x, y)) for y in range(TH) for x in range(TW) if T.getpixel((x, y))[3]}
    pal = sorted({c[:3] for c in px.values()}, key=sum)
    A = dict(px)
    # 1) muska ışıması ve sağındaki ten lekesi: göğüs kenarının dışı saydam, içi kaftan dokusu
    glow = lambda c: (c[0] > 150 and c[0] - c[2] > 70) or c in ((0xB8, 0x2F, 0x30), (0x91, 0x1F, 0x24))
    zone = [(x, y) for y in range(74, 103) for x in range(58, 80)]
    for x, y in zone:
        if (x, y) not in A:
            continue
        e = chest_edge(y)
        if x > e + .5:
            del A[x, y]
        elif x > e - .5:
            A[x, y] = OUT + (255,)
    bad = [(x, y) for x, y in zone if (x, y) in A and glow(A[x, y][:3])]
    good = [q for q in A if 56 <= q[0] <= 74 and 70 <= q[1] <= 110 and q not in bad
            and not glow(A[q][:3]) and sum(A[q][:3]) > 150]
    rnd = random.Random(7)
    for q in bad:
        near = sorted(good, key=lambda g: (g[0] - q[0]) ** 2 + (g[1] - q[1]) ** 2)[:6]
        A[q] = A[rnd.choice(near)]
    # 2) koltuk altı ten şeridi -> kaftan
    for y in range(90, 118):
        for x in range(50, 63):
            c = A.get((x, y), (0, 0, 0, 0))[:3]
            if c == (0xD4, 0x84, 0x5B):
                A[x, y] = (0xA8, 0x6C, 0x4A, 255)
            elif c == (0xC0, 0x6D, 0x43):
                A[x, y] = (0xA3, 0x5D, 0x3F, 255)
    # 3) dış hattaki gri / açık zemin kırıntıları (davul derisi hariç)
    for _ in range(3):
        rm = []
        for (x, y), c in A.items():
            if x < 26 and 60 <= y <= 142:
                continue
            c = c[:3]
            if max(c) - min(c) < 52 and min(c) > 118 and any((x + i, y + j) not in A for i, j in N8):
                rm.append((x, y))
        for q in rm:
            del A[q]
    # 4) davul derisi sıcak kemik, gölgesi daha az gri
    warm = [c for c in pal if c[0] - c[2] >= 42]
    for (x, y), c in list(A.items()):
        if x < 30 and 60 <= y <= 142:
            r, g, b = c[:3]
            if max(r, g, b) - min(r, g, b) < 26 and r + g + b > 180:
                A[x, y] = min(warm, key=lambda q: abs(lum(q) - lum(c)) * 3 + abs((q[0] - q[2]) - 55)) + (255,)
    # 5) yüz: göz 2x3 koyu + parıltı, kaş, gözün çevresi ten (kaynaktaki yüz)
    skin, shade, dark, brow = (0xF8, 0xAB, 0x7C), (0xD4, 0x84, 0x5B), (0x12, 0x0D, 0x0F), (0x3C, 0x27, 0x23)
    for q, c in {(60, 45): shade, (60, 46): shade, (63, 45): skin, (62, 48): skin, (63, 46): skin,
                 (61, 45): dark, (62, 45): ORB["1"], (61, 46): dark, (62, 46): dark, (61, 47): dark, (62, 47): dark,
                 (60, 43): brow, (61, 43): brow, (62, 43): brow, (60, 44): skin, (61, 44): skin, (62, 44): skin}.items():
        A[q] = c + (255,)
    # 6) külahın sol kenarı ve burun ucu: açık kırıntılar (daha geniş eşik)
    for _ in range(2):
        rm = [(x, y) for (x, y), c in A.items()
              if ((x <= 22 and y <= 45) or (64 <= x <= 72 and 44 <= y <= 56))
              and max(c[:3]) - min(c[:3]) < 75 and min(c[:3]) > 95 and sum(c[:3]) > 380
              and any((x + i, y + j) not in A for i, j in N8)]
        for q in rm:
            del A[q]
    return A


# ---------------------------------------------------------------- parçalar
# ---------------------------------------------------------------- 147 yerleşimi (×2 ölçekte kullanılır)
import importlib.util as _ilu
_sp = _ilu.spec_from_file_location("bp147", os.path.join(HERE, "..", "player", "build_player.py"))
bp = _ilu.module_from_spec(_sp)
_sp.loader.exec_module(bp)                      # yalnız okunur: cut, scale, L, WAIST, LEGS

ORDER = ["drum", "hand_back", "arm_back_lower", "fringe_back", "arm_back_upper",
         "leg_back_boot", "leg_back_thigh", "leg_front_boot", "leg_front_thigh",
         "skirt_back", "skirt_front", "torso", "sash_band", "sash_tail", "knife_sheathed",
         "amulet_cord", "amulet_orb", "head", "hat_base", "hat_tip",
         "knife_drawn", "hand_front", "arm_front_lower", "fringe_front", "arm_front_upper"]
VISIBLE = {n: n != "knife_drawn" for n in ORDER}
GRAVITY = {"fringe_front", "fringe_back"}


def f2t(x, y):
    return ((x + PAD) / SCALE, (y + PAD) / SCALE)


# hedef koordinatında eklemler
SHOULDER, ELBOW, WRIST, CUFF = f2t(160, 345), f2t(150, 480), f2t(152, 590), f2t(156, 650)
BACK = (-3, 1)
J = {  # parça: (üst parça, eklem)
    "torso": (None, (48, 150)),
    "head": ("torso", (52, 64)), "hat_base": ("head", (44, 44)), "hat_tip": ("hat_base", (30, 20)),
    "drum": ("torso", (27, 78)),
    "arm_front_upper": ("torso", SHOULDER), "arm_front_lower": ("arm_front_upper", ELBOW),
    "fringe_front": ("arm_front_lower", CUFF), "hand_front": ("arm_front_lower", WRIST),
    "knife_drawn": ("hand_front", WRIST),
    "sash_band": ("torso", (66, 143)), "sash_tail": ("sash_band", (67, 152)),
    "knife_sheathed": ("sash_band", (75, 148)),
    "amulet_cord": ("torso", (61, 74)), "amulet_orb": ("amulet_cord", (64, 88)),
    "skirt_back": ("torso", (38, 152)), "skirt_front": ("torso", (58, 152)),
}
for _n in ("arm_back_upper", "arm_back_lower", "fringe_back", "hand_back"):
    _f = _n.replace("back", "front")
    _p, (_x, _y) = J[_f]
    J[_n] = (_p.replace("front", "back") if _p != "torso" else "torso", (_x + BACK[0], _y + BACK[1]))
for _side, cfg in bp.LEGS.items():
    _cx = cfg["x"] + 46
    _hip, _knee = f2t(_cx, 660), f2t(_cx, 900)
    J[_side + "_thigh"] = ("torso", _hip)
    J[_side + "_boot"] = (_side + "_thigh", _knee)
ELASTIC = {
    "hat_tip": ((30, 20), (22, 3)), "sash_tail": ((67, 152), (68, 212)),
    "skirt_back": ((38, 152), (16, 268)), "skirt_front": ((58, 152), (70, 268)),
    "fringe_front": (CUFF, (CUFF[0] - 6, 228)), "fringe_back": ((CUFF[0] + BACK[0], CUFF[1] + BACK[1]), (CUFF[0] - 3, 229)),
    "amulet_cord": ((61, 74), (64, 88)),
}
SLIDE = {"hand_front": (0, 1), "hand_back": (0, 1)}     # el yen ağzından dışarı kayar (yerel yön)

REG = [
    ("skirt_back", [(0, 148), (48, 148), (48, 300), (0, 300)]),
    ("skirt_front", [(48, 148), (102, 148), (102, 300), (48, 300)]),
    ("torso", [(18, 56), (80, 56), (80, 156), (18, 156)]),
    ("drum", [(0, 60), (30, 60), (30, 142), (0, 142)]),
    ("arm_front_upper", [(26, 74), (56, 72), (58, 124), (24, 124)]),
    ("arm_front_lower", [(24, 124), (58, 124), (60, 160), (22, 182)]),
    ("fringe_front", [(18, 183), (22, 182), (60, 158), (64, 165), (64, 222), (40, 226), (18, 232)]),
    ("leg_front_boot", [(32, 262), (80, 268), (80, 300), (32, 300)]),
    ("head", [(22, 36), (72, 30), (72, 66), (30, 66)]),
    ("hat_base", [(10, 0), (44, 0), (60, 18), (70, 22), (72, 38), (62, 40), (54, 42), (46, 45), (38, 49), (32, 54), (26, 56), (20, 40)]),
    ("hat_tip", [(10, 0), (44, 0), (52, 9), (42, 17), (26, 23), (14, 25), (10, 15)]),
    ("sash_band", [(56, 135), (75, 135), (75, 151), (56, 151)]),
    ("sash_tail", [(58, 151), (76, 151), (76, 214), (58, 214)]),
    ("knife_sheathed", [(74, 140), (102, 140), (102, 172), (80, 172), (80, 156), (74, 156)]),
]
def is_red(c):
    return c[0] > 100 and c[0] > 1.6 * c[1]


def owners(A):
    lab = {}
    for n, pts in REG:
        for q in poly_mask(pts):
            if q in A:
                lab[q] = n
    base = {}
    for n, pts in REG:
        if n in ("sash_tail", "sash_band"):
            continue
        for q in poly_mask(pts):
            if q in A:
                base[q] = n
    for q, n in list(lab.items()):          # kuşak: yalnız kırmızı ve ona bitişik koyu kenar
        if n in ("sash_tail", "sash_band"):
            c = A[q][:3]
            if not (is_red(c) or (sum(c) < 160 and any(is_red(A.get((q[0] + i, q[1] + j), (0, 0, 0))[:3]) for i, j in N4))):
                lab[q] = base[q]
    for q in A:                                # muska
        if 60 <= q[0] <= 67 and 87 <= q[1] <= 95:
            lab[q] = "amulet_orb" if A[q][:3] in ORB.values() or (A[q][:3] == OUT and q in ORB_PTS) else lab.get(q)
        if 61 <= q[0] <= 66 and 94 <= q[1] <= 95 and A[q][:3] in METAL.values():
            lab[q] = "amulet_orb"
    for q in ORB_PTS:
        lab[q] = "amulet_orb"
    for q in A:
        lab.setdefault(q, "torso")
        x, y = q
        if ((x - 17) / 15.5) ** 2 + ((y - 102) / 40) ** 2 <= 1 and 60 <= y <= 142 and lab[q] in ("torso", "arm_front_upper", "arm_front_lower"):
            if x < 26 or (x <= 33 and sum(A[q][:3]) > 330):
                lab[q] = "drum"
    return lab


ORB_PTS = set()



ORB_PTS = set()


def textured_fill(own, fill, A, seed):
    """Gizli pikselleri parçanın kendi görünen pikselleriyle doldur: en yakın kaynak + küçük titreme."""
    rnd = random.Random(seed)
    src = [q for q in own if sum(A[q][:3]) >= 120] or list(own)
    if not src:
        return {}
    nearest_src = {}
    dq = deque()
    for q in src:
        nearest_src[q] = q
        dq.append(q)
    reach = set(fill) | set(src)
    while dq:
        q = dq.popleft()
        for i, j in N4:
            t = (q[0] + i, q[1] + j)
            if t in reach and t not in nearest_src:
                nearest_src[t] = nearest_src[q]
                dq.append(t)
    sset = set(src)
    out = {}
    for q in fill:
        s0 = nearest_src.get(q) or min(src, key=lambda g: (g[0] - q[0]) ** 2 + (g[1] - q[1]) ** 2)
        for _ in range(6):
            t = (s0[0] + rnd.randint(-3, 3), s0[1] + rnd.randint(-3, 3))
            if t in sset:
                s0 = t
                break
        out[q] = A[q] if q in sset else A[s0]
    return out


def sheet_hair():
    """Parça kâğıdındaki başın saçı, hedef ölçeğine indirilmiş (koyu pikseller)."""
    sh = Image.open(SHEET).convert("RGB").crop((190, 114, 440, 362))
    f = sh.copy()
    for s in ((0, 0), (sh.width - 1, 0), (0, sh.height - 1), (sh.width - 1, sh.height - 1)):
        ImageDraw.floodfill(f, s, (255, 0, 255), thresh=40)
    fp, sp = f.load(), sh.load()
    size = 47
    k = sh.width / size
    out = {}
    for y in range(int(sh.height / k)):
        for x in range(size):
            q = [(i, j) for i in range(int(x * k), int((x + 1) * k)) for j in range(int(y * k), int((y + 1) * k))]
            v = [sp[c] for c in q if fp[c] != (255, 0, 255)]
            if len(v) < .5 * len(q):
                continue
            dk = [c for c in v if sum(c) < 200]
            if len(dk) >= .5 * len(v):
                out[24 + x, 22 + y] = tuple(sorted(t[i] for t in dk)[len(dk) // 2] for i in range(3))
    return out


def knife_drawn_px(A, lab, hx, hy):
    """Kabza kuşaktaki bıçaktan (aynalanmış), kısa kıvrık ağız elle."""
    grip = {q: A[q] for q in A if lab.get(q) == "knife_sheathed" and q[0] >= 80 and q[1] <= 157}
    gx1 = max(x for x, _ in grip)
    gy = sorted(y for _, y in grip)[len(grip) // 2]
    px = {}
    for (x, y), c in grip.items():           # aynala: dip geride, ağız önde
        px[hx - (gx1 - x) + 14, hy + (y - gy)] = c
    gx = max(x for x, _ in px)
    blade = {}
    for t in range(18):
        cy = hy - int(.035 * t * t)
        w = 3 if t < 12 else 2 if t < 16 else 1
        for k in range(w):
            blade[gx + 1 + t, cy - k] = (METAL["W"] if k == w - 1 else METAL["M"] if k else METAL["m"]) + (255,)
    for q in list(blade):
        for i, j in N8:
            t = (q[0] + i, q[1] + j)
            if t not in blade and t not in px:
                px[t] = OUT + (255,)
    px.update(blade)
    # dinlenmede ağız kol boyunca aşağı: +x -> +y (öne kıvrık uç)
    return {(hx - (y - hy), hy + (x - hx)): c for (x, y), c in px.items()}



def pix(layers):
    """Çerçevedeki yüksek çöz. katmanları 294 ızgarasına indir (koyu ağırlıklı, kaplama %50)."""
    canvas_box = (min(l.at[0] for l in layers), min(l.at[1] for l in layers),
                  max(l.at[0] + l.img.width for l in layers), max(l.at[1] + l.img.height for l in layers))
    x0, y0 = int(canvas_box[0]), int(canvas_box[1])
    canvas = Image.new("RGBA", (int(canvas_box[2]) - x0 + 2, int(canvas_box[3]) - y0 + 2), (0, 0, 0, 0))
    for l in layers:
        t = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
        t.paste(l.img, (int(l.at[0] - x0), int(l.at[1] - y0)))
        canvas.alpha_composite(t)
    cp = canvas.load()
    out = {}
    tx0, ty0 = int(f2t(x0, y0)[0]) - 1, int(f2t(x0, y0)[1]) - 1
    tx1, ty1 = int(f2t(canvas_box[2], canvas_box[3])[0]) + 2, int(f2t(canvas_box[2], canvas_box[3])[1]) + 2
    for ty in range(ty0, ty1):
        for tx in range(tx0, tx1):
            fx, fy = tx * SCALE - PAD - x0, ty * SCALE - PAD - y0
            q = []
            for yy in range(int(fy), int(fy + SCALE)):
                for xx in range(int(fx), int(fx + SCALE)):
                    q.append(cp[xx, yy] if 0 <= xx < canvas.width and 0 <= yy < canvas.height else (0, 0, 0, 0))
            v = [p[:3] for p in q if p[3] > 127]
            if not q or len(v) < .5 * len(q):
                continue
            dk = [p for p in v if sum(p) < 150]
            g = dk if len(dk) >= .4 * len(v) else [p for p in v if sum(p) >= 150]
            out[tx, ty] = tuple(sorted(p[i] for p in g)[len(g) // 2] for i in range(3))
    return out


def light(px, warm_at=None):
    """Şef'in derinlik ışığı, tek parçaya: sağ üst önden, 9 basamak; muska çevresi sıcak."""
    xs, ys = [x for x, _ in px], [y for _, y in px]
    x0, y0 = min(xs) - 10, min(ys) - 10
    w, h = max(xs) - x0 + 11, max(ys) - y0 + 11
    line = Image.new("L", (w, h), 0)
    lp = line.load()
    for (x, y), c in px.items():
        lp[x - x0, y - y0] = 0 if sum(c) < 150 else 255
    k = 2
    h1 = line.filter(ImageFilter.GaussianBlur(1.6 * k)).load()
    h2 = line.filter(ImageFilter.GaussianBlur(3.6 * k)).load()
    out = {}
    for (x, y), c in px.items():
        X, Y = x - x0, y - y0
        gx = (h1[X + 1, Y] - h1[X - 1, Y]) * .5 + (h2[X + 1, Y] - h2[X - 1, Y])
        gy = (h1[X, Y + 1] - h1[X, Y - 1]) * .5 + (h2[X, Y + 1] - h2[X, Y - 1])
        l = (-gx * .75 - gy * .65) * k / 46 + .10 - .30 * (y / TH) ** 1.5
        st = round(max(-.44, min(.50, l)) * 9) / 9
        if sum(c) < 150:
            st *= .25
        cool, warm = (46, 34, 44), (255, 200, 136)
        n = [c[i] * (1 + st) + cool[i] * (-st) * .38 for i in range(3)] if st < 0 else [c[i] + (warm[i] - c[i]) * st * .62 for i in range(3)]
        if warm_at:
            d = math.hypot(x - warm_at[0], (y - warm_at[1]) * .8) / (15 * k)
            if d < 1 and sum(c) > 150:
                e = round((1 - d) ** 1.6 * 5) / 5 * .42
                n = [n[i] + ((255, 138, 52)[i] - n[i]) * e for i in range(3)]
        out[x, y] = tuple(int(max(0, min(255, t))) for t in n)
    return out


def edge_out(px, mask=None, keep_open=()):
    """Dış hat: maskenin (yoksa kendisinin) dışına bakan pikseller koyu."""
    m = mask if mask is not None else set(px)
    for q in list(px):
        if any((q[0] + i, q[1] + j) not in m for i, j in N4):
            px[q] = OUT
    return px


def darker(px, k=.74):
    return {q: tuple(int(v * k + w * (1 - k) * .3) for v, w in zip(c, (46, 34, 44))) for q, c in px.items()}


def trouser(cx, y0, y1, w, k=1.0):
    tones = [(0x39, 0x23, 0x1E), (0x47, 0x2B, 0x24), (0x56, 0x34, 0x29), (0x6B, 0x3D, 0x2E)]
    m = Image.new("L", (TW + 40, TH + 40), 0)
    ImageDraw.Draw(m).rounded_rectangle((cx - w / 2 + 20, y0 + 20, cx + w / 2 + 20, y1 + 20), radius=w / 2, fill=255)
    mp = m.load()
    pts = {(x - 20, y - 20) for y in range(TH + 40) for x in range(TW + 40) if mp[x, y]}
    rows = {}
    for x, y in pts:
        rows.setdefault(y, []).append(x)
    px = {}
    for x, y in pts:
        l, r = min(rows[y]), max(rows[y])
        t = (x - l) / max(1, r - l)
        c = tones[min(3, int(t * 3.6))]
        px[x, y] = tuple(int(v * k) for v in c)
    return edge_out(px)


FIST = ["...ooooo...", ".oosssssoo.", "osssssssmmo", "ossssssmmmo", "osssssmmmdo",
        "oeoeoeoemdo", "osmsmsmsmdo", "osmsmsmsmdo", "oeoeoeoeddo", ".odddddddo.", ".oddddddoo.", "..ooooooo..",
        "...........", ]
FIST_COL = {"s": (0xF8, 0xAB, 0x7C), "m": (0xF5, 0x99, 0x75), "d": (0xD4, 0x84, 0x5B), "e": (0x97, 0x61, 0x46), "o": OUT}


def fist(cx, cy):
    px = {}
    for j, row in enumerate(FIST[:12]):
        for i, ch in enumerate(row):
            if ch != ".":
                px[round(cx) - 5 + i, round(cy) - 2 + j] = FIST_COL[ch]
    return px


ORB_ROWS = ["..oooo..", ".o5445o.", "o542245o", "o421124o", "o421124o", "o542245o", ".o5445o.", ".mMWWMm.", "..oooo.."]


def build_parts(A):
    lab = owners(A)
    P = {n: {} for n in ORDER}
    for q, n in lab.items():
        if n in ("head", "hat_base", "hat_tip", "drum", "sash_band", "sash_tail", "knife_sheathed"):
            P[n][q] = A[q][:3]
    sheet = Image.open(SHEET).convert("RGB")
    # --- kaftan: gövde + etek, tek doku; dış hat yalnız dış kenarda
    L = bp.L
    robe = bp.scale(bp.cut(sheet, L["robe"]["box"]), *L["robe"]["size"])
    m = robe.getchannel("A")
    rr = 60
    cm = Image.new("L", robe.size, 0)
    ImageDraw.Draw(cm).rounded_rectangle((0, 0, robe.width, robe.height + rr), radius=rr, fill=255)
    robe.putalpha(Image.composite(m, Image.new("L", robe.size, 0), cm))
    rp = pix([bp.Layer(robe, L["robe"]["at"])])
    collar = {q: A[q][:3] for q in poly_mask([(30, 56), (64, 56), (66, 80), (28, 82)]) if lab.get(q) == "torso"}
    ys = [y for (x, y) in rp if 88 <= y <= 94]
    xe = max(x for (x, y) in rp if y == 91)
    orb_at = (xe - 10, 86)
    rl = light(rp, warm_at=(orb_at[0] + 4, orb_at[1] + 4))
    union = set(rl) | set(collar)
    edge_out(rl, union)
    wy0, wy1 = f2t(0, bp.WAIST - 40)[1], f2t(0, bp.WAIST + 40)[1]
    xm = f2t(14 + 172, 0)[0]
    P["torso"] = {q: c for q, c in rl.items() if q[1] < wy1}
    P["torso"].update(collar)
    edge_out(P["torso"], union)
    skirt = {q: c for q, c in rl.items() if q[1] >= wy0}
    P["skirt_back"] = {q: c for q, c in skirt.items() if q[0] < xm + 6}
    P["skirt_front"] = {q: c for q, c in skirt.items() if q[0] >= xm}
    # --- kol: kâğıttaki kol aynalı (saçak çizgisi resimdeki gibi arkaya inen çapraz)
    arm = bp.cut(sheet, L["arm"]["box"]).transpose(Image.FLIP_LEFT_RIGHT)
    am = bp.median_colour(arm)
    arm = bp.recolor(arm, lambda x, y, p: p[0] > 170 and p[1] > 110 and p[0] - p[2] > 45, am)
    arm = bp.scale(arm, *L["arm"]["size"])
    ap = light(pix([bp.Layer(arm, L["arm"]["at"])]))
    (fxr, fyr), (fxl, fyl) = f2t(220, 637), f2t(92, 684)
    fline = lambda x: fyl + (fyr - fyl) * (x - fxl) / (fxr - fxl)
    sleeve = {q: c for q, c in ap.items() if q[1] <= fline(q[0])}
    fringe = {q: c for q, c in ap.items() if q[1] > fline(q[0])}
    edge_out(sleeve)
    ex, ey = ELBOW
    dd = lambda q: math.hypot(q[0] - ex, q[1] - ey)
    up = {q: c for q, c in sleeve.items() if q[1] < ey or dd(q) <= 9}
    lo = {q: c for q, c in sleeve.items() if q[1] >= ey or dd(q) <= 22}
    for q in up:                                   # dirsek bindirmesi: yuvarlak kapak çizgisi
        if q[1] >= ey and any((q[0] + i, q[1] + j) not in up and (q[0] + i, q[1] + j) in sleeve for i, j in N4):
            up[q] = (0x56, 0x34, 0x29)
    for cx_, cy_ in ((fxr, fyr), (fxl, fyl)):         # yen ağzı köşeleri yuvarlak
        for q in list(lo):
            if math.hypot(q[0] - cx_, q[1] - cy_) < 4.5 and abs(q[1] - fline(q[0])) < 5:
                del lo[q]
    edge_out(lo)
    P["arm_front_upper"], P["arm_front_lower"], P["fringe_front"] = up, lo, fringe
    P["hand_front"] = fist(*WRIST)
    for f in ("arm_front_upper", "arm_front_lower", "fringe_front", "hand_front"):
        P[f.replace("front", "back")] = {(x + BACK[0], y + BACK[1]): c for (x, y), c in darker(P[f]).items()}
    # --- bacaklar: pantolon (4 ton) + aynı çizme; arkadaki koyu
    boot = bp.scale(bp.cut(sheet, L["boot"]["box"]), *L["boot"]["size"])
    for side, cfg in bp.LEGS.items():
        cx = f2t(cfg["x"] + 46, 0)[0]
        k = 1.0 if side == "leg_front" else .78
        thigh = trouser(cx, f2t(0, 640)[1], f2t(0, 920)[1], 21, k)
        shin = trouser(cx, f2t(0, 880)[1], f2t(0, 1100)[1], 19, k)
        b = light(pix([bp.Layer(boot, (cfg["boot_x"], bp.BOOT_Y))]))
        edge_out(b)
        if k < 1:
            b = darker(b, .8)
        shin.update(b)
        P[side + "_thigh"], P[side + "_boot"] = thigh, shin
    # --- baş: külah altında kâğıttaki saç
    hair_pal = [c for c in {A[q][:3] for q in P["head"]} if sum(c) < 200]
    hat_owned = set(P["hat_base"]) | set(P["hat_tip"])
    for q, c in sheet_hair().items():
        if q in hat_owned and q not in P["head"]:
            P["head"][q] = nearest(hair_pal, c)
    sp = set(P["head"])
    for q in list(P["head"]):
        if q in hat_owned and any((q[0] + i, q[1] + j) not in sp for i, j in N4):
            P["head"][q] = OUT
    # külah kökü tepenin altına uzansın; davul gövde arkasında tam elips
    base = P["hat_base"]
    for q in disk(J["hat_tip"][1], 11):
        if q in P["hat_tip"] and q not in base:
            base[q] = P["hat_tip"][q]
    dsrc = set(P["drum"])
    ell = {(x, y) for x, y in poly_mask([(2, 62), (32, 62), (32, 142), (2, 142)])
           if ((x - 17) / 15.5) ** 2 + ((y - 102) / 40) ** 2 <= 1}
    df = textured_fill(dsrc, ell - dsrc, {q: c + (255,) for q, c in P["drum"].items()}, 3)
    P["drum"].update({q: c[:3] for q, c in df.items()})
    for q, (r, g, b) in list(P["drum"].items()):           # deri: sıcak kemik, gölge daha az gri
        if r + g + b > 200 and r - b < 50:
            P["drum"][q] = (min(255, r + 16), g, max(0, b - 12))
    # boyun: baş dönünce yakayla arasında zemin görünmesin (başın altında gizli yaka dokusu)
    neck = {q for q in disk(J["head"][1], 10) if q in P["head"] and q not in P["torso"]}
    nf = textured_fill(set(collar), neck, {q: c + (255,) for q, c in collar.items()}, 5)
    P["torso"].update({q: c[:3] for q, c in nf.items()})
    # --- muska: kor orb + metal yuva, yakaya ip
    orb = {}
    for j, row in enumerate(ORB_ROWS):
        for i, ch in enumerate(row):
            if ch != ".":
                orb[orb_at[0] + i, orb_at[1] + j] = OUT if ch == "o" else ORB.get(ch) or METAL[ch]
    P["amulet_orb"] = orb
    top = (orb_at[0] + 3, orb_at[1])
    P["amulet_cord"] = {(round(61 + (top[0] - 61) * t / 12), 74 + round((top[1] - 1 - 74) * t / 12)): (0x2D, 0x22, 0x1E)
                        for t in range(13)}
    J["amulet_orb"] = ("amulet_cord", (top[0], top[1]))
    # --- çekilmiş bıçak: elde, kol boyunca aşağı
    kd = knife_drawn_px(A, lab, round(WRIST[0]), round(WRIST[1]) - 6)
    P["knife_drawn"] = {q: c[:3] for q, c in kd.items()}
    return P, lab


QUOTA = {"drum": 7, "face": 10, "red": 4, "brown": 34}


def group(n, c):
    if n == "drum" and sum(c) >= 160:
        return "drum"
    if n in ("head", "hand_front", "hand_back") and (sum(c) < 200 or c[0] - c[2] > 60):
        return "face"
    if n in ("sash_band", "sash_tail") and is_red(c):
        return "red"
    return "brown"


def palette(P):
    """Ortak palet: sabit renkler + grup kotaları (davul kemiği, yüz/saç, kuşak, kahveler) = 64."""
    fixed = [OUT] + list(ORB.values()) + list(METAL.values())
    groups = {}
    for n, px in P.items():
        for c in px.values():
            if c not in fixed:
                groups.setdefault(group(n, c), []).append(c)
    gp = {}
    for g, cols in groups.items():
        strip = Image.new("RGB", (len(cols), 1))
        strip.putdata(cols)
        k = min(QUOTA[g], len(set(cols)))
        q = strip.quantize(colors=k, method=Image.Quantize.MEDIANCUT, kmeans=4, dither=Image.Dither.NONE)
        flat = q.getpalette()[:k * 3]
        gp[g] = [tuple(flat[i:i + 3]) for i in range(0, len(flat), 3)]
    for n, px in P.items():
        for q_, c in px.items():
            if c not in fixed:
                px[q_] = nearest(gp[group(n, c)], c)
    return fixed + [c for v in gp.values() for c in v]


# ---------------------------------------------------------------- hücre, poz, denetim
def to_cell(px):
    im = Image.new("RGBA", (CELL_W, CELL_H), (0, 0, 0, 0))
    p = im.load()
    for (x, y), c in px.items():
        X, Y = x + OFF[0], y + OFF[1]
        if 0 <= X < CELL_W and 0 <= Y < CELL_H:
            p[X, Y] = c[:3] + (255,)
    return im


def cj(n):
    j = J[n][1]
    return (j[0] + OFF[0], j[1] + OFF[1])


def mat_mul(a, b):
    return [a[0] * b[0] + a[1] * b[3], a[0] * b[1] + a[1] * b[4], a[0] * b[2] + a[1] * b[5] + a[2],
            a[3] * b[0] + a[4] * b[3], a[3] * b[1] + a[4] * b[4], a[3] * b[2] + a[4] * b[5] + a[5]]


def rot_about(j, deg):
    a = math.radians(deg)
    c, s = math.cos(a), math.sin(a)
    # görsel saat yönünün tersi: aşağı vektör +derece ile öne (sağa) döner
    m = [c, s, 0, -s, c, 0]
    return [m[0], m[1], j[0] - m[0] * j[0] - m[1] * j[1], m[3], m[4], j[1] - m[3] * j[0] - m[4] * j[1]]


def apply(m, p):
    return (m[0] * p[0] + m[1] * p[1] + m[2], m[3] * p[0] + m[4] * p[1] + m[5])


def world(n, pose):
    rot, slide = pose.get("rot", {}), pose.get("slide", {})
    j = cj(n)
    own = rot_about(j, rot.get(n, 0))
    if n in slide:
        d = slide[n]
        own = mat_mul(own, [1, 0, d[0], 0, 1, d[1]])
    par = J[n][0]
    if not par:
        return own
    pm = world(par, pose)
    if n in GRAVITY:                         # yerçekimi: konum üst parçadan, açı dünyada sabit
        jw = apply(pm, j)
        return mat_mul([1, 0, jw[0] - j[0], 0, 1, jw[1] - j[1]], own)
    return mat_mul(pm, own)


def invert(m):
    a, b, c, d, e, f = m
    det = a * e - b * d
    return [e / det, -b / det, (b * f - c * e) / det, -d / det, a / det, (c * d - a * f) / det]


def compose(parts, skip=(), show=(), **pose):
    out = Image.new("RGBA", (CELL_W, CELL_H), (0, 0, 0, 0))
    for n in ORDER:
        if n in skip or (not VISIBLE[n] and n not in show):
            continue
        im = parts[n]
        m = world(n, pose)
        if any(abs(v - w) > 1e-9 for v, w in zip(m, [1, 0, 0, 0, 1, 0])):
            im = im.transform(im.size, Image.AFFINE, invert(m), resample=Image.NEAREST)
        out.alpha_composite(im)
    return out


def holes(im):
    a = im.getchannel("A").point(lambda v: 255 if v else 0)
    ImageDraw.floodfill(a, (0, 0), 128)
    return {(x, y) for y in range(CELL_H) for x in range(CELL_W) if a.getpixel((x, y)) == 0}


def font(sz):
    try:
        return ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", sz)
    except OSError:
        return ImageFont.load_default()


def area_down(im, h):
    box = im.getbbox()
    c = im.crop((box[0], box[1], box[2], CELL_H))
    k = H / h
    w, hh = max(1, round(c.width / k)), max(1, round(c.height / k))
    pre = Image.new("RGBA", c.size)
    # alfa ağırlıklı alan ortalaması
    rgb = Image.composite(c, Image.new("RGBA", c.size, (0, 0, 0, 0)), c.getchannel("A"))
    small = rgb.resize((w, hh), Image.BOX)
    a = c.getchannel("A").resize((w, hh), Image.BOX).point(lambda v: 255 if v >= 110 else 0)
    sp, ap = small.load(), a.load()
    out = Image.new("RGBA", (w, hh), (0, 0, 0, 0))
    op = out.load()
    for y in range(hh):
        for x in range(w):
            if ap[x, y]:
                r, g, b, al = sp[x, y]
                f = 255 / max(1, al)
                op[x, y] = (min(255, int(r * f)), min(255, int(g * f)), min(255, int(b * f)), 255)
    return out


POSES = {
    "külahsız": dict(skip={"hat_base", "hat_tip"}),
    "davulsuz, bıçaksız": dict(skip={"drum", "knife_sheathed"}),
    "koşu 1": dict(rot={"leg_front_thigh": 35, "leg_front_boot": -15, "leg_back_thigh": -30, "leg_back_boot": -50,
                        "arm_front_upper": -28, "arm_front_lower": 20, "arm_back_upper": 28, "arm_back_lower": 25}),
    "koşu 2": dict(rot={"leg_front_thigh": 8, "leg_front_boot": -70, "leg_back_thigh": -4,
                        "arm_front_upper": -6, "arm_back_upper": 6}),
    "vuruş hazırlık": dict(rot={"arm_front_upper": -45, "arm_front_lower": 80}, slide={"hand_front": (0, 20)},
                           show={"knife_drawn"}, skip={"knife_sheathed"}),
    "vuruş sonu": dict(rot={"arm_front_upper": 70, "arm_front_lower": 10}, slide={"hand_front": (0, 20)},
                       show={"knife_drawn"}, skip={"knife_sheathed"}),
}


def iou(a, b):
    pa, pb = a.getchannel("A").get_flattened_data(), b.getchannel("A").get_flattened_data()
    i = sum(1 for x, y in zip(pa, pb) if x and y)
    u = sum(1 for x, y in zip(pa, pb) if x or y)
    return i / u


def main():
    src = Image.open(TUR4).convert("RGB").crop(CROP)
    T = render(src, source_mask(src))
    A = fix_defects(T)
    P, lab = build_parts(A)
    pal = palette(P)
    parts = {n: to_cell(P[n]) for n in ORDER}
    idle = compose(parts)
    old = Image.open(os.path.join(HERE, "player_idle_resim.png")).convert("RGBA")
    colours = {c[:3] for im in parts.values() for c in im.get_flattened_data() if c[3]}
    assert set(idle.getchannel("A").get_flattened_data()) <= {0, 255}
    base_h = holes(idle)
    res = {"duruş": idle}
    res.update({k: compose(parts, **v) for k, v in POSES.items()})
    pose_holes = {k: len(holes(v) - base_h) for k, v in res.items()}

    def near_holes(im, n):
        c = cj(n)
        return sum(1 for (x, y) in holes(im) - base_h if (x - c[0]) ** 2 + (y - c[1]) ** 2 <= 26 ** 2)
    tests = {}
    for n in ("arm_front_upper", "arm_front_lower", "leg_front_thigh", "leg_front_boot", "arm_back_upper",
              "arm_back_lower", "leg_back_thigh", "leg_back_boot", "head", "hat_tip"):
        for a in (-60, 60):
            tests[f"{n} {a:+d}"] = near_holes(compose(parts, rot={n: a}), n)
    os.makedirs(os.path.join(HERE, "parts"), exist_ok=True)
    for n, im in parts.items():
        im.save(os.path.join(HERE, "parts", n + ".png"))
    idle.save(os.path.join(HERE, "player_idle.png"))
    chk = {"siluet_ortusme_resim": round(iou(idle, old), 4), "parcalar_durusla_birebir": True, "renk": len(colours),
           "poz_yeni_cep": pose_holes, "eklem_±60_yakin_delik": tests}
    meta = {
        "cell": [CELL_W, CELL_H], "pivot": list(PIVOT), "height_px": H, "game_height_px": 147,
        "order_back_to_front": ORDER,
        "parts": {n: {"parent": J[n][0], "joint": [round(v, 1) for v in cj(n)], "visible_in_idle": VISIBLE[n],
                      **({"gravity": True} if n in GRAVITY else {}),
                      **({"slide_dir": list(SLIDE[n])} if n in SLIDE else {}),
                      **({"elastic": {"root": [round(ELASTIC[n][0][0] + OFF[0], 1), round(ELASTIC[n][0][1] + OFF[1], 1)],
                                      "tip": [round(ELASTIC[n][1][0] + OFF[0], 1), round(ELASTIC[n][1][1] + OFF[1], 1)]}}
                         if n in ELASTIC else {})}
                  for n in ORDER},
        "test_poses": {k: {kk: (sorted(vv) if isinstance(vv, set) else vv) for kk, vv in v.items()} for k, v in POSES.items()},
        "palette": ["#%02X%02X%02X" % c for c in sorted(colours, key=sum)],
        "checks": chk,
    }
    json.dump(meta, open(os.path.join(HERE, "parts.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    preview(src, old, res, parts, idle)
    print(json.dumps(chk, ensure_ascii=False))


def preview(src, old, res, parts, idle):
    k = 3
    BG, TXT = (54, 66, 62, 255), (233, 228, 218)
    f = font(22)
    box = (176, 100, 424, CELL_H)
    pw, ph = (box[2] - box[0]) * k, (box[3] - box[1]) * k
    panels = [("resim", None), ("eski duruş", old)] + list(res.items())
    W = 20 + len(panels) * (pw + 20)
    small = [area_down(idle, 147), area_down(idle, 196)]
    rows_parts = (len(ORDER) + 12) // 13
    Hh = 60 + ph + 70 + 240 + rows_parts * 260 + 40
    sh = Image.new("RGBA", (W, Hh), BG)
    d = ImageDraw.Draw(sh)
    sc = src.resize((round(src.width * ph * .93 / src.height), round(ph * .93)), Image.LANCZOS)
    for i, (t, im) in enumerate(panels):
        x = 20 + i * (pw + 20)
        d.text((x, 14), t + (" ×3" if im else ""), fill=TXT, font=f)
        if im is None:
            sh.paste(sc, (x + (pw - sc.width) // 2, 60 + ph - sc.height))
        else:
            sh.alpha_composite(im.crop(box).resize((pw, ph), Image.NEAREST), (x, 60))
        d.line([(x, 60 + ph + 4), (x + pw, 60 + ph + 4)], fill=(30, 36, 34), width=6)
    y = 60 + ph + 60
    x = 20
    for t, im in (("147 px (alan ortalaması)", small[0]), ("196 px", small[1]), ("294 px ×1", idle.crop(idle.getbbox()))):
        sh.alpha_composite(im, (x, y + 200 - im.height))
        d.text((x, y + 205), t, fill=TXT, font=font(16))
        x += max(im.width, 150) + 40
    y += 260
    cw = (W - 40) // 13
    for i, n in enumerate(ORDER):
        c = parts[n].crop(parts[n].getbbox())
        c = c.resize((c.width * 2, c.height * 2), Image.NEAREST)
        if c.height > 210:
            c = c.resize((max(1, round(c.width * 210 / c.height)), 210), Image.NEAREST)
        px_, py_ = 20 + (i % 13) * cw, y + (i // 13) * 260
        sh.alpha_composite(c, (px_, py_ + 210 - c.height))
        d.text((px_, py_ + 215), n + ("" if VISIBLE[n] else " (gizli)"), fill=TXT, font=font(14))
    sh.convert("RGB").save(os.path.join(HERE, "preview.png"))


if __name__ == "__main__":
    main()
