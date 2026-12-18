"""Son rötuş: elle çizilmiş çekiç, ayrı kuşak katmanı, tek ton önlük, birleşik palet.

Önce parca.py çalışır, sonra parçalar burada düzeltilir. Çıktı: parca/cekic, govde, onluk, kusak
(bu sırayla üst üste konunca hedef_294.png). Yalnız Pillow.  Çalıştır:  python rotus.py
"""
import math
import os
import random

from PIL import Image

import parca

HERE = parca.HERE
P = os.path.join(HERE, "parca")
T, OUT, sm, neutral = parca.T, parca.OUT, parca.sm, parca.neutral
SIRA = ("cekic", "govde", "onluk", "kusak")
LEATHER = [(31, 25, 27), (45, 39, 41), (56, 49, 49), (68, 60, 59), (81, 71, 69), (97, 83, 80)]   # göğüsteki önlükten
REDS = [(104, 28, 30), (145, 31, 36), (184, 47, 48), (205, 80, 63)]                                # eski çırağın kuşağı
N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))


def noise(size, cx, cy, seed):
    r = random.Random(seed)
    n = Image.new("L", (size[0] // cx + 3, size[1] // cy + 3))
    n.putdata([r.randint(0, 255) for _ in range(n.width * n.height)])
    return n.resize(size, Image.BICUBIC).load()


def hammer(size):
    """Baş yukarıda, sap aşağı ve gövdeye doğru çapraz. Kendi ekseninde tanımlı, piksel piksel basılır."""
    im = Image.new("RGBA", size, T)
    p = im.load()
    cx, cy, a = 14.0, 152.5, math.radians(13)
    n = noise(size, 4, 4, 3)
    for y in range(135, 208):
        for x in range(size[0]):
            dx, dy = x - cx, y - cy
            v = dx * math.sin(a) + dy * math.cos(a)         # sap boyunca
            u = dx * math.cos(a) - dy * math.sin(a)         # baş boyunca
            if -11.5 <= u <= 10.5 and -6 <= v <= 6:         # baş
                if u < -10.2 or u > 9.2 or v < -4.7 or v > 4.7:
                    c = OUT[:3]
                elif v < -3.2:
                    c = (160, 152, 152)                     # üst kenar ışığı
                elif u > 7.6:
                    c = (118, 110, 110)
                elif -7.6 < u < -6.4:
                    c = (45, 39, 41)                        # çekiç yüzünün boğumu
                elif v > 2.6:
                    c = (53, 49, 54)
                else:
                    c = (97, 91, 95) if n[x, y] > 120 else (80, 76, 80)
                p[x, y] = c + (255,)
            elif 4.7 < v <= 43 and abs(u) <= 3.1:           # sap
                if abs(u) > 1.9 or v > 41.8:
                    c = OUT[:3]
                elif u > .6:
                    c = (158, 91, 69)
                elif u > -.8:
                    c = (118, 72, 55)
                else:
                    c = (82, 47, 40)
                if 14 <= v <= 18.5 and abs(u) <= 1.9:       # deri halkanın sapa sarılan yeri
                    c = (54, 34, 29) if v < 15 or v > 17.5 else (103, 60, 49)
                p[x, y] = c + (255,)
    for i in range(22):                                     # halkadan kuşağa giden kayış (kolun arkasına girer)
        x, y = 19 + i, round(167 - i * .75)
        for k, c in enumerate((OUT[:3], (137, 82, 64), (82, 47, 40), OUT[:3])):
            if y + k > 0 and not p[x, y + k][3]:
                p[x, y + k] = c + (255,)
    return im


def main():
    parca.main()
    g, on = (Image.open(os.path.join(P, n + ".png")).convert("RGBA") for n in ("govde", "onluk"))
    W, H = g.size
    p, o = g.load(), on.load()

    # dirsek: ten üstündeki koyu ve gri noktalar
    for y in range(127, 136):
        for x in range(33, 50):
            if p[x, y][:3] in ((154, 103, 84), (200, 125, 95), (240, 135, 94)) and y > 127:
                p[x, y] = (236, 158, 128, 255)

    # yumruğun önü: artıklar silinir, kenar tek hatla kapanır
    fist = {(x, y) for y in range(181, 194) for x in range(47, 56)}
    for (x, y) in fist:
        if x >= 49 or y >= 191 or sm(p[x, y]) < 60:
            p[x, y] = (58, 38, 31, 255)
    for y in range(181, 191):
        p[48 if y < 189 else 47, y] = OUT
        if p[47, y][:3] == (58, 38, 31):
            p[47, y] = (118, 72, 55, 255)
    for x in range(34, 47):
        if sm(p[x, 191]) < 60:
            p[x, 191] = OUT
    for x in range(49, 54):
        p[x, 180] = OUT

    # kuşak ayrı katman: kırmızılar ve onlara bitişik koyu hat
    ku = Image.new("RGBA", g.size, T)
    k = ku.load()
    area = {(x, y) for y in range(133, 217) for x in range(50, 82) if not (x < 52 and y > 149)}
    R = {q for q in area if p[q][3] and p[q][0] > 120 and p[q][0] - p[q][1] > 75}
    for _ in range(2):                                      # kırmızının içinde kalan soluk kahve noktalar
        R |= {(x, y) for (x, y) in area if p[x, y][3] and sm(p[x, y]) >= 110
              and sum((x + a, y + b) in R for a, b in N4) >= 3}
    for (x, y) in R:
        c = p[x, y]
        s = sm(c)
        i = 3 if s > 375 else 2 if s > 290 else 1 if s > 205 else 0
        if x < 70 and y > 150 and i == 3 and (x + y // 9) % 7 < 3:
            i = 2                                           # sarkan uç: eski kuşaktaki gibi daha çok orta ton
        k[x, y] = REDS[i] + (255,)
    edge = {(x + a, y + b) for (x, y) in R for a, b in N4} - R
    for q in edge:
        if q in area and p[q][3] and sm(p[q]) < 110:
            k[q] = OUT
    for y in range(133, 217):
        for x in range(50, 82):
            if k[x, y][3]:
                p[x, y] = (58, 38, 31, 255) if x < 78 else T

    # önlük: göğüs parçası da bu katmana, etek aynı deri tonu ve dokusuyla yeniden
    A = parca.polyset([(48, 148), (81, 148), (82, 188), (80, 214), (77, 242), (58, 244), (42, 241), (43, 212), (46, 186)], g.size)
    arm = parca.polyset([(27, 118), (50, 118), (49, 172), (52, 176), (53, 180), (48, 181), (48, 188), (46, 191), (32, 191), (29, 186)], g.size)
    n1, n2 = noise(g.size, 9, 11, 5), noise(g.size, 4, 5, 9)
    for (x, y) in A:
        c = p[x, y]
        if (x, y) in arm or (x >= 78 and y < 165 and c[3] and min(c[:3]) > 120):
            o[x, y] = T
            continue
        if y > 150 and any((x + a * d, y + b * d) not in A for a, b in N4 for d in (1, 2)):
            o[x, y] = OUT
            continue
        u, v = (x - 42) / 39, (y - 148) / 95
        l = .36 + .52 * u - .16 * v ** 1.4                                   # ışık sağ üst önden
        for fx, dep in ((52 - 4 * v, .16), (67 - 5 * v, .13)):               # iki yumuşak kıvrım
            d = x - fx
            l += -dep * math.exp(-(d / 2.4) ** 2) + dep * .6 * math.exp(-((d - 5) / 3) ** 2)
        l += (n1[x, y] - 128) / 128 * .17 + (n2[x, y] - 128) / 128 * .07
        if y > 236:
            l -= .08
        o[x, y] = LEATHER[int(max(0, min(.999, l)) * 6)] + (255,)
    for y in range(96, 134):
        for x in range(56, 84):
            c = p[x, y]
            if c[3] and not k[x, y][3] and neutral(c) and 75 < sm(c) < 320:
                o[x, y] = min(LEATHER, key=lambda q: abs(sm(q) - sm(c))) + (255,)
                f = .55 + sm(c) / 600
                p[x, y] = (int(150 * f), int(98 * f), int(76 * f), 255)      # altında gömlek

    ce = hammer(g.size)
    L = {"cekic": ce, "govde": g, "onluk": on, "kusak": ku}

    # palet: köz, yüz ve hat dışındaki renkler ortak 40 renge iner
    w = {}
    for im in L.values():
        for c in im.get_flattened_data():
            if c[3]:
                w[c[:3]] = w.get(c[:3], 0) + 1
    import sys
    sys.path.insert(0, os.path.join(HERE, "..", "anim", "tools"))
    import face
    keep = set(face.C.values()) | {(0xFF, 0xF3, 0xC9), (0xFF, 0xD2, 0x7A), (0xF0, 0xA1, 0x4A), (0xE8, 0x53, 0x1F), (0xB8, 0x32, 0x1A),
                                   OUT[:3], (160, 152, 152)} | set(REDS) | set(LEATHER)
    keep &= set(w)
    dist = lambda a, b: 2 * (a[0] - b[0]) ** 2 + 4 * (a[1] - b[1]) ** 2 + 3 * (a[2] - b[2]) ** 2
    m = {c: c for c in w}
    pal = dict(w)
    while len(pal) > 60:                                     # en ucuz çifti birleştir
        best = min(((dist(a, b) * min(pal[a], pal[b]) ** .6, a, b) for a in pal for b in pal
                    if a not in keep and a != b and (pal[a] <= pal[b] or b in keep)), key=lambda t: t[0])
        _, a, b = best
        pal[b] += pal.pop(a)
        for c in m:
            if m[c] == a:
                m[c] = b
    out = Image.new("RGBA", g.size, T)
    for n in SIRA:
        q = L[n].load()
        for y in range(H):
            for x in range(W):
                if q[x, y][3]:
                    q[x, y] = m[q[x, y][:3]] + (255,)
        L[n].save(os.path.join(P, n + ".png"))
        out.alpha_composite(L[n])
    out.save(os.path.join(HERE, "hedef_294.png"))
    bb = out.getbbox()
    print("boy", bb[3] - bb[1], "en", bb[2] - bb[0], "renk", len({c[:3] for c in out.get_flattened_data() if c[3]}))


if __name__ == "__main__":
    main()
