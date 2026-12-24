"""Savunan Körmös'ün tek pozu: balta göğsün önünde yatay, dizler kırık, gövde öne eğik (24 Aralık 2026, kredisiz).
Kaynak yalnız onaylı çizimler: v6 katmanları (gövde, uzak kol, kuşak, baş, balta) ve oyundaki vuruşun üç karesi
(1: yakın omuz, demir, kürk, üst kol; 4: yatay sapı tutan yakın el ve bileklik; 11: bacaklar). Parçalar eklemden döner.
Eldeki parçaların birleştiği yerde kalan küçük delik ve açık kenarlar betikle kapatılır; sayısı ekrana yazılır.
kul_bozkiri klasöründe: python -B tools/kormos_savunma.py [çıktı klasörü]   (verilmezse kormos/anim/savunma)"""
import math, os, sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter
V6 = 'kormos/kormos_v6_'; KARE = 'kormos/anim/vurus_kare/%02d.png'
UST = 100                                   # kalkmış kollar için üst pay; aşağıdaki bütün noktalar v6 çiziminin noktaları
TUV, BOY = (539, 411 + UST), (539, 411)
KOK = (266, 371)                            # ayakların arası, yer
SIRA = ('body', 'cloth', 'iron', 'head', 'weapon', 'hands')
KOYU = (14, 16, 20, 255)                    # kontur (vuruş karelerindeki)


def v6(ad):
    o = Image.new('RGBA', TUV); o.paste(Image.open(V6 + ad + '.png').convert('RGBA'), (0, UST)); return o
def kare(n): return Image.open(KARE % n).convert('RGBA').crop((76, 246 - UST, 76 + TUV[0], 246 + 411))
def maske(*P):
    m = Image.new('L', TUV); d = ImageDraw.Draw(m)
    for p in P: d.polygon([(x, y + UST) for x, y in p], fill=255)
    return m
def kes(im, *P):
    o = im.copy(); o.putalpha(ImageChops.multiply(im.getchannel('A'), maske(*P))); return o
def cikar(im, *P):
    o = im.copy(); o.putalpha(ImageChops.subtract(im.getchannel('A'), maske(*P))); return o
def don(v, a):
    r = math.radians(a); return v[0] * math.cos(r) - v[1] * math.sin(r), v[0] * math.sin(r) + v[1] * math.cos(r)
def git(p, a, b, ac):
    """b eklemi a'ya bağlı; a p'ye taşınıp parça ac derece dönünce b nereye gider (saat yönü artı)"""
    v = don((b[0] - a[0], b[1] - a[1]), ac); return p[0] + v[0], p[1] + v[1]
def koy(im, p0, p1, ac, ters=False, Q=6):
    """p0 çevresinde ac derece döndürür, p0'ı p1'e götürür. Alan ortalaması; saydamlık ikili kalır. ters: önce p0 çizgisinde baş aşağı"""
    c, s = math.cos(math.radians(ac)), math.sin(math.radians(ac)); (x0, y0), (x1, y1) = (p0[0], p0[1] + UST), (p1[0], p1[1] + UST)
    a = [c, s, (x0 - c * x1 - s * y1) * Q, -s, c, (y0 + s * x1 - c * y1) * Q]
    if ters: a[3], a[4], a[5] = -a[3], -a[4], 2 * y0 * Q - a[5]
    b = im.convert('RGBa').resize((TUV[0] * Q, TUV[1] * Q), 0).transform((TUV[0] * Q, TUV[1] * Q), Image.AFFINE, a, 0)
    o = b.resize(TUV, Image.BOX).convert('RGBA'); o.putalpha(o.getchannel('A').point(lambda v: 255 if v >= 128 else 0)); return o


# ------------------------------------------------------------ duruşun sayıları
EGIK, INIS = 11, 24                         # gövdenin öne eğimi (derece), kalçanın alçalması (piksel)
BEL, BEL1 = (272, 200), (268, 200 + INIS)
KOL, ONKOL = 12, 20                         # uzak üst kolun ve önkolun dönüşü (saat yönü artı)
SAP = 27.65                                 # v6'da sapın eğimi; bu kadar geri dönünce tam yatay
YAKIN_X, BILEK = 288, -20                   # yakın yumruğun yeri, önkolunun yatıklığı
BALTA_ILERI = 10                            # balta yumruğun içinde öne kayar


def egik(p): return git(BEL1, BEL, p, -EGIK)
def kontur(im):
    """Parçanın kendi kenarına 1 piksel koyu çizgi"""
    a = im.getchannel('A'); ic = a.filter(ImageFilter.MinFilter(3)); o = im.copy(); o.paste(KOYU, (0, 0), ImageChops.subtract(a, ic)); return o
