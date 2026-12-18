"""Demirci çırağının kalkansız, çekiçsiz duruşu; her parça ayrı ve altı dolu katman.

Girdi: parca/govde.png, parca/kusak.png, hedef_294_v5_kalkanli.png (değiştirilmez).
Çıktı: katman/<ad>.png (hepsi 111x300, SIRA'ya göre arkadan öne) ve hedef_294.png. Yalnız Pillow.
Çalıştır:  python durus.py
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "anim", "tools"))
import face  # noqa: E402

W, H = 111, 300
T = (0, 0, 0, 0)
OUT = (18, 14, 13, 255)
SIRA = ("kin", "cizme", "pantolon", "bas", "yuz", "gomlek", "onluk", "kilic", "kusak", "kor", "kol")
LINEN = [(82, 47, 40), (103, 60, 49), (118, 72, 55), (137, 82, 64), (148, 89, 63), (180, 107, 78), (200, 125, 95)]
WOOL = [(37, 28, 26), (54, 34, 29), (60, 39, 35), (82, 47, 40), (103, 60, 49), (118, 72, 55)]
LEATHER = [(31, 25, 27), (45, 39, 41), (56, 49, 49), (68, 60, 59), (81, 71, 69), (97, 83, 80), (118, 102, 96)]
STRAP = [(54, 34, 29), (82, 47, 40), (103, 60, 49), (137, 82, 64)]
SHEATH = [(45, 15, 16), (61, 22, 23), (71, 32, 31), (98, 43, 39)]
REDS = [(104, 28, 30), (145, 31, 36), (184, 47, 48), (205, 80, 63)]
N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))
sm = lambda c: c[0] + c[1] + c[2]


def new():
    return Image.new("RGBA", (W, H), T)


def poly(pts):
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).polygon(pts, fill=255, outline=255)
    p = m.load()
    return {(x, y) for y in range(H) for x in range(W) if p[x, y]}


def noise(cx, cy, seed):
    r = random.Random(seed)
    n = Image.new("L", (W // cx + 3, H // cy + 3))
    n.putdata([r.randint(0, 255) for _ in range(n.width * n.height)])
    q = n.resize((W, H), Image.BICUBIC).load()
    return lambda x, y: (q[x, y] - 128) / 128


def pick(ramp, v):
    return ramp[int(max(0, min(.999, v)) * len(ramp))] + (255,)


def outline(p, area, width=2, only=lambda x, y: True):
    """Alanın dış kenarını koyu hatla kapatır."""
    for (x, y) in area:
        if only(x, y) and any((x + a * d, y + b * d) not in area for a, b in N4 for d in range(1, width + 1)):
            p[x, y] = OUT


def line(p, pts, color, area=None):
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).line(pts, fill=255)
    q = m.load()
    for y in range(H):
        for x in range(W):
            if q[x, y] and (area is None or (x, y) in area):
                p[x, y] = color + (255,)


def soot(p, spots, seed, f=.62):
    """Seyrek is lekesi: düzensiz kenarlı, alttaki dokuyu koyultur."""
    r = random.Random(seed)
    for cx, cy, rx, ry in spots:
        for y in range(cy - ry - 1, cy + ry + 2):
            for x in range(cx - rx - 1, cx + rx + 2):
                d = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
                c = p[x, y]
                if c[3] and sm(c) > 110 and d < .75 + .5 * r.random():
                    k = f if d < .55 else f + .16
                    p[x, y] = (int(c[0] * k), int(c[1] * k), int(c[2] * k + 2), 255)


ARM = [(42, 72), (45, 69), (55, 69), (61, 73), (64, 77), (65, 83), (64, 92), (61, 98), (60, 107), (58, 110),
       (57, 121), (55, 124), (52, 127), (51, 136), (50, 139), (49, 157), (49, 172), (50, 175), (50, 180), (48, 183),
       (48, 188), (46, 191), (32, 190), (29, 187), (29, 175), (31, 170), (32, 153), (28, 150), (28, 145), (29, 139),
       (31, 136), (31, 127), (28, 124), (27, 121), (27, 112), (30, 108), (31, 98), (33, 90), (35, 81), (38, 76)]
BACK = [(40, 62), (36, 68), (33, 74), (30, 83), (29, 93), (29, 104), (30, 114), (32, 124), (33, 134), (33, 148)]
FRONT = [(80, 148), (81, 133), (82, 126), (81, 117), (80, 108), (79, 98), (77, 91), (75, 84), (72, 77), (68, 70), (65, 66)]


def main():
    g = Image.open(os.path.join(HERE, "parca", "govde.png")).convert("RGBA").load()
    old = Image.open(os.path.join(HERE, "hedef_294_v5_kalkanli.png")).convert("RGBA").load()
    sash = Image.open(os.path.join(HERE, "parca", "kusak.png")).convert("RGBA").load()
    L = {n: new() for n in SIRA}
    P = {n: L[n].load() for n in SIRA}
    n9, n4, n2 = noise(9, 11, 5), noise(4, 5, 9), noise(2, 2, 13)
    fine = noise(3, 2, 21)

    # ---------------------------------------------------------------- kol (gömlek kolu, kolluk, yumruk)
    k = P["kol"]
    arm = poly(ARM)
    for (x, y) in arm:
        c = g[x, y]
        if not c[3] or (y < 126 and max(c[:3]) - min(c[:3]) < 24 and sm(c) > 110):
            c = LINEN[2] + (255,)                       # kalkandan bulaşan gri
        if y < 112 and c[0] - c[1] > 85 and c[1] < 100:
            c = LINEN[3] + (255,)                       # kırmızı bulaşık
        k[x, y] = c
    for (x, y) in arm:
        if x < 31 and 112 <= y <= 122 and sm(k[x, y]) < 110:
            k[x, y] = LINEN[3] + (255,)
        if x > 58 and y < 100 and k[x, y][0] > 225:
            k[x, y] = LINEN[5] + (255,)
    outline(k, arm, 1)
    for (x, y) in arm:                                  # yumruğun önünde kalan koyu artık
        if 174 <= y <= 188 and x >= 46 and k[x, y] != OUT and sm(k[x, y]) < 130:
            k[x, y] = (103, 60, 49, 255)
    soot(k, [(45, 97, 4, 5), (52, 117, 3, 2)], 4, .72)

    # ---------------------------------------------------------------- gömlek: sırt ve göğüs tam, kolun altı dolu
    s = P["gomlek"]
    torso = poly(BACK + FRONT + [(60, 62), (48, 62)])
    for (x, y) in torso:
        u = (x - 29) / 52
        v = .16 + .50 * u + .16 * n9(x, y) + .12 * n4(x, y) - .10 * max(0, (y - 110) / 38)
        v -= .20 * math.exp(-((x - 33 - (y - 66) * .02) / 2.0) ** 2) * (y > 80)         # sırt kenarı gölgede
        for a, b, w in ((78, .50, 1.6), (96, .42, 1.5), (117, .35, 1.7)):                # sırttan koltuk altına kıvrım
            d = y - a - (x - 30) * b
            v += -.20 * math.exp(-(d / w) ** 2) + .12 * math.exp(-((d - 3) / 2) ** 2)
        s[x, y] = pick(LINEN, v)
    outline(s, torso, 2, lambda x, y: y < 147 and y > 63)
    for y in range(57, 71):                             # yaka: eski pikseller, kalkan grisi hariç
        for x in range(39, 66):
            c = g[x, y]
            if c[3] and y < 69 - (x < 56) * 3 and not (x < 43 and y > 62) and not (y < 60 and (x < 43 or sm(c) < 60)) and not (x > 54 and y < 59):
                s[x, y] = LINEN[6] + (255,) if c[0] > 225 else c
    for y in range(58, 66):
        s[39 - (y > 61), y] = OUT
        s[40 - (y > 61), y] = OUT

    # ---------------------------------------------------------------- önlük: göğüs, boyun askısı, etek
    o = P["onluk"]
    strap = poly([(50, 67), (55, 67), (63, 71), (68, 78), (71, 88), (73, 100), (73, 108), (68, 108), (67, 98), (65, 86),
                  (61, 77), (55, 72), (50, 71)])
    for (x, y) in strap:
        if (x, y) in torso:
            o[x, y] = pick(STRAP, .42 + .022 * (x - 60) + .16 * n4(x, y) + .12 * (y < 80))
    outline(o, strap & torso, 1)
    bib = poly([(67, 105), (80, 107), (81, 117), (82, 126), (81, 133), (80, 152), (40, 152), (41, 143), (51, 134), (58, 126),
                (64, 115)]) & (torso | poly([(40, 146), (81, 146), (81, 152), (40, 152)]))
    skirt = poly([(40, 148), (81, 148), (82, 188), (80, 214), (77, 242), (58, 244), (42, 241), (42, 212), (43, 186)])
    folds = ((49.0, -3.5, .26, 1.5), (58.0, -5.0, .46, 1.3), (67.0, -6.0, .36, 1.5), (75.5, -3.0, .34, 1.2))
    for (x, y) in bib | skirt:
        t = max(0, (y - 148) / 95)
        if y < 148:
            v = .24 + .50 * (x - 50) / 32 + .22 * n9(x, y) + .14 * n4(x, y) + .07 * n2(x, y)
            d = (x - 62) + (y - 126) * .8                                # kuşağa doğru çekilen kıvrım
            v += -.18 * math.exp(-((d - 8) / 1.6) ** 2) + .12 * math.exp(-((d - 12) / 2) ** 2)
        else:
            v = .30 + .44 * (x - 42) / 39 - .10 * t + .16 * n9(x, y) + .10 * n4(x, y) + .08 * n2(x, y)
            for fx, lean, dep, w in folds:                                # kıvrımlar aşağı doğru açılır
                d = x - (fx + lean * t + 1.2 * math.sin(y * .07 + fx))
                a = dep * (.55 + .45 * t)
                v += -a * math.exp(-(d / w) ** 2) + a * .80 * math.exp(-((d - 3.6) / 2.0) ** 2)
            if y > 234:
                v -= .06
        o[x, y] = pick(LEATHER, v)
    outline(o, skirt, 2, lambda x, y: y > 150)
    outline(o, bib, 1, lambda x, y: y < 148)
    outline(o, bib, 2, lambda x, y: y < 148 and x > 74)
    for x in range(44, 78):                                               # etek dikişi: kesik açık iz
        y = 237 if x > 47 else 236
        if x % 4 < 2 and o[x, y][3] and o[x, y] != OUT:
            o[x, y] = LEATHER[5] + (255,)
            o[x, y + 1] = LEATHER[0] + (255,)
    for x in range(69, 79):                                               # göğüs üst kenarı ışık alır
        if o[x, 108][3] and o[x, 108] != OUT:
            o[x, 108] = LEATHER[5] + (255,)
    soot(o, [(76, 123, 3, 4), (55, 173, 3, 5), (53, 221, 4, 5), (71, 228, 4, 3)], 8, .55)

    # ---------------------------------------------------------------- pantolon: kuşağa kadar dolu
    q = P["pantolon"]
    for y in range(134, 250):
        for x in range(33, 80):
            c = g[x, y]
            if y >= 206 and c[3] and (x >= 37 or y > 224) and (x < 73 or sm(c) < 110):
                q[x, y] = c
    for y in range(191, 206):
        for x in range(33, 37):
            q[x, y] = g[x, y] if sm(g[x, y]) < 60 else T
    hip = poly([(33, 136), (80, 136), (81, 180), (77, 206), (74, 216), (37, 216), (36, 204), (34, 192), (33, 180)])
    for (x, y) in hip:
        if y >= 209 and q[x, y][3] and q[x, y][:3] != (60, 39, 35) and x < 66:
            continue
        v = .20 + .45 * (x - 34) / 46 + .24 * n9(x, y) + .16 * n4(x, y) + .08 * n2(x, y)
        q[x, y] = pick(WOOL, v)
    for (x, y) in hip:
        if y < 207 and any((x + a * d, y) not in hip for a in (1, -1) for d in (1, 2)):
            q[x, y] = OUT
    for y in range(178, 248):
        q[62, y] = OUT                                                    # iki bacağın arası
    for y in range(203, 222):                                             # arka hat
        for x in (36, 37):
            q[x, y] = OUT
    for y in range(205, 222):
        for x in range(75, 84):
            if (x, y) not in hip:
                q[x, y] = T
    # ---------------------------------------------------------------- çizme: boğazı pantolonun altına girer
    b = P["cizme"]
    for y in range(248, 300):
        for x in range(W):
            if g[x, y][3]:
                b[x, y] = g[x, y]
    for y in range(238, 252):
        for x in range(38, 69):
            if g[x, 253][3]:
                b[x, y] = g[x, 253]
    for y in range(250, 300):
        for x in range(33, 80):
            q[x, y] = T

    # ---------------------------------------------------------------- kılıç (kabza) ve kın ayrı
    kb = P["kilic"]
    for y in range(141, 164):
        for x in range(79, W):
            c = g[x, y]
            if c[3] and not (x < 84 and y > 160) and not (x < 81 and y > 147):
                kb[x, y] = c
    for (x, y) in ((80, 157), (80, 158), (81, 158), (81, 159), (81, 160), (82, 159), (82, 160)):
        kb[x, y] = T
    kn = P["kin"]
    body = poly([(84, 148), (84, 156), (60, 186), (40, 212), (34, 218), (29, 221), (19, 221), (17, 219), (24, 215), (31, 210),
                 (36, 203), (56, 176), (78, 149)])
    for (x, y) in body:
        t = ((x - 18) * .69 + (y - 220) * .72)                            # kının enine uzaklığı
        kn[x, y] = pick(SHEATH, .55 - t * .09 + .12 * n4(x, y))
    outline(kn, body, 1)
    for y in range(203, 224):                                             # görünen uç eski pikseller
        for x in range(15, 37):
            c = g[x, y]
            if c[3]:
                kn[x, y] = (71, 32, 31, 255) if min(c[:3]) > 90 or (x > 33 and (x, y) in body) else c
            elif (x, y) in body:
                kn[x, y] = T
    kn[37, 203] = kn[37, 204] = T

    # ---------------------------------------------------------------- kuşak: bel şeridi arkaya kadar
    ks = P["kusak"]
    band = poly([(33, 134), (80, 133), (80, 148), (33, 149)])
    for (x, y) in band:
        v = .30 + .50 * (x - 33) / 47 + .22 * n9(x, y) + .10 * math.sin(y * 1.3 + x * .05)
        if y in (139, 144) and (x + y) % 23 > 4:
            v -= .30
        ks[x, y] = pick(REDS, v)
    outline(ks, band, 1)
    for y in range(133, 217):
        for x in range(50, 84):
            c = sash[x, y]
            if c[3] and (y > 148 or x > 52):
                ks[x, y] = c
    for y in range(134, 149):
        ks[80, y] = OUT
        for x in range(53, 80):                                           # bel içinde kalan yabancı kahve
            c = ks[x, y]
            if c[:3] not in REDS and sm(c) > 110:
                ks[x, y] = REDS[2] + (255,)

    # ---------------------------------------------------------------- baş: saç tutamları, sabit yüz ayrı
    h = P["bas"]
    for y in range(0, 60):
        for x in range(20, 84):
            c = old[x, y]
            if c[3] and not (y >= 57 and x < 57):
                h[x, y] = c if not (x < 44 and y > 50 and sm(c) > 110) else (14, 13, 16, 255)
    for (x, y) in poly([(44, 54), (61, 56), (62, 66), (45, 66)]):         # boyun, yakanın içinde
        if not h[x, y][3] or y > 57:
            h[x, y] = ((151, 97, 70) if x > 54 else (14, 13, 16)) + (255,)
    for (x, y) in ((39, 59), (38, 59), (39, 58)):
        h[x, y] = T
    hair = {(x, y) for y in range(31, 58) for x in range(27, 54) if h[x, y][3] and sm(h[x, y]) < 190
            and not (h[x, y][0] > 60 and h[x, y][0] - h[x, y][2] > 22)}
    inner = {(x, y) for (x, y) in hair if all((x + a * d, y + b) in hair or h[x + a * d, y + b][3] for a, b in N4 for d in (1, 2))}
    for (x, y) in inner:
        h[x, y] = (14, 13, 16, 255)
    hi, mid, low = (86, 72, 72), (58, 49, 50), (34, 28, 30)
    locks = [([(37, 38), (34, 42), (33, 46)], mid, low), ([(40, 37), (37, 42), (37, 47), (40, 53)], hi, mid),
             ([(44, 37), (42, 41), (42, 44)], mid, low), ([(47, 35), (44, 41), (44, 47), (46, 55)], hi, mid),
             ([(51, 35), (49, 39), (48, 43)], mid, low), ([(50, 46), (49, 50), (51, 55)], mid, low),
             ([(33, 33), (30, 37), (31, 41)], mid, low), ([(41, 49), (43, 55)], mid, low)]
    for pts, c1, c2 in locks:                                             # tutam: ışıklı hat, yanında yarı gölge, arada boşluk
        line(h, [(x + 1, y) for x, y in pts], c2, inner)
        line(h, pts, c1, inner)
        line(h, pts[2:], c2, inner)                                       # uçlara doğru söner
    for pts in ([(38, 13), (34, 18), (33, 25)], [(46, 12), (41, 18), (40, 26)], [(56, 11), (50, 16), (48, 24)],
                [(64, 12), (59, 17), (57, 22)], [(70, 13), (67, 17), (66, 21)]):
        line(h, pts, mid, {(x, y) for y in range(10, 27) for x in range(31, 73) if sm(h[x, y]) < 150})
    fc = face.face_img("acik")
    L["yuz"].paste(fc, (51, 32))
    f = fc.load()
    for y in range(fc.height):                                            # başın altında boş ten: ifade değişince iz kalmaz
        for x in range(24):
            if f[x, y][3] and f[x, y][:3] in (face.C["e"], face.C["w"], face.C["b"], face.C["r"]) and 7 < x < 22 and y < 14:
                h[51 + x, 32 + y] = face.C["m"] + (255,)

    # ---------------------------------------------------------------- kor
    e = P["kor"]
    for y in range(84, 97):
        for x in range(72, 86):
            d = math.hypot(x - 78.5, y - 90)
            if d < 5.6 and old[x, y][3] and old[x, y][:3] != (249, 176, 142):
                e[x, y] = old[x, y]
    disc = {(x, y) for y in range(80, 100) for x in range(68, 90) if math.hypot(x - 78.5, y - 90) < 6.7}
    for (x, y) in disc:
        if not e[x, y][3]:
            e[x, y] = (61, 22, 23, 255)

    merge_palette(L, 58)
    out = new()
    for n in SIRA:
        os.makedirs(os.path.join(HERE, "katman"), exist_ok=True)
        L[n].save(os.path.join(HERE, "katman", n + ".png"))
        out.alpha_composite(L[n])
    out.save(os.path.join(HERE, "hedef_294.png"))
    measure("yeni", out)
    measure("eski çırak", Image.open(os.path.join(HERE, "..", "player_hd", "hedef_294.png")).convert("RGBA"))


def merge_palette(L, limit):
    """Yakın renkleri birleştirir; yüz, kor, kuşak ve önlük renkleri korunur."""
    w = {}
    for im in L.values():
        for c in im.get_flattened_data():
            if c[3]:
                w[c[:3]] = w.get(c[:3], 0) + 1
    keep = (set(face.C.values()) | set(REDS) | set(LEATHER) | {OUT[:3]} | {c[:3] for c in L["kor"].get_flattened_data() if c[3]}) & set(w)
    dist = lambda a, b: 2 * (a[0] - b[0]) ** 2 + 4 * (a[1] - b[1]) ** 2 + 3 * (a[2] - b[2]) ** 2
    m, pal = {c: c for c in w}, dict(w)
    while len(pal) > limit:
        _, a, b = min((dist(a, b) * min(pal[a], pal[b]) ** .6, a, b) for a in pal if a not in keep for b in pal
                      if a != b and (pal[a] <= pal[b] or b in keep))
        pal[b] += pal.pop(a)
        for c in m:
            if m[c] == a:
                m[c] = b
    for im in L.values():
        q = im.load()
        for y in range(H):
            for x in range(W):
                if q[x, y][3]:
                    q[x, y] = m[q[x, y][:3]] + (255,)


def measure(name, im):
    p, bb = im.load(), im.getbbox()
    runs = []
    for y in range(bb[1], bb[3]):                        # satır satır: siluetin iki kenarındaki koyu hattın kalınlığı
        xs = [x for x in range(im.width) if p[x, y][3]]
        for start, step in ((xs[0], 1), (xs[-1], -1)):
            n, x = 0, start
            while 0 <= x < im.width and p[x, y][3] and sm(p[x, y]) < 110:
                n, x = n + 1, x + step
            runs.append(n)
    runs.sort()
    print(name, "boy", bb[3] - bb[1], "en", bb[2] - bb[0], "renk", len({c[:3] for c in im.get_flattened_data() if c[3]}),
          "kontur ortanca", runs[len(runs) // 2], "koyu kenar %", round(100 * sum(r > 0 for r in runs) / len(runs)))


if __name__ == "__main__":
    main()
