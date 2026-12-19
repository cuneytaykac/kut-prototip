"""YEREL TASLAK v4 (kredisiz, oyuna alınmaz): B sürümü + ölü ten, kayış, kuşak, iki kelepçe, sargı, göz ışığı.
Çıktı: kormos/yerel_ornek_v4_{beden,giyim,bas,silah,eller,goz_isik}.png (539x411, hepsi aynı tuvalde). Sıra: SIRA."""
import math, random, sys
import yerel_ornek as Y
from yerel_ornek import *
SIRA = ('beden', 'giyim', 'bas', 'silah', 'eller')
METAL = [(11, 13, 17), (24, 28, 34), (40, 46, 54), (57, 64, 73), (77, 85, 94), (100, 108, 116), (125, 133, 139), (151, 159, 163)]
BEZ = [(13, 14, 18), (26, 28, 33), (39, 42, 48), (53, 56, 63), (69, 73, 80), (87, 92, 99)]          # sargı, kayış
LACI = [(13, 15, 21), (27, 31, 41), (41, 47, 59), (56, 63, 77), (73, 81, 96), (93, 102, 117)]       # kuşak
KUL, KUL2, SIYAH = (186, 191, 192), (158, 164, 167), (12, 13, 17)
ac = lambda k: Image.open(KL + f'yerel_ornek_{k}.png').convert('RGBA')
sec = lambda R, v: min(R, key=lambda c: abs(lum(c) - v))
def seg(x, y, P):
    """En yakın parça: (uzaklık işaretli, yol boyu)"""
    en, t0 = None, 0
    for (ax, ay), (bx, by) in zip(P, P[1:]):
        dx, dy = bx - ax, by - ay; L = math.hypot(dx, dy); t = max(0, min(1, ((x - ax) * dx + (y - ay) * dy) / L / L))
        ex, ey = x - ax - t * dx, y - ay - t * dy; u = math.hypot(ex, ey); n = u if dx * ey - dy * ex >= 0 else -u
        if en is None or u < abs(en[0]): en = (n, t0 + t * L)
        t0 += L
    return en
def egri(P, n=14):
    """Catmull-Rom"""
    Q = [P[0]] + P + [P[-1]]; o = []
    for a, b, c, d in zip(Q, Q[1:], Q[2:], Q[3:]):
        for i in range(n):
            t = i / n; o.append(tuple(.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in (0, 1)))
    return o + [P[-1]]
def serit(im, P, en, R, dikis=False, kap=None):
    """Kenar çizgili düz bant; üst kenar açık, alt kenar koyu."""
    p = im.load(); xs = [q[0] for q in P]; ys = [q[1] for q in P]; h = en / 2
    for y in range(int(min(ys) - en), int(max(ys) + en) + 1):
        for x in range(int(min(xs) - en), int(max(xs) + en) + 1):
            if not (0 <= x < TUV[0] and 0 <= y < TUV[1]) or (kap and not kap[x, y]): continue
            n, t = seg(x, y, P)
            if abs(n) > h + .4: continue
            r = n / h; c = SIYAH if abs(n) > h - .7 else R[4] if r < -.45 else R[3] if r < .1 else R[2] if r < .55 else R[1]
            if dikis and abs(n) < h - .7 and abs(abs(r) - .5) < .13 and int(t) % 5 < 2: c = R[1] if r < 0 else R[0]
            p[x, y] = c + (255,)
def percin(im, x, y):
    p = im.load()
    for dx, dy, k in ((0, 0, 6), (1, 0, 4), (0, 1, 4), (1, 1, 2), (-1, 0, 1), (-1, 1, 1), (2, 0, 1), (2, 1, 0), (0, 2, 0), (1, 2, 0), (0, -1, 1), (1, -1, 1)): p[x + dx, y + dy] = METAL[k] + (255,)
