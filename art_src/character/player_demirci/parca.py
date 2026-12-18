"""Demirci çırağı: çekici elden alıp bele asar, önlüğü yandan görünür ayrı katman yapar.

Girdi: hedef_294_v2.png (build_demirci.py çıktısı). Çıktı: parca/govde.png, parca/onluk.png,
parca/cekic.png (aynı tuval; sırayla üst üste konunca hedef_294.png olur). Yalnız Pillow.
Çalıştır:  python parca.py
"""
import math
import os
import random

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = (18, 14, 13, 255)
T = (0, 0, 0, 0)

sm = lambda c: c[0] + c[1] + c[2]
neutral = lambda c: max(c[:3]) - min(c[:3]) < 34
red = lambda c: c[3] and c[0] > 140 and c[0] - c[1] > 55
ARM = [(27, 118), (50, 118), (49, 172), (53, 178), (52, 189), (47, 192), (32, 191), (29, 186), (29, 172)]      # kol, kolluk, yumruk


def polyset(pts, size):
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).polygon(pts, fill=255, outline=255)
    p = m.load()
    return {(x, y) for y in range(size[1]) for x in range(size[0]) if p[x, y]}


def main():
    src = Image.open(os.path.join(HERE, "hedef_294_v2.png")).convert("RGBA")
    W, H = src.size
    s = src.load()
    arm = polyset(ARM, src.size)

    # ---------------------------------------------------------------- 1) çekici kaynaktan topla
    ham = {}
    for y in range(172, 193):                       # sapın arkaya uzanan kısmı (gövdenin dışında)
        for x in range(0, 30):
            if s[x, y][3]:
                ham[(x, y)] = s[x, y]
    for y in range(176, 208):                       # boyun ve baş: gri çelik ve koyu hat
        for x in range(48, 79):
            c = s[x, y]
            if not c[3]:
                continue
            steel = neutral(c) and sm(c) > 150
            if steel and (x >= 55 or 181 <= y <= 189):
                ham[(x, y)] = c
    # başın koyu dış hattı: çeliğe komşu koyu pikseller
    for (x, y) in list(ham):
        if x < 48:
            continue
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            q = (x + a, y + b)
            if q not in ham and 48 <= q[0] < 84 and 175 <= q[1] < 209 and s[q][3] and sm(s[q]) < 110:
                ham[q] = s[q]

    # ---------------------------------------------------------------- 2) gövde: çekiçsiz, onarılmış
    g = src.copy()
    p = g.load()
    for y in range(172, 193):
        for x in range(0, 30):
            p[x, y] = T
    for y in range(174, 192):                       # yumruğun arka kenarı kapanır
        if p[30, y][3]:
            p[29, y] = OUT
            if sm(p[30, y]) > 150 and not p[28, y][3]:
                pass
    # baş ve boynun altı: pantolon dokusu; kuşak ucu aynı kırmızılarla yeniden kurulur
    for (x, y) in ham:
        if x >= 48:
            c = s[38 + (x - 48) % 17, 208 + (y - 176) % 26]
            p[x, y] = c if c[3] and sm(c) > 100 else (58, 38, 31, 255)
    reds = [(142, 36, 50), (200, 54, 74), (232, 80, 92), (208, 84, 78)]
    for y in range(172, 209):
        t = (y - 172) / 36
        x0, x1 = round(59 + 8 * t), 79
        for x in range(x0, x1 + 1):
            u = (x - x0) / (x1 - x0)
            fold = abs(u - .42) < .035 or abs(u - .74) < .035
            k = 1 if u < .12 else 2 if u < .40 else 1 if u < .52 else 2 if u < .62 else 3
            p[x, y] = OUT if x == x0 or x == x1 or fold else reds[k] + (255,)
    for y in range(122, 138):                       # dirsekteki gri lekeler ten rengine
        for x in range(32, 50):
            c = p[x, y]
            if c[3] and neutral(c) and sm(c) > 190:
                p[x, y] = (236, 158, 128, 255)
    for y in range(176, 191):                       # yumruğun ön kenarı
        if (53, y) in ham or (52, y) in ham or sm(p[53, y]) > 150:
            p[53, y] = OUT
    # eski dar önlük şeridi gövdede pantolona döner (önlük artık ayrı katman)
    for y in range(205, 242):
        for x in range(58, 76):
            c = p[x, y]
            if c[3] and neutral(c) and 110 < sm(c) < 420:
                v = sm(c) / 3
                p[x, y] = (int(min(255, v * 1.22)), int(v * .84), int(v * .70), 255)
    for y in range(206, 247):                       # eski şeridin dikey hattı ve eteği
        for x in range(50, 70):
            if p[x, y][3] and sm(p[x, y]) < 110:
                for k in (4, 6, 8, 10):
                    q = p[x - k, y]
                    if q[3] and sm(q) >= 110:
                        p[x, y] = q
                        break
    for y in range(209, 248):                       # iki bacağın arasındaki tek ince hat
        p[round(62 - (y - 209) * .04), y] = OUT
    for y in range(180, 206):                       # pantolonda çekiç başından kalan çizgi ve gri noktalar
        for x in range(54, 64):
            c = p[x, y]
            if c[3] and not red(c) and (sm(c) < 110 or neutral(c)) and not red(p[x + 1, y]):
                p[x, y] = p[x - 1, y + 14] if sm(p[x - 1, y + 14]) >= 110 else (70, 46, 37, 255)
    for y in range(162, 215):                       # gövdede eski önlüğün ön şeridi: önlük ayrı katman, burada kalmaz
        for x in range(80, 86):
            p[x, y] = T
    # kalkan: açık gri-beyaz kenar koyulur
    for y in range(40, 150):
        for x in range(0, 56):
            c = p[x, y]
            if c[3] and neutral(c) and min(c[:3]) > 118 and (x, y) not in arm:
                f = .62 if min(c[:3]) > 150 else .80
                p[x, y] = (int(c[0] * f), int(c[1] * f), int(c[2] * f + 3), 255)

    # ---------------------------------------------------------------- 3) önlük katmanı
    A = polyset([(48, 148), (81, 148), (82, 188), (80, 214), (77, 242), (58, 244), (42, 241), (43, 212), (46, 186)], src.size)
    ramp = [(40, 38, 43), (50, 48, 54), (61, 58, 64), (73, 70, 76), (87, 83, 88), (102, 97, 101)]
    r = random.Random(5)
    nz = Image.new("L", (W // 5 + 2, H // 7 + 2))
    nz.putdata([r.randint(0, 255) for _ in range(nz.width * nz.height)])
    nz = nz.resize((W, H), Image.BICUBIC).load()
    sash = set()                                    # kuşak ucu önlüğün üstünde kalır
    for y in range(130, 216):
        for x in range(56, 86):
            if red(p[x, y]) and not (x > 73 and 148 <= y < 160 and p[x, y][1] > 95):
                sash.add((x, y))
    for (x, y) in list(sash):
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            q = (x + a, y + b)
            if p[q][3] and sm(p[q]) < 110:
                sash.add(q)
    on = Image.new("RGBA", src.size, T)
    o = on.load()
    for (x, y) in A:
        if (x, y) in arm or (x, y) in sash or y < 150 and red(p[x, y]) and x < 70:
            continue
        edge = any((x + a, y + b) not in A for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1), (2, 0), (-2, 0), (0, 2)))
        if edge and y > 150:
            o[x, y] = OUT
            continue
        u = (x - 42) / 39                            # 0 arka kenar, 1 ön kenar
        v = (y - 148) / 95
        l = .22 + .55 * u - .20 * v ** 1.4           # ışık sağ üst önden
        for fx, dep in ((50 - 3 * v, .26), (63 - 5 * v, .22), (73 - 2 * v, .14)):     # kıvrımlar: gölge ve yanında ışık
            d = x - fx
            l += -dep * math.exp(-(d / 1.6) ** 2) + dep * .7 * math.exp(-((d - 4) / 2.2) ** 2)
        l += (nz[x, y] - 128) / 128 * .13
        if y > 236:
            l -= .10
        l = max(0, min(.999, l))
        c = ramp[int(l * len(ramp))]
        if nz[(x * 2 + 11) % W, (y + 60) % H] > 196 and y > 185:                      # is lekesi
            c = tuple(int(q * .66) for q in c)
        o[x, y] = c + (255,)

    for _ in range(2):
        for (x, y) in A:
            if o[x, y][3] and sum(1 for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)) if o[x + a, y + b][3]) < 2:
                o[x, y] = T

    # ---------------------------------------------------------------- 4) çekiç katmanı: belde, kalçanın arkasında
    hs = Image.new("RGBA", (84, 40), T)
    h = hs.load()
    for (x, y), c in ham.items():
        if x < 22:
            h[x, y - 170] = c
        elif x >= 48:
            h[x - 26, y - 170] = c
    hs = hs.crop(hs.getbbox()).transpose(Image.Transpose.ROTATE_90)      # baş yukarı, sap aşağı; pikseller bozulmaz
    ce = Image.new("RGBA", src.size, T)
    ox, oy = 15, 145
    ce.alpha_composite(hs, (ox, oy))
    c_ = ce.load()
    for x in range(ox + 9, 34):                     # sapı boynundan tutan, kolun arkasından gelen deri askı
        for k, col in enumerate((OUT, (110, 62, 42, 255), (84, 46, 34, 255), OUT)):
            c_[x, 171 + k] = col
    for x in range(ox, 34):                         # boyun ile sap arası boşluk kalmaz
        if not c_[x, 176][3] and c_[x, 178][3] and 23 <= x <= 26:
            for y in (175, 176, 177):
                c_[x, y] = c_[x, 178]
    for (x, y) in arm:                              # kolun arkasında kalır
        if p[x, y][3]:
            c_[x, y] = T
    for y in range(H):                              # kuşağa sokulu: kuşağın üstünde kalan baş ucu görünmez
        for x in range(W):
            if c_[x, y][3] and red(p[x, y]):
                c_[x, y] = T

    os.makedirs(os.path.join(HERE, "parca"), exist_ok=True)
    g.save(os.path.join(HERE, "parca", "govde.png"))
    on.save(os.path.join(HERE, "parca", "onluk.png"))
    ce.save(os.path.join(HERE, "parca", "cekic.png"))
    out = g.copy()
    out.alpha_composite(on)
    out.alpha_composite(ce)
    out.save(os.path.join(HERE, "hedef_294.png"))
    print(out.size, out.getbbox(), len(out.getcolors(99999)), "önlük tonu", len(ramp), "çekiç", hs.size)


if __name__ == "__main__":
    main()
