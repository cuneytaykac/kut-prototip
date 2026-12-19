"""Siluet karalamaları: yalnız yön gösterir, oyuna girmez. Çizim ölçeği (çırak 294 px), yüz sola. Yalnız Pillow."""
import math
from PIL import Image, ImageDraw
KAT = 4
GRI, KOYU, KEMIK, KARA = (104, 107, 114, 255), (70, 73, 80, 255), (205, 199, 185, 255), (24, 26, 31, 255)

class Tuval:
    def __init__(s, w, h): s.w, s.h = w, h; s.im = Image.new('RGBA', (w * KAT, h * KAT)); s.d = ImageDraw.Draw(s.im)
    def cok(s, n, r): s.d.polygon([(x * KAT, y * KAT) for x, y in n], fill=r)
    def top(s, x, y, a, b, r): s.d.ellipse([(x - a) * KAT, (y - b) * KAT, (x + a) * KAT, (y + b) * KAT], fill=r)
    def uzuv(s, n, r):
        """n: (x, y, yarıçap) dizisi; aralar yumuşak incelir."""
        for (x1, y1, r1), (x2, y2, r2) in zip(n, n[1:]):
            m = int(math.hypot(x2 - x1, y2 - y1)) * 2 + 1
            for i in range(m + 1):
                t = i / m; q = r1 + (r2 - r1) * t; s.top(x1 + (x2 - x1) * t, y1 + (y2 - y1) * t, q, q, r)
    def egri(s, p0, p1, p2, r1, r2, r):
        n = []
        for i in range(13):
            t = i / 12; n.append(((1 - t) ** 2 * p0[0] + 2 * t * (1 - t) * p1[0] + t * t * p2[0], (1 - t) ** 2 * p0[1] + 2 * t * (1 - t) * p1[1] + t * t * p2[1], r1 + (r2 - r1) * t))
        s.uzuv(n, r)
    def bitir(s):
        a = s.im.getchannel('A').resize((s.w, s.h), Image.BOX).point(lambda v: 255 if v > 127 else 0)
        o = s.im.convert('RGBa').resize((s.w, s.h), Image.BOX).convert('RGBA'); o.putalpha(a); return o

def silah(t, alt, ust, bas=1.0):
    """Kazma-balta: ucun ön yanında balta ağzı, arka yanında sivri kazma."""
    ux, uy = ust[0] - alt[0], ust[1] - alt[1]; b = math.hypot(ux, uy); ux, uy = ux / b, uy / b
    nx, ny = uy, -ux                                   # sapın bir yanı
    if nx > 0 or (abs(nx) < .2 and ny > 0): nx, ny = -nx, -ny   # balta ağzı sola ya da yukarı baksın
    P = lambda i, j: (ust[0] + ux * i * bas + nx * j * bas, ust[1] + uy * i * bas + ny * j * bas)
    t.uzuv([(*alt, 4), (*ust, 4)], KARA)
    t.cok([P(-4, 0), P(-6, 12), P(-25, 36), P(-10, 42), P(6, 42), P(20, 34), P(6, 12), P(6, 0)], KARA)
    k = [P(6, 0), P(8, -18), P(0, -38), P(-16, -56), P(-6, -36), P(-6, -16), P(-6, 0)]
    t.cok(k, KARA); t.top(*ust, 8 * bas, 8 * bas, KARA)

def kormos(tur, elit=False):
    t = Tuval(440, 470); g = 450; T = lambda y: g - 312 + y        # baş tepesi 0, ayak 312
    on = {'capraz': ((206, T(196)), (96, T(22)), (172, T(142)), (134, T(82))),
          'alcak': ((112, T(128)), (322, T(212)), (150, T(143)), (214, T(169))),
          'dik': ((112, T(310)), (112, T(6)), (116, T(112)), (116, T(146)))}[tur]
    alt, ust, e1, e2 = on
    omuz_u, omuz_y = (186, T(76)), (232, T(78))                      # uzak, yakın omuz
    # uzak kol ve arka bacak
    dirsek = {'capraz': (150, T(124)), 'alcak': (158, T(122)), 'dik': (150, T(118))}[tur]
    t.uzuv([(*omuz_u, 13), (*dirsek, 10), (*e2, 8)] if tur != 'alcak' else [(*omuz_u, 13), (*dirsek, 10), (*e1, 8)], KOYU)
    t.uzuv([(222, T(176), 20), (252, T(236), 14), (262, T(298), 9)], KOYU); t.cok([(228, T(312)), (234, T(300)), (272, T(294)), (276, T(312))], KOYU)
    t.uzuv([(202, T(176), 21), (172, T(234), 15), (168, T(296), 10)], GRI); t.cok([(134, T(312)), (146, T(300)), (180, T(292)), (182, T(312))], GRI)
    # gövde: geniş omuz, ince bel
    t.cok([(176, T(62)), (214, T(56)), (252, T(70)), (254, T(104)), (236, T(140)), (228, T(166)), (192, T(166)), (184, T(140)), (166, T(108)), (164, T(80))], GRI)
    t.cok([(186, T(156)), (234, T(156)), (246, T(206)), (236, T(222)), (230, T(212)), (220, T(232)), (212, T(216)), (200, T(228)), (192, T(212)), (182, T(220))], KOYU)
    t.uzuv([(208, T(66), 13), (200, T(44), 12)], GRI); t.top(192, T(24), 19, 24, GRI); t.cok([(174, T(26)), (178, T(48)), (200, T(50)), (206, T(30))], GRI)
    t.cok([(184, T(92)), (200, T(86)), (212, T(98)), (206, T(116)), (190, T(114))], KARA)   # göğüs oyuğu
    if elit:
        t.cok([(170, T(70)), (214, T(62)), (246, T(78)), (240, T(128)), (186, T(130)), (168, T(104))], KARA)
        t.top(192, T(18), 22, 20, KARA); t.cok([(170, T(14)), (172, T(34)), (214, T(34)), (214, T(14))], KARA)
        t.egri((176, T(8)), (140, T(0)), (146, T(-36)), 7, 1.5, KEMIK); t.egri((208, T(6)), (246, T(2)), (238, T(-36)), 7, 1.5, KEMIK)
        t.top(184, T(76), 25, 23, KARA)
    silah(t, alt, ust, 1.35 if elit else 1.0)
    dy = {'capraz': (226, T(134)), 'alcak': (240, T(130)), 'dik': (196, T(140))}[tur]
    el = e2 if tur == 'alcak' else e1
    t.uzuv([(*omuz_y, 15), (*dy, 12), (*el, 10)], GRI); t.top(*el, 10, 10, GRI); t.top(*(e1 if tur == 'alcak' else e2), 9, 9, KOYU)
    t.top(236, T(76), 27 if elit else 24, 25 if elit else 22, KARA)
    o = t.bitir()
    if elit: o = o.resize((round(o.width * 1.28), round(o.height * 1.28)), 0)
    return o.crop(o.getbbox())