def halka(im, x, y, tip):
    """Zincir halkası: 'o' önden (7x9, ortası boş), 'i' yandan (3x8), 'k' kırık önden"""
    p = im.load()
    S = {'o': ('.#####.', '##aab##', '#a###b#', '#a#.#b#', '#a#.#b#', '#a#.#b#', '#a###c#', '##bbc##', '.#####.'), 'i': ('###', '#a#', '#a#', '#b#', '#b#', '#b#', '#c#', '###'),
         'k': ('.#####.', '##aab##', '#a###b#', '#a#.#b#', '#a#.#c#', '#b#.###', '#b#....', '###....')}[tip]
    for j, s in enumerate(S):
        for i, c in enumerate(s):
            if c != '.': p[x + i, y + j] = {'#': SIYAH, 'a': METAL[4], 'b': METAL[3], 'c': METAL[2]}[c] + (255,)
def oksuz(im, kez=1):
    """Tek başına kalan pikselleri komşuya katar: gövdenin iri öbeklerine uyar."""
    for _ in range(kez):
        s = im.copy(); p, q = im.load(), s.load()
        for y in range(1, im.height - 1):
            for x in range(1, im.width - 1):
                if not q[x, y][3]: continue
                n = [q[x + i, y + j] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)) if q[x + i, y + j][3]]
                if n and q[x, y] not in n: p[x, y] = max(set(n), key=n.count)
    return im
def kenar(im):
    """Saydamla komşu dış pikselleri siyaha çeker."""
    a = im.getchannel('A').load(); p = im.load()
    for y in range(1, im.height - 1):
        for x in range(1, im.width - 1):
            if a[x, y] and not (a[x + 1, y] and a[x - 1, y] and a[x, y + 1] and a[x, y - 1]): p[x, y] = SIYAH + (255,)
def kul(im, xs, derin, yog, tohum, y0=0, y1=411):
    """Üstten kül: ilk opak pikselin altında, aşağı indikçe seyrelir."""
    r = random.Random(tohum); p = im.load()
    for x in xs:
        y = next((y for y in range(y0, y1) if p[x, y][3] and lum(p[x, y]) > 20), None)
        if y is None: continue
        for d in range(derin):
            if r.random() < yog * (1 - d / derin) ** 1.6:
                for dx in (0, 1) if r.random() < .6 else (0,):
                    if p[x + dx, y + d][3] and lum(p[x + dx, y + d]) > 20: p[x + dx, y + d] = (KUL if d < derin * .4 else KUL2) + (255,)
def kelepce(g):
    """v5: bileği saran halka; iki dudaklı, ortası ışıklı, uçlara doğru kararan silindir."""
    p = g.load(); P = egri([(210, 163), (203, 173), (193, 180), (183, 178)][::-1]); L = seg(*P[-1], P)[1]
    for y in range(148, 196):
        for x in range(172, 222):
            n, t = seg(x, y, P); u = t / L
            if abs(n) > 5.4 or not 0 < u < 1: continue
            k = 6 - abs(u - .42) * 9; dud = 3 < abs(n) <= 4.6
            k = 0 if abs(n) > 4.6 else k + 1 if dud else 0 if 2.2 < abs(n) <= 3 else k - 1.2 - (n > 0) * .8
            p[x, y] = METAL[max(0, min(6, round(k)))] + (255,)
def kayis(o, g):
    """v5: göğüs kabarığını izleyen eğri kayış; meme altında içe döner, altında ince gölge."""
    P = egri([(316, 108), (305, 122), (294, 141), (279, 156), (263, 167), (250, 182), (241, 202)][::-1]); p, q = o.load(), g.load()
    for y in range(112, 198):
        for x in range(232, 318):
            n, t = seg(x, y, P)
            if -8.2 < n < -4 and q[x, y][:3] in RAMPA: q[x, y] = RAMPA[max(1, RAMPA.index(q[x, y][:3]) - (2 if n > -6.6 else 1))] + (255,)
    serit(o, P[::-1], 10, BEZ, True)
    for y in range(150, 164):                                           # göğüs altındaki kıvrım koyulaşır
        for x in range(262, 292):
            n, t = seg(x, y, P)
            if abs(n) < 4 and 155 < y - (x - 276) * .25 < 160 and p[x, y][:3] in BEZ: p[x, y] = BEZ[max(0, BEZ.index(p[x, y][:3]) - 1)] + (255,)
