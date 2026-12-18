"""Demirci çırağı, 294 px derinlikli hedef kare (oyunda 147 px gösterilir).

Kaynak: concepts/player_demirci_v2.png, yandan görünüş. Küçültme, ışık ve palet yöntemi
player_hd/build_player_hd.py render() ile aynı (koyu ağırlıklı indirme, sağ üst önden ışık,
9 basamak, 56 renk). Ek olarak kaynakta düz siyah-gri kalan önlük ve pantolon önce dokulu
koyu deri / koyu kahve tona çevrilir ki ışık-gölge onlarda da çalışsın.
Yalnız Pillow. Çalıştır:  python build_demirci.py
"""
import math
import os
import random

from PIL import Image, ImageChops, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "..", "concepts", "player_demirci_yan_v1.png")
BOX = (820, 100, 1740, 2500)         # yandan görünüş (tek figür, 2560x2560)
K = 2348 / 1223                      # bu kaynağın, ilk kaynağa (v2 sayfası) göre ölçeği; aşağıdaki yerler v2 ölçüsünde
H = 294
FIG = 2348                           # kaynakta figür boyu (px)
APRON = (74, 64, 66)                 # koyu deri (soğuk)
PANTS = (88, 60, 50)                 # koyu kahve (eski pantolon paletinin açık ucu)
OUT = (0x19, 0x0D, 0x0C)
KOR = (628, 716)                     # Kor'un kaynaktaki yeri (BOX içinde)
FACE_AT = (51, 32)                   # sabit yüzün sol üst köşesi (kırpılmış 300 px karede)


def noise(size, cell, seed):
    r = random.Random(seed)
    w, h = size[0] // cell + 2, size[1] // cell + 2
    n = Image.new("L", (w, h))
    n.putdata([r.randint(0, 255) for _ in range(w * h)])
    return n.resize(size, Image.BICUBIC)