def ten(m, y0, y1):
    """Kumaşın altında kalan, görünmeyen deri: v6'daki gibi soldan sağa düz gölge"""
    x0, _, x1, _ = m.getbbox(); o = Image.new('RGBA', TUV); d = ImageDraw.Draw(o)
    for x in range(x0, x1): t = (x - x0) / (x1 - x0); d.line((x, 0, x, TUV[1]), fill=tuple(round(a + (b - a) * t) for a, b in zip((150, 160, 162), (62, 68, 76))) + (255,))
    o.putalpha(m); return o


def kur():
    bed, giy, bas, sil, eli = (v6(a) for a in ('beden', 'giyim', 'bas', 'silah', 'eller')); k1, k4, k11 = kare(1), kare(4), kare(11)
    K = {k: Image.new('RGBA', TUV) for k in SIRA}; ust = lambda k, im: K[k].alpha_composite(im)
    # --- alt yarı: leğen ve ön uyluk v6'dan, baldırlar, çizmeler ve arka bacak 11. kareden; sargının altındaki deri v6'dan
    ust('body', koy(kes(bed, [(226, 196), (316, 196), (313, 224), (283, 224), (276, 244), (244, 232)]), BEL, BEL1, -3))
    ust('body', koy(kes(bed, [(281, 222), (316, 222), (322, 262), (300, 280), (281, 268)]), (300, 224), (297, 248), 0))   # arka uyluğun üstü (11. karede topuz örtüyor)
    sag = [(297, 328), (304, 328), (311, 326), (320, 319), (325, 311), (326, 303), (324, 298), (329, 297), (335, 300), (338, 312), (343, 327), (350, 335), (354, 346), (356, 352), (350, 353), (338, 351), (322, 353), (320, 346), (309, 338), (297, 333)]
    sol = [(165, 291), (180, 291), (192, 295), (201, 299), (206, 299), (210, 308), (210, 322), (200, 325), (199, 329), (190, 339), (189, 350), (186, 354), (170, 355), (157, 349), (158, 338), (162, 330), (164, 318), (165, 304)]
    for sargi, kemik, p, a in ((sag, [(302, 288), (348, 288), (352, 354), (318, 354)], ((322, 292), (312, 316)), -26), (sol, [(200, 282), (240, 282), (238, 348), (206, 348)], ((214, 284), (187, 290)), 15)):
        m = ImageChops.multiply(k11.getchannel('A'), maske(sargi)); d = ten(m, 0, 0); b = koy(kes(bed, kemik), *p, a); d.alpha_composite(b); d.putalpha(m); ust('body', d); ust('cloth', kes(k11, sargi))
    ust('body', cikar(kes(k11, [(272, 246), (290, 244), (303, 244), (311, 250), (317, 262), (319, 295), (328, 296), (334, 300), (358, 340), (358, 372), (314, 372), (314, 360), (321, 352), (298, 332), (284, 318), (272, 300), (272, 273), (283, 270), (286, 262), (285, 250)]), sag))
    ust('body', koy(kes(bed, [(228, 206), (246, 212), (262, 240), (262, 250), (244, 276), (236, 288), (196, 289), (192, 268), (206, 252)]), (214, 277), (184, 286), 33))
    ust('body', kes(k11, [(157, 347), (170, 354), (187, 353), (187, 374), (122, 374), (122, 362)]))
    # --- uzak kol: omuz, dirsek, bilek, yumruk; balta yumruğa bağlı
    S, E, W, C = (234, 138), (222, 188), (196, 160), (184, 145); S1 = egik(S); E1 = git(S1, S, E, KOL); W1 = git(E1, E, W, ONKOL); C1 = git(W1, W, C, -SAP); C1 = (C1[0], round(C1[1]))
    yumruk = koy(kes(eli, [(150, 110), (210, 110), (210, 175), (150, 175)]), C, C1, -SAP)
    ust('body', koy(kes(bed, [(219, 110), (246, 110), (246, 135), (240, 177), (231, 190), (222, 195), (212, 190), (219, 168), (215, 158), (221, 148)]), S, S1, KOL))
    ust('body', koy(kes(bed, [(184, 170), (188, 158), (203, 153), (219, 167), (228, 172), (232, 184), (224, 195), (206, 195)]), E, E1, ONKOL)); ust('body', yumruk)
    ust('cloth', koy(kes(giy, [(187, 154), (226, 154), (226, 196), (213, 196), (212, 180), (199, 191), (190, 181), (185, 172)]), E, E1, ONKOL))
    Z = (199, 183); ust('cloth', koy(kes(giy, [(180, 181), (194, 181), (200, 193), (205, 181), (216, 181), (216, 222), (180, 222)]), Z, git(E1, E, Z, ONKOL), 0))   # zincir sarkar, dönmez
    # --- gövde, kayış, kuşak, peştamal
    ust('body', koy(cikar(kes(bed, [(150, 80), (320, 80), (320, 206), (238, 206), (225, 200)]), [(311, 100), (303, 143), (312, 162), (312, 170), (316, 260), (380, 260), (380, 100)], [(150, 113), (226, 113), (231, 133), (231, 150), (237, 159), (240, 176), (243, 184), (238, 200), (150, 200)]), BEL, BEL1, -EGIK))
    ust('cloth', koy(kes(giy, [(238, 120), (320, 120), (256, 193), (238, 193)]), BEL, BEL1, -EGIK))
    ust('cloth', koy(kes(giy, [(226, 194), (236, 188), (320, 186), (320, 226), (285, 226), (285, 304), (247, 304), (243, 288), (243, 245), (226, 245)]), BEL, BEL1, -3))
    # --- yakın omuz: 1. kare; demirin altında v6'nın çıplak omzu
    U = lambda *P: [(x, y - 100) for x, y in P]; P0 = (333, 125); P1 = egik((328, 120)); A = 2 - EGIK
    ust('body', koy(kes(bed, [(306, 106), (346, 106), (346, 150), (306, 150)]), (326, 128), git(P1, P0, (330, 130), A), 10 - EGIK))
    ust('body', koy(kes(k1, U((312, 222), (303, 232), (299, 240), (298, 257), (291, 262), (296, 269), (303, 280), (309, 292), (312, 294), (318, 293), (326, 289), (331, 281), (332, 271), (340, 262), (342, 254), (346, 240), (330, 215))), P0, P1, A))
    ust('cloth', koy(kes(k1, U((288, 206), (296, 198), (300, 201), (306, 199), (311, 190), (312, 186), (322, 183), (333, 184), (342, 190), (351, 198), (355, 206), (358, 216), (352, 212), (341, 206), (333, 204), (325, 203), (318, 206), (311, 210), (311, 223), (304, 228), (296, 223), (290, 222))), P0, P1, A))
    ust('iron', koy(kes(k1, U((311, 213), (318, 206), (325, 202), (329, 200), (333, 204), (341, 206), (352, 211), (357, 216), (362, 224), (359, 229), (358, 237), (355, 244), (351, 249), (343, 255), (338, 251), (330, 244), (322, 238), (314, 234), (312, 228))), P0, P1, A))
    # --- yakın el, bileklik, dirsek: 4. kare (baltayı başının üstünde yatay tuttuğu an)
    Y = lambda *P: [(x - 76, y - 246) for x, y in P]; (n0,), (w0,) = Y((395, 261)), Y((393, 271)); N1 = (YAKIN_X, C1[1]); w1 = git(N1, n0, w0, 0)
    el = koy(kes(k4, Y((377, 248), (390, 245), (402, 246), (413, 250), (416, 258), (413, 266), (410, 273), (401, 270), (390, 269), (380, 272), (377, 272))), n0, N1, -7)
    ust('body', el); ust('body', kontur(koy(kes(k4, Y((371, 303), (374, 290), (392, 286), (406, 292), (408, 303), (404, 305), (398, 308), (390, 309), (381, 308), (374, 305))), w0, w1, BILEK)))
    ust('cloth', koy(kes(k4, Y((370, 283), (376, 276), (385, 271), (395, 269), (403, 272), (409, 280), (411, 290), (410, 299), (405, 301), (400, 294), (392, 292), (384, 292), (376, 296), (371, 301))), w0, w1, BILEK))
    ust('hands', el); ust('hands', yumruk)
    q = egik((265, 82)); bk = (round(q[0] - 265), round(q[1] - 82) + 6); ust('head', koy(bas, (0, 0), bk, 0))
    # --- balta: bıçağı yukarı; sapın kenarı tek düz çizgi
    b = koy(sil, C, (C1[0] - BALTA_ILERI, C1[1]), SAP, ters=True); p = b.load(); y0, y1 = C1[1] + UST - 5, C1[1] + UST + 5
    for x in range(round(C1[0]), 352 - BALTA_ILERI):
        for y in range(y0 - 3, y1 + 4):
            if not y0 <= y <= y1: p[x, y] = (0, 0, 0, 0)
            elif y in (y0, y1) or not p[x, y][3]: p[x, y] = KOYU
    ust('weapon', b); K = {k: v.crop((0, UST, 539, 411 + UST)) for k, v in K.items()}
    print('yumruklar', [round(v, 1) for v in C1 + N1], '| baş', bk, '| omuz demiri', K['iron'].getbbox()); temizle(K, bk); return K, bk