def beden():
    # dizler: kubbe yerine küçük kapak; göğüs ve karın çizgileri aynı
    at = {(150, 808), (262, 850), (250, 915), (520, 860), (640, 930)}; es = Y.CIZ[:]
    Y.CIZ[:] = [c for c in es if c[0][0] not in at] + [([(164, 862), (180, 884), (206, 884), (228, 866)], .7), ([(168, 828), (186, 818)], .4), ([(232, 800), (244, 836), (238, 872)], .5), ([(262, 790), (270, 830), (262, 880)], .5),
        ([(548, 918), (568, 934), (594, 930), (614, 910)], .7), ([(552, 872), (572, 862)], .4), ([(618, 840), (634, 872), (630, 905)], .5),
        # kaburga ve köprücük
        ([(322, 418), (352, 424), (384, 418)], .6), ([(316, 436), (340, 444), (368, 438)], .6), ([(314, 456), (336, 466), (358, 462)], .55), ([(318, 478), (336, 486), (350, 484)], .45),
        ([(470, 414), (504, 424), (548, 412)], .6), ([(490, 436), (520, 446), (560, 434)], .65), ([(500, 458), (526, 468), (558, 456)], .6), ([(508, 480), (530, 490), (548, 480)], .5),
        ([(302, 290), (340, 286), (374, 296)], .7), ([(392, 290), (440, 276), (500, 272)], .7), ([(600, 250), (640, 244)], .3), ([(606, 500), (640, 512)], .4), ([(650, 400), (676, 416)], .35)]
    g = govde(); Y.CIZ[:] = es; a = g.getchannel('A')
    a.paste(0, (0, 0), maske([D([(270, -20), (490, -20), (484, 128), (444, 172), (436, 205), (405, 226), (310, 230), (270, 150)])])); g.putalpha(a)
    ImageDraw.Draw(g).polygon(D([(290, 232), (346, 212), (440, 165), (450, 230), (405, 262), (300, 262)]), fill=ten(118) + (255,))
    p = g.load(); eski = g.copy().load(); r = random.Random(7)
    for x in range(237, 252):                                           # sol omuz çizgisi boyna bağlanır
        for y in range(105, 118):
            if y < 117 - (x - 232) * .22: p[x, y] = (0, 0, 0, 0)
    deri = lambda c: c[3] and c in {t + (255,) for t in RAMPA}
    for y in range(112, 130):                                           # 7: boyun ve omuz geçişi yuvarlak gölge
        for x in range(236, 292):
            c = p[x, y]
            if not c[3] or (c[0], c[1], c[2]) == (16, 17, 20): continue
            e = math.hypot((x - 258) / 1.5, (y - 117)); v = 146 - 62 * max(0, 1 - e / 15)
            k = max(0, min(1, (129 - y) / 5)); v = v * k + lum(c) * (1 - k)
            if lum(c) > 70 or x < 272: p[x, y] = ten(v + ((x * 3 + y * 5) % 7 - 3)) + (255,)
    for q in ([(262, 119), (261, 124), (259, 128)], [(271, 112), (269, 119), (264, 127)], [(250, 121), (254, 127)]):  # boyun kirişleri
        for (ax, ay), (bx, by) in zip(q, q[1:]):
            for i in range(by - ay + 1): p[round(ax + (bx - ax) * i / (by - ay)), ay + i] = ten(80) + (255,)
    for x in range(232, 252):                                           # omuz üst çizgisi
        for y in range(105, 125):
            if p[x, y][3]: p[x, y] = SIYAH + (255,); break
    # kuru ten: küçük öbek leke ve kısa kırışık; kas çizgilerine değmez
    tm = maske([D(q) for q in TEN]).load()
    for _ in range(330):
        x, y = r.randrange(205, 360), r.randrange(112, 305)
        if not tm[x, y] or not p[x, y][3] or lum(p[x, y]) < 76: continue
        yon = r.choice((-1, -1, 1)) if r.random() < .75 else 2
        for i, j in r.choice((((0, 0), (1, 0), (0, 1)), ((0, 0), (1, 0), (2, 0), (1, 1)), ((0, 0), (0, 1), (1, 1)), ((0, 0), (1, 0)))):
            c = p[x + i, y + j]
            if tm[x + i, y + j] and c[:3] in RAMPA and lum(c) > 76: p[x + i, y + j] = RAMPA[max(2, min(8, RAMPA.index(c[:3]) + (yon if yon < 2 else -2)))] + (255,)
    for q in ([(235, 138), (238, 141), (242, 144), (246, 146)], [(327, 158), (330, 162), (332, 166)], [(293, 236), (297, 241), (300, 247), (301, 251)]):   # eski yara izleri
        for (ax, ay), (bx, by) in zip(q, q[1:]):
            n = max(abs(bx - ax), abs(by - ay))
            for i in range(n + 1):
                x, y = round(ax + (bx - ax) * i / n), round(ay + (by - ay) * i / n); p[x, y] = ten(44) + (255,); p[x + 1, y - 1] = ten(168) + (255,) if p[x + 1, y - 1][:3] != RAMPA[1] else p[x + 1, y - 1]
                if i == n // 2: p[x, y + 1] = ten(62) + (255,)
    # 4: sargı. bacak: (eksen x üst, eksen x alt, yarı en), üst kenar, alt sınır
    al = g.getchannel('A').load()
    for x in range(238, 246):
        for y in range(292, 316):
            if x > 240 - (y > 305) * 2: p[x, y] = (0, 0, 0, 0)
    for x0, x1, xa, xb, yt, yb, eg, w in ((194, 242, 221, 222, 287, 346, .16, 22), (298, 350, 318, 336, 297, 350, .30, 20)):
        for y in range(yt - 8, yb + 8):
            for x in range(x0, x1):
                if not p[x, y][3]: continue
                f = (y - yt) / (yb - yt); cx = xa + (xb - xa) * f; u = (x - cx) / w; yay = 3.2 * (1 - u * u); ust = yt + eg * (x - cx) * .6 - yay + 3
                if y < ust or y > yb + (2 if u > 0 else 0) - yay: continue
                b = (y - yay * 1.3 + eg * (x - cx)) / 7.2; s = b - math.floor(b); k = int(math.floor(b))
                t = 3 if s < .42 else 2
                if s > .86: t = 0
                elif s < .16: t = 4
                t -= 1 if u > .38 else 0; t -= 1 if u > .72 else 0; t += 1 if -.75 < u < -.2 and s < .42 and k % 2 else 0
                if y < ust + 1: t = 0
                p[x, y] = BEZ[max(0, min(5, t))] + (255,)
    for q in ([(231, 291), (236, 298), (235, 306)], [(234, 291), (240, 296), (242, 303)]): serit(g, q, 4, BEZ)          # sargı ucu
    # 3: kelepçeler
    if V5: kelepce(g)
    else: serit(g, egri([(207, 157), (200, 167), (189, 177)]), 11, METAL); percin(g, 197, 169)
    serit(g, egri([(335, 205), (348, 208), (363, 204)]), 11, METAL); percin(g, 354, 206); percin(g, 341, 205)
    halka(g, 361, 206, 'o'); halka(g, 363, 213, 'i'); halka(g, 362, 219, 'k')
    kenar(g)
    if V5: return g
    kul(g, range(221, 236), 7, .6, 3); kul(g, range(182, 216), 5, .5, 5, 345); kul(g, range(322, 347), 6, .38, 6, 356)
    return g