# domuz: gövde v2'den (1,27 uzatılmış), kafa silinir, yerine düz yaban domuzu kafası
KAFA = [(0, 118), (70, 120), (104, 126), (118, 150), (122, 205), (112, 226), (98, 226), (98, 262), (0, 262)]
CAPRAZ = [(196, 140), (206, 132), (222, 130), (236, 138), (238, 160), (232, 186), (222, 200), (208, 198), (200, 178), (196, 160)]
def domuz_kafasiz(d):
    m = Image.new('L', d.size, 0); ImageDraw.Draw(m).polygon(KAFA, fill=255)
    a = d.getchannel('A'); a.paste(0, (0, 0), m); d = d.copy(); d.putalpha(a)
    ImageDraw.Draw(d).polygon(CAPRAZ, fill=GRI)                       # çapraz kemikler kapanır: istenmeyen şey referansta kalmaz
    return d.resize((round(d.width * 1.27), d.height), 0)

def domuz_kafa(tur, w, h):
    """A: uzun ve düz; B: ağır alın, iri diş; C: yere yakın, hamleye hazır."""
    t = Tuval(w, h)
    k, dy, sx, dis = {'A': (1.0, 0, 0, 1.0), 'B': (1.14, -4, 8, 1.35), 'C': (1.0, 20, 0, 1.1)}[tur]
    ox, oy = 152, 168   # ense; kafa 30 px sağa kaydırılmış tuvalde çizilir
    R = lambda x, y: (30 + ox + (x - ox) * k + sx * (ox - x) / 60, oy + (y - oy) * k + dy * max(0, min(1, (ox - x) / 60)))
    C = lambda n: [R(*p) for p in n]
    for i in range(7):                                                # ense yelesi: kafadan kambura
        x = 130 + i * 11; y = 126 - i * 9; t.cok([(x - 5, y + 14), (x - 3, y - 15), (x + 10, y + 10)], KEMIK)
    t.cok(C([(112, 124), (106, 98), (126, 116), (130, 130)]), KOYU)                 # uzak kulak
    t.cok(C([(176, 104), (126, 116), (98, 133), (66, 158), (36, 181), (20, 190), (14, 192), (12, 214), (20, 218), (34, 219), (58, 225), (88, 232), (118, 230), (150, 224), (180, 206)]), GRI)
    t.cok(C([(20, 188), (12, 189), (8, 202), (10, 218), (19, 220), (22, 204)]), KOYU)  # burun ucu diski
    t.cok(C([(118, 130), (118, 98), (140, 122), (138, 138)]), KOYU)                 # yakın kulak
    t.cok(C([(104, 132), (78, 151), (84, 163), (112, 146)]), KARA)                  # alın demiri
    t.top(*R(87, 172), 4, 3.4, KARA)                                                # göz çukuru
    t.uzuv([(*R(26, 213), 1.2), (*R(62, 216), 1.2)], KARA)                          # ağız
    for (a, b, c, q) in ((R(52, 217), R(30, 214), R(37, 180), 4), (R(72, 220), R(42, 219), R(53, 172), 6.5)):   # uzak ve yakın diş: alt çeneden
        t.egri(a, b, (c[0], a[1] + (c[1] - a[1]) * dis), q * min(1.25, dis), 1.2, KARA)
    return t.bitir()

def domuz(d, tur):
    g = domuz_kafasiz(d); o = Image.new('RGBA', (g.width + 60, g.height + 40)); o.alpha_composite(g, (40, 0))
    o.alpha_composite(domuz_kafa(tur, o.width, o.height), (0, 0)); return o.crop(o.getbbox())
def golge(im, r=(44, 46, 52)):
    o = Image.new('RGBA', im.size, r + (255,)); o.putalpha(im.getchannel('A')); return o