def temizle(K, bk):
    """Artık parçaları siler, kapalı delikleri doldurur, siluetin açık kenarına koyu çizgi çeker; hepsini sayar"""
    w, h = BOY; P = {k: v.load() for k, v in K.items()}; say = dict(artik=0, delik=0, kurk_arasi=0, kontur=0)
    dolu = lambda x, y: any(P[k][x, y][3] for k in SIRA)
    def parca(istenen, kom):
        gor, L = set(), []
        for y in range(h):
            for x in range(w):
                if (x, y) in gor or dolu(x, y) != istenen: continue
                Y, G = [(x, y)], []; gor.add((x, y))
                while Y:
                    c = Y.pop(); G.append(c)
                    for i, j in kom:
                        n = (c[0] + i, c[1] + j)
                        if n not in gor and 0 <= n[0] < w and 0 <= n[1] < h and dolu(*n) == istenen: gor.add(n); Y.append(n)
                L.append(G)
        return sorted(L, key=len, reverse=True)
    D4 = ((1, 0), (-1, 0), (0, 1), (0, -1)); D8 = D4 + ((1, 1), (1, -1), (-1, 1), (-1, -1))
    for G in parca(True, D8)[1:]:
        say['artik'] += len(G)
        for c in G:
            for k in SIRA: P[k][c] = (0, 0, 0, 0)
    for x0, y0, x1, y1, k in ((293, 209, 301, 214, 'cloth'), (160, 283, 167, 290, 'body')):   # elle: kuşağın üstünde kalan sap artığı, ön dizin dışındaki kıymık
        for y in range(y0, y1):
            for x in range(x0, x1): P[k][x, y] = (0, 0, 0, 0)
    say['kiymik'] = 0                       # gövde ve balta siluetinden dışarı sarkan bir iki piksellik koyu kıymıklar (zincir, saçak, kürk kalır)
    for _ in range(3):
        L = [(x, y) for y in range(1, h - 1) for x in range(1, w - 1) if (P['body'][x, y][3] or P['weapon'][x, y][3]) and not any(P[k][x, y][3] for k in ('cloth', 'iron', 'head')) and sum(dolu(x + i, y + j) for i, j in D4) < 2 and sum(dolu(x + i, y + j) for i, j in D8) < 4]
        for c in L:
            for k in ('body', 'weapon', 'hands'): P[k][c] = (0, 0, 0, 0)
        say['kiymik'] += len(L)
    for G in parca(False, D4)[1:]:
        cx = sum(c[0] for c in G) / len(G); cy = sum(c[1] for c in G) / len(G); print('kapalı boşluk', len(G), 'yer', round(cx), round(cy), end='')
        if len(G) > 60 or cx < 200: print(' (kalır)'); continue
        print(' (doldu)'); say['delik'] += len(G); kalan = set(G)
        while kalan:
            for c in sorted(kalan):
                n = [P['body'][c[0] + i, c[1] + j] for i, j in D8 if P['body'][c[0] + i, c[1] + j][3]] or [KOYU]; P['body'][c] = tuple(sum(q[i] for q in n) // len(n) for i in range(3)) + (255,); kalan.discard(c)
    sahip = lambda x, y: next((k for k in reversed(SIRA) if P[k][x, y][3]), None)
    yakin = lambda k, x, y: any(P[k][x + i, y + j][3] for i in (-2, -1, 0, 1, 2) for j in (-2, -1, 0, 1, 2)); x0, y0, x1, y1 = K['iron'].getbbox(); L = []
    for y in range(y0 - 3, y1 + 3):
        for x in range(x0 - 3, x1 + 3):
            if sahip(x, y) == 'body' and yakin('iron', x, y) and yakin('cloth', x, y): L.append((x, y))
    for c in L: P['cloth'][c] = KOYU
    say['kurk_arasi'] = len(L); L = []
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            k = sahip(x, y)
            if k and k != 'head' and sum(P[k][x, y][:3]) > 150 and not all(dolu(x + i, y + j) for i, j in D4): L.append((k, x, y))
    for k, x, y in L: P[k][x, y] = KOYU
    say['kontur'] = len(L); print(say)


def birles(K):
    o = Image.new('RGBA', BOY)
    for k in SIRA: o.alpha_composite(K[k])
    return o


if __name__ == '__main__':
    D = (sys.argv[1] if len(sys.argv) > 1 else 'kormos/anim/savunma') + '/'; os.makedirs(D, exist_ok=True); K, bk = kur()
    for k, im in K.items(): im.save(D + k + '.png')
    birles(K).save(D + 'birlesik.png')