PAUL = [(301, 121), (309, 110), (315, 103), (330, 102), (338, 98), (345, 98), (346, 106), (353, 106), (354, 141), (318, 140), (311, 133), (302, 127)]
def tonla(im, R, kat=1.0, ek=0, tav=255, kez=1):
    p = im.load()
    for y in range(im.height):
        for x in range(im.width):
            if p[x, y][3]: p[x, y] = sec(R, min(tav, lum(p[x, y]) * kat + ek)) + (255,)
    return oksuz(im, kez)
def giyim(g):
    o = Image.new('RGBA', TUV); k = ac('kurk_v3'); m = maske([PAUL]); om = Image.new('RGBA', TUV); om.paste(k, (0, 0), m); ky = k.copy(); ky.paste((0, 0, 0, 0), (0, 0), m)
    P = ky.load(); r = random.Random(11)
    KR = [(12, 14, 18), (24, 27, 33), (37, 41, 48), (52, 57, 65), (70, 76, 84)]; ky = tonla(ky, KR, 1.25, 2); P = ky.load()
    for y in range(80, 135):                                            # sol alt köşe yuvarlanır, uçları tutam tutam
        for x in range(280, 306):
            if P[x, y][3] and (y > 119 + (x - 283) * .95 + (x % 4 < 2) * 2 or x < 285 - (y - 112) * .0 + (y % 5 < 2)): P[x, y] = (0, 0, 0, 0)
    for _ in range(46):                                                 # tüy telleri
        x, y = r.randrange(287, 336), r.randrange(88, 128); t = r.choice((3, 4, 1)); dx = -1 if x < 312 else 1
        for i in range(r.randrange(3, 6)):
            q = (x + dx * (i // 2), y + i)
            if P[q][3] and P[q][:3] != KR[0]: P[q] = KR[t] + (255,)
    kenar(ky); o.alpha_composite(ky); ga = g.getchannel('A').load()
    kay = egri([(316, 108), (297, 131), (271, 162), (240, 200)])
    golge = g.load()
    for y in range(125, 125 if V5 else 200):                                           # kayışın tene düşen gölgesi
        for x in range(235, 305):
            n, _ = seg(x, y, kay)
            if golge[x, y][:3] in RAMPA and (3 < n < 8 or -8 < n < -3):
                sag = (x - 268) + (y - 165) * -.2
                if n * (1 if seg(x, y + 1, kay)[0] > n else -1) > 0 : golge[x, y] = RAMPA[max(1, RAMPA.index(golge[x, y][:3]) - 1)] + (255,)
    if V5: kayis(o, g)
    else: serit(o, kay, 10, BEZ, True)
    for x, y in ((292, 139), (265, 167)) if V5 else ((290, 138), (264, 169)): percin(o, x, y)
    # 2: kuşak: üç kat, hafif sarkar
    op = o.load(); sol, sag = (lambda y: 237 - max(0, y - 198) * .42), (lambda y: 305 + max(0, y - 200) * .36)
    for y in range(186, 226):
        for x in range(228, 316):
            if not ga[x, y]: continue
            u = (x - 270) / 38; yay = 5 * (1 - u * u); t = y - yay
            if not (188 <= t <= 215) or x < sol(y) or x > sag(y): continue
            b = (t - 188 + u * 2.2 * (1 if (t - 188) // 9 % 2 else -1)) / 9.2; s = b - math.floor(b)
            c = 4 if s < .2 else 3 if s < .5 else 2 if s < .84 else 0
            w = u + ((x * 5 + y * 3) % 8 - 4) * .02; c -= (w > .45) + (w > .85); c += 1 if -.6 < u < .1 and .2 <= s < .35 else 0
            if t < 189 or t > 214: c = 0
            op[x, y] = LACI[max(0, min(5, c))] + (255,)
    serit(o, egri([(240, 210), (235, 224), (238, 240)]), 8, LACI); serit(o, egri([(244, 210), (245, 226), (249, 250)]), 8, LACI)
    for (x, y), yn in (((234, 241), 0), ((245, 251), 0)):               # yırtık uç
        for i in range(8):
            for j in range(-2 + (i * 5 % 4), 5):
                if 0 <= x + i < TUV[0]: op[x + i, y + j] = (0, 0, 0, 0)
    d = ImageDraw.Draw(o); d.polygon([(235, 203), (239, 199), (245, 200), (249, 205), (247, 211), (241, 214), (235, 211)], fill=LACI[2], outline=SIYAH); d.polygon([(237, 204), (240, 201), (244, 202), (246, 205), (240, 207)], fill=LACI[4]); d.line((237, 209, 246, 207), fill=LACI[0]); d.line((239, 211, 245, 210), fill=LACI[3])
    for x in (*range(305, 318),):
        for y in range(186, 226):
            if op[x, y][3] and not op[x + 1, y][3]: op[x, y] = SIYAH + (255,)
    om = tonla(om, METAL, .80, 4, 160, 2); kenar(om); V5 or kul(om, range(312, 350), 6, .5, 8); o.alpha_composite(om); return o
def bas():
    b = ac('bas_v3'); yuz = maske([[(250, 86), (268, 86), (271, 98), (271, 113), (262, 121), (249, 121), (245, 112), (247, 98), (250, 96)]]).load()
    p = b.load(); t = tonla(b.copy(), METAL, .78, 6, 160, 2); q = t.load(); f = tonla(b.copy(), RAMPA, .86, 4, 168, 1).load()
    for y in range(TUV[1]):
        for x in range(TUV[0]):
            if p[x, y][3] and yuz[x, y]: q[x, y] = p[x, y] if y > 111 else f[x, y]
    for x, y in [(x, y) for y in range(88, 96) for x in range(253, 264)]:
        if lum(q[x, y]) < 58: q[x, y] = (8, 9, 12, 255)                  # göz çukuru boş
    for y in range(90, 97): q[243, y] = q[244, y] = (8, 9, 12, 255)
    V5 or kul(t, range(248, 284), 7, .55, 9, 52); return t
def silah():
    w = ac('balta_v3'); p = w.load(); H = maske([[(80, 80), (172, 80), (172, 146), (158, 150), (172, 178), (80, 190)]]).load(); es = w.copy().load()
    h = Image.new('RGBA', TUV); s = Image.new('RGBA', TUV); hp, sp = h.load(), s.load()
    for y in range(TUV[1]):
        for x in range(TUV[0]):
            if p[x, y][3]: (hp if H[x, y] else sp)[x, y] = p[x, y]
    h = tonla(h, METAL, .74, 4, 150, 2); hp = h.load()
    s = tonla(s, BEZ, 1.0, 2, 90, 1); a = w.getchannel('A').load()
    for y in range(120, 182):                                           # ağız kenarı açık kalır
        for x in range(88, 170):
            if hp[x, y][3] and lum(es[x, y]) > 150: hp[x, y] = (205, 212, 215, 255) if lum(es[x, y]) > 178 else (172, 180, 185, 255)
    s.alpha_composite(h); return oksuz(s)
V5 = False          # tools/kormos_v5.py açar: kül yok, kayış eğri, kelepçe halka
TURK = [(16, 92, 100), (38, 190, 196), (190, 255, 250)]
def goz():
    """Yakın göz 5x3, uzak göz 2x3, çevresinde yarı saydam hâle. Çukurlar baş katmanında boş."""
    o = Image.new('RGBA', TUV); p = o.load()
    for cx, cy, rx, ry in ((257.5, 91.5, 6.5, 4.2), (243.7, 93, 2.6, 4)):
        for y in range(84, 100):
            for x in range(240, 268):
                e = math.hypot((x - cx) / rx, (y - cy) / ry)
                if e < 1: p[x, y] = TURK[0] + (170,) if e > .62 else TURK[1] + (255,)
    for x, y in ((256, 91), (257, 91), (258, 91), (257, 92), (256, 92), (258, 92), (243, 92), (243, 93)): p[x, y] = TURK[2] + (255,)
    return o
def kur4():
    g = beden(); gy = giyim(g); R = {'beden': g, 'giyim': gy, 'bas': bas(), 'silah': silah(), 'eller': None, 'goz_isik': goz()}
    R['eller'] = eller(g); e = R['eller'].load()
    for y in range(205, 215):                                           # kelepçe elin üstünde kalır, ayrı el parçası onu örtmez
        for x in range(330, 372): e[x, y] = (0, 0, 0, 0)
    for k, im in R.items(): im.save(KL + f'yerel_ornek_v4_{k}.png')
    return R
if __name__ == '__main__':
    R = kur4()
    if len(sys.argv) > 1:
        o = ust(R, SIRA); o.alpha_composite(R['goz_isik']) if len(sys.argv) > 2 else None
        s = Image.new('RGB', (1200, 1400), (205, 210, 211)); q = o.crop((86, 30, 386, 380)).resize((1200, 1400), 0); s.paste(q, (0, 0), q); s.save(sys.argv[1] + '/v4.png')