def source_mask(src):
    W, Hh = src.size
    f = src.copy()
    for s in ((0, 0), (W - 1, 0), (0, Hh - 1), (W - 1, Hh - 1), (W - 1, Hh // 2), (0, Hh // 2), (W - 1, 300), (40, 1700), (W - 1, 1500), (60, 300)):
        ImageDraw.floodfill(f, s, (255, 0, 255), thresh=46)
    a = f.load()
    m = Image.new("L", src.size, 255)
    mp = m.load()
    for y in range(Hh):
        for x in range(W):
            if a[x, y] == (255, 0, 255):
                mp[x, y] = 0
    return m.filter(ImageFilter.MedianFilter(9))


def recolor(src, mask):
    """Düz siyah-gri kumaşı dokulu tona çevirir; is lekesi ekler. Kaynak ölçeğinde."""
    W, Hh = src.size
    p, m = src.load(), mask.load()
    n1, n2 = noise(src.size, 65, 7).load(), noise(src.size, 21, 8).load()
    soot = noise(src.size, 33, 21).load()
    o = src.copy()
    q = o.load()
    kind = Image.new("L", src.size, 0)
    kp = kind.load()
    for Y in range(Hh):
        for X in range(W):
            c = p[X, Y]
            if not m[X, Y]:
                continue
            x, y = X / K, Y / K
            s = sum(c)
            neutral = max(c) - min(c) < 30
            shield = x < 160 and y < 580
            hammer = 205 <= x <= 340 and 735 <= y <= 870 and s > 250
            if neutral and 58 <= s <= 330 and not shield and not hammer:
                apron = y < 560 or (x >= 262 and 590 <= y <= 985)
                base = APRON if apron else PANTS
                f = max(.72, min(1.7, (s / 138) ** .55))
                f *= 1 + (n1[X, Y] - 128) / 128 * .16 + (n2[X, Y] - 128) / 128 * .10
                if not apron:                                  # bacak hacmi: öne doğru açılır
                    f *= .86 + .30 * max(0, min(1, (x - 150) / 170))
                else:
                    f *= .92 + .16 * max(0, min(1, (x - 262) / 80))
                    if soot[X, Y] > 176:                       # is: daha koyu, mat leke
                        f *= .62
                q[X, Y] = tuple(int(max(0, min(255, base[i] * f))) for i in range(3))
                kp[X, Y] = 1 if apron else 2
            elif soot[X, Y] > 186 and s > 250:
                skin = c[0] > 200 and c[1] > 140 and 150 <= x <= 300 and 500 <= y <= 800
                shirt = c[0] > 110 and c[0] - c[2] > 40 and 130 <= x <= 300 and 300 <= y <= 520
                if skin or shirt:
                    q[X, Y] = tuple(int(c[i] * .62 + (40, 34, 36)[i] * .38) for i in range(3))
    # önlük eteği: önde, diz hizasında düz kesim (ince koyu çizgi)
    d = ImageDraw.Draw(o)
    for x in range(int(262 * K), int(330 * K)):
        for y in range(int(986 * K), int(992 * K)):
            if m[x, y] and max(p[x, y]) - min(p[x, y]) < 30 and sum(p[x, y]) < 330:
                q[x, y] = (20, 12, 12)
    for y in range(int(600 * K), int(990 * K)):
        for x in range(int(258 * K), int(263 * K)):
            c = p[x, y]
            if m[x, y] and max(c) - min(c) < 30 and 58 <= sum(c) <= 330:
                q[x, y] = (20, 12, 12)
    return o, kind


def render(src, mask, kind, h=H, colors=46):
    """build_player_hd.render ile aynı işlem; yalnız ölçek ve Kor yeri bu görsele göre."""
    SW, SH = src.size
    p = src.load()
    s = FIG / h
    W, Hh = round(SW / s), round(SH / s)
    m = mask.load()
    kd = kind.load()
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
    ax, ay = KOR[0] / s, KOR[1] / s                 # Kor
    for y in range(1, Hh - 1):
        for x in range(1, W - 1):
            if not ap[x, y]:
                continue
            c = op[x, y]
            gx = (h1[x + 1, y] - h1[x - 1, y]) * .5 + (h2[x + 1, y] - h2[x - 1, y])
            gy = (h1[x, y + 1] - h1[x, y - 1]) * .5 + (h2[x, y + 1] - h2[x, y - 1])
            l = (-gx * .75 - gy * .65) * k / 46      # ışık sağ üst önden
            l += .10 - .30 * (y / Hh) ** 1.5
            l = max(-.44, min(.50, l))
            st = round(l * 9) / 9
            if sum(c) < 150:
                st *= .25
            if max(c) - min(c) < 28 and min(c) > 110:   # çelik: az ışık
                st *= .35
            cool, warm = (46, 34, 44), (255, 200, 136)
            if st < 0:
                n = [c[i] * (1 + st) + cool[i] * (-st) * .38 for i in range(3)]
            else:
                n = [c[i] + (warm[i] - c[i]) * st * .62 for i in range(3)]
            t_ = kd[min(SW - 1, int((x + .5) * s)), min(SH - 1, int((y + .5) * s))]
            if t_ == 1 and sum(c) >= 150:                 # önlük: koyu, soğuk deri
                n = [n[0] * .72, n[1] * .73, n[2] * .80]
            elif t_ == 2 and sum(c) >= 150:               # pantolon: koyu kahve
                n = [n[0] * .92, n[1] * .86, n[2] * .82]
            d = math.hypot(x - ax, (y - ay) * .8) / (15 * k)
            if d < 1 and sum(c) > 150:
                e = round((1 - d) ** 1.6 * 5) / 5 * .42
                n = [n[i] + ((255, 138, 52)[i] - n[i]) * e for i in range(3)]
            ot[x, y] = tuple(int(max(0, min(255, t))) for t in n)
    o = out.quantize(colors, method=Image.MEDIANCUT, kmeans=6, dither=Image.Dither.NONE).convert("RGBA")
    o.putalpha(al)
    return o


def clean(im):
    """Kopuk tek pikselleri atar, Kor'un zemine taşan soluk halesini siler."""
    p = im.load()
    W, Hh = im.size
    for y in range(Hh):
        for x in range(W):
            c = p[x, y]
            if not c[3]:
                continue
            n = sum(1 for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= x + a < W and 0 <= y + b < Hh and p[x + a, y + b][3])
            halo = max(c[:3]) - min(c[:3]) < 24 and min(c[:3]) > 135 and n < 4
            metal = (x < 48 and 55 < y < 150) or (38 < x < 82 and 165 < y < 222) or (78 < x and 135 < y < 165)
            if n == 0 or (halo and not metal):
                p[x, y] = (0, 0, 0, 0)
    return im


def face(im, x0=FACE_AT[0], y0=FACE_AT[1]):
    """Onaylı sabit yüz (anim/tools/face.py, 24x25) aynı piksellerle basılır."""
    import sys
    sys.argv = sys.argv[:1]
    sys.path.insert(0, os.path.join(HERE, "..", "anim", "tools"))
    import face as F
    f = F.face_img("acik")
    p = im.load()
    for y in range(y0 + 6, y0 + 25):                 # eski göz, yanak, kulak artıkları: ten rengiyle kapat
        for x in range(x0 + 2, x0 + 24):
            c = p[x, y]
            if c[3] and c[0] > 150 and c[0] - c[2] > 40 and y > y0 + 14 and x > x0 + 9:
                p[x, y] = F.C["l"] + (255,)
    for y in range(0, 72):                            # saçta kalan açık gri zemin artıkları
        for x in range(im.width):
            c = p[x, y]
            if c[3] and (y < 55 or x >= 52) and max(c[:3]) - min(c[:3]) < 26 and min(c[:3]) > 95:
                p[x, y] = F.C["h"] + (255,)
    im.alpha_composite(f, (x0, y0))
    return im


ORB = ((1.2, (0xFF, 0xF3, 0xC9)), (2.3, (0xFF, 0xD2, 0x7A)), (3.4, (0xF0, 0xA1, 0x4A)), (4.4, (0xE8, 0x53, 0x1F)), (5.2, (0xB8, 0x32, 0x1A)))


def post(im, kx, ky):
    """Kalkanın parlak beyaz kenarını koyulaştırır; Kor'u eski çırağınki gibi net bir közle basar."""
    p = im.load()
    for y in range(50, 155):
        for x in range(0, 52):
            c = p[x, y]
            if c[3] and max(c[:3]) - min(c[:3]) < 30 and min(c[:3]) > 128:
                f = .52 if min(c[:3]) > 165 else .70
                p[x, y] = (int(c[0] * f), int(c[1] * f), int(c[2] * f + 4), 255)
    cx, cy = round(kx) + 1, round(ky)
    for y in range(cy - 6, cy + 7):
        for x in range(cx - 6, cx + 7):
            d = math.hypot(x - cx, y - cy)
            for r, col in ORB:
                if d <= r:
                    p[x, y] = col + (255,)
                    break
    return im


if __name__ == "__main__":
    src = Image.open(SRC).convert("RGB").crop(BOX)
    mask = source_mask(src)
    rc, kind = recolor(src, mask)
    rc.save(os.path.join(HERE, "kaynak_renkli.png"))
    o = clean(render(rc, mask, kind))
    b = o.getbbox()
    kx, ky = KOR[0] / (FIG / H) - (b[0] - 3), KOR[1] / (FIG / H) - (b[1] - 3)
    o = o.crop((b[0] - 3, b[1] - 3, b[2] + 3, b[3] + 3))
    o = face(o)
    o = post(o, kx, ky)
    o.save(os.path.join(HERE, "hedef_294.png"))
    print(o.size, o.getbbox(), len(o.getcolors(99999)))
