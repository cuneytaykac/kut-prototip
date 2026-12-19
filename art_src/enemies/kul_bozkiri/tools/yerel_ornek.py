"""YEREL TASLAK (kredisiz, oyuna alınmaz): taş dev gövdesi -> ölü savaşçı. kormos/yerel_ornek_{govde,bas,balta,eller,omuz,kurk}.png
Çatlaklar komşu tenle dolar, kas çizgileri elle çekilir; baş ve kürk Deneme 2'den, balta başı Gemini karesinden, sap eski kazmadan.
Koordinatlar gövde görüntüsünün 4 katında ölçüldü (D = /4)."""
import math, sys
from PIL import Image, ImageDraw, ImageFilter, ImageChops
from kormos_parca import *
from gemini_kare import soguk
TUV, OX, OY = (539, 411), 164, 59
D = lambda l: [(OX + x / 4, OY + y / 4) for x, y in l]
TEN = [[(230, 225), (300, 225), (330, 215), (400, 225), (440, 160), (480, 130), (620, 195), (716, 260), (716, 385), (765, 482), (660, 545), (630, 480), (590, 440), (570, 535), (300, 535), (300, 470), (240, 538), (214, 400), (230, 360)],
       [(240, 622), (312, 640), (316, 860), (300, 900), (312, 955), (230, 975), (150, 985), (125, 930), (120, 830), (170, 740), (200, 700)],
       [(478, 655), (602, 660), (650, 850), (708, 930), (706, 985), (560, 1015), (500, 940), (472, 870)]]
SIL = [[(312, 425), (400, 415), (560, 395), (572, 450), (566, 537), (300, 537), (306, 470)], [(170, 655), (306, 655), (306, 800), (170, 800)], [(484, 750), (640, 750), (652, 865), (500, 865)],
       [(430, 265), (526, 272), (526, 345), (425, 345)], [(276, 295), (366, 292), (366, 360), (272, 350)], [(590, 200), (705, 215), (708, 350), (600, 350)]]
# kas çizgileri: (noktalar, koyuluk 0..1)
CIZ = [([(268, 300), (266, 350), (285, 382), (325, 398), (362, 392), (376, 372)], 1), ([(376, 372), (374, 330), (378, 290)], .7), ([(376, 372), (405, 396), (450, 404), (500, 396), (540, 368), (556, 335)], 1),
       ([(300, 284), (345, 280), (378, 290)], .6), ([(378, 290), (430, 270), (530, 262), (556, 220)], .7), ([(556, 335), (575, 290), (592, 250), (590, 215)], .6), ([(556, 335), (575, 366), (630, 378), (705, 362)], 1),
       ([(575, 372), (610, 415), (640, 458), (690, 470)], .9), ([(690, 470), (705, 430), (708, 395)], .5), ([(438, 180), (436, 225), (420, 262)], .35), ([(470, 150), (466, 205), (476, 250)], .5),
       ([(232, 362), (262, 385), (298, 412), (302, 462)], .9), ([(236, 440), (262, 462), (290, 460)], .5), ([(255, 300), (250, 340)], .4),
       ([(436, 408), (430, 450), (432, 500), (436, 533)], .8), ([(352, 440), (395, 448), (430, 444), (480, 448), (520, 436)], .7), ([(346, 486), (392, 494), (432, 490), (484, 494), (524, 482)], .7), ([(330, 420), (338, 470), (332, 530)], .6), ([(536, 412), (530, 470), (542, 530)], .7),
       ([(500, 408), (540, 420), (566, 412)], .5), ([(512, 428), (548, 442), (568, 436)], .5), ([(312, 432), (334, 428)], .5), ([(306, 448), (328, 442)], .5), ([(308, 466), (330, 458)], .45), ([(514, 446), (544, 460), (562, 456)], .5), ([(516, 464), (540, 476), (556, 474)], .45), ([(400, 410), (384, 424), (358, 430)], .5), ([(462, 410), (480, 422), (506, 426)], .5),
       ([(612, 232), (628, 262), (618, 290), (634, 318)], .3), ([(664, 492), (690, 500), (700, 480)], .3), ([(556, 690), (566, 716), (556, 742), (568, 770)], .3),
       ([(262, 640), (238, 700), (214, 760), (200, 800)], .5), ([(150, 808), (190, 796), (240, 812), (262, 850), (240, 905), (190, 925), (150, 915)], .5), ([(262, 850), (290, 800), (300, 740)], .5), ([(250, 915), (270, 945)], .5),
       ([(560, 670), (584, 740), (600, 810)], .5), ([(520, 860), (556, 842), (610, 850), (636, 885), (625, 945), (590, 972), (545, 962)], .5), ([(520, 860), (505, 800), (498, 730)], .5), ([(640, 930), (670, 960), (690, 975)], .5)]
def maske(ps, b=TUV):
    m = Image.new('L', b); d = ImageDraw.Draw(m)
    for p in ps: d.polygon(p, fill=255)
    return m
RAMPA = [(24, 26, 30), (44, 47, 52), (61, 66, 72), (78, 84, 90), (94, 101, 106), (111, 118, 122), (128, 135, 137), (145, 152, 152), (163, 169, 167)]
def ten(v): return min(RAMPA, key=lambda c: abs(lum(c) - v))
def govde():
    g = Image.open(KL + 'govde_v1.png').convert('RGBA'); W, H = TUV; p = g.load(); A = g.getchannel('A')
    ic = A.filter(ImageFilter.MinFilter(3)); t = ImageChops.multiply(maske([D(q) for q in TEN]), ic)
    L = Image.new('L', TUV); lp = L.load()
    for y in range(H):
        for x in range(W): lp[x, y] = int(lum(p[x, y])) if p[x, y][3] else 0
    kap = L.filter(ImageFilter.MaxFilter(7)).filter(ImageFilter.MinFilter(7)); k = kap.load(); tp = t.load(); sp = maske([D(q) for q in SIL]).load()
    bil, bos = {}, set()
    for y in range(H):
        for x in range(W):
            if not tp[x, y]: continue
            v = lp[x, y]; c = p[x, y]
            if sp[x, y] or v < 66 or v > 172 or c[0] - c[2] > 8 or k[x, y] - v > 14: bos.add((x, y))
            else: bil[x, y] = v
    b2 = {q for q in bil if any((q[0] + i, q[1] + j) in bos for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)))}
    for q in b2: bos.add(q); del bil[q]
    f = dict(bil)
    for q in bos:                                   # ilk değer: en yakın bilinen
        for r in range(1, 40):
            n = [bil[z] for i in range(-r, r + 1) for z in ((q[0] + i, q[1] - r), (q[0] + i, q[1] + r), (q[0] - r, q[1] + i), (q[0] + r, q[1] + i)) if z in bil]
            if n: f[q] = sum(n) / len(n); break
        else: f[q] = 115
    for _ in range(160):                            # yayılma
        for q in bos:
            n = [f[z] for z in ((q[0] + 1, q[1]), (q[0] - 1, q[1]), (q[0], q[1] + 1), (q[0], q[1] - 1)) if z in f]
            if n: f[q] = sum(n) / len(n)
    F = Image.new('L', TUV, 112); fp = F.load()
    for q, v in f.items(): fp[q] = int(v)
    F = F.filter(ImageFilter.MedianFilter(5)); 
    # hacim: ışık sol üstten; kenara yakın sağ ve alt koyulaşır
    u = t.filter(ImageFilter.GaussianBlur(5)); kay = ImageChops.offset(u, 4, 5).load(); ge = ImageChops.offset(u, -4, -5).load(); fp = F.load()
    G = Image.new('L', TUV, 0); gp = G.load()
    for y in range(H):
        for x in range(W):
            if tp[x, y]: gp[x, y] = max(40, min(170, int(fp[x, y] * 1.06 + (ge[x, y] - kay[x, y]) * .16)))
    # çökük karın ve kaburga altı: elle gölge
    s = Image.new('L', (W * 4, H * 4)); d = ImageDraw.Draw(s); X = lambda l: [(4 * OX + x, 4 * OY + y) for x, y in l]
    d.polygon(X([(330, 400), (400, 420), (470, 420), (560, 395), (572, 450), (566, 536), (520, 536), (524, 450), (434, 428), (346, 446), (336, 536), (300, 536), (312, 440)]), fill=70)
    for a in ((352, 452, 424, 482), (440, 452, 516, 480), (350, 498, 426, 530), (440, 498, 520, 530)): d.ellipse((4 * OX + a[0], 4 * OY + a[1], 4 * OX + a[2], 4 * OY + a[3]), outline=45, width=8)
    for q, c in CIZ:                                # çizginin altına yumuşak gölge
        d.line(X([(x + 4, y + 7) for x, y in q]), fill=int(48 * c), width=18, joint='curve')
    s = s.filter(ImageFilter.GaussianBlur(5)).resize(TUV, Image.BOX).load()
    z = Image.new('L', (W * 4, H * 4)); d = ImageDraw.Draw(z)
    for q, c in CIZ: d.line(X(q), fill=int(255 * c), width=6, joint='curve')
    z = z.resize(TUV, Image.BOX).load()
    o = g.copy(); op = o.load()
    for y in range(H):
        for x in range(W):
            c = p[x, y]
            if not c[3]: continue
            if tp[x, y]:
                h = math.sin(x * .31 + math.sin(y * .23) * 2) + math.sin(y * .37 + math.sin(x * .19) * 2)     # solmuş, lekeli ölü ten
                v = gp[x, y] - s[x, y] - (9 if h > 1.15 and not (238 <= x <= 252 and 130 <= y <= 143) else 0); v = v * (1 - z[x, y] / 255) + 34 * z[x, y] / 255; op[x, y] = ten(v) + (255,)
            else:
                v = lum(c); yx, yy = (x - OX) * 4, (y - OY) * 4
                if 290 < yx < 580 and 528 < yy < 562 and v > 70: v = 42      # kuşağın üstünde kalan taş kırıntısı
                if yy > 1120 and yx > 590: v = v * .50 + 6     # taş burun -> çizme burnu
                el = (yx < 156 and yy < 440) or (yx > 645 and yy > 605 and yy < 760)
                op[x, y] = (ten(min(v * 1.06, 168)) if el and v > 40 else tuple(int(min(255, v * m)) for m in (.96, 1, 1.07))) + (255,)
    return o
KB, CENE, YER_C = .106, (210, 745), (OX + 91, OY + 60)
BAS = [(270, 12), (342, 12), (342, 90), (390, 125), (475, 185), (530, 255), (566, 335), (566, 412), (585, 450), (648, 500), (625, 570), (562, 612), (515, 600), (500, 625), (420, 684), (385, 694), (368, 682), (325, 705), (275, 750), (142, 752), (142, 694), (92, 694), (82, 600), (70, 540), (82, 458), (52, 458), (52, 362), (82, 335), (92, 250), (165, 160), (235, 130), (242, 90), (268, 78)]
KURK = [[(575, 455), (600, 440), (690, 425), (830, 420), (1000, 500), (1060, 540), (1140, 630), (1140, 920), (1070, 950), (800, 930), (670, 800), (640, 860), (520, 870), (480, 790), (495, 690), (520, 610), (640, 560)]]     # öndeki kürk parçası atıldı: sakal gibi okunuyordu
def v2():
    r, g, b = Image.open(KL + 'el_govde_v2_ham.png').convert('RGB').split(); m = ImageChops.lighter(r, b); a = ImageChops.subtract(g, m).point(lambda v: 0 if v > 60 else 255)
    return Image.merge('RGBA', [r, ImageChops.darker(g, m.point(lambda v: min(255, v + 6))), b, a])
def v2_parca(T, ps, par=1.0):
    m = maske([[(x + 680, y + 20) for x, y in p] for p in ps], T.size); o = T.copy(); o.putalpha(ImageChops.multiply(m, T.getchannel('A')))
    b = 4; q = bindir((TUV[0] * b, TUV[1] * b), o, (CENE[0] + 680, CENE[1] + 20), (YER_C[0] * b, YER_C[1] * b), KB * b)
    return sade(indir(q, 1 / b), par)
def sade(q, par=1.0, n=22):
    q = soguk(q); a = q.getchannel('A'); c = q.convert('RGB').point(lambda v: min(255, int(v * par))).quantize(n, kmeans=3, dither=Image.NONE).convert('RGBA'); c.putalpha(a); return c
def cene(b):
    """v2: bıyık altındaki koyu alan ten olur; bıyık iki ince uçla sarkar, çene alttan ince çizgiyle kapanır. Elle piksel."""
    p = b.load(); K, S = (14, 16, 20, 255), (38, 41, 47, 255)
    # y: (çizgi x, ten sol, ten sağ, çizgi x)
    SIRA = {111: (246, 250, 260, 0), 112: (246, 249, 260, 0), 113: (246, 247, 268, 269), 114: (246, 247, 267, 268), 115: (247, 248, 266, 267), 116: (247, 248, 265, 266), 117: (248, 249, 264, 265), 118: (249, 250, 262, 263)}
    for y in range(111, 124):
        for x in range(243, 272):
            if y > 112 or (247 <= x <= 262): 
                if p[x, y][3] and not (249 <= x <= 260 and y <= 112): p[x, y] = (0, 0, 0, 0)
    for y, (a, s, e, z) in SIRA.items():
        p[a, y] = K
        if z: p[z, y] = K
        if y < 113: continue
        for x in range(s, e + 1):
            v = 164 - abs(x - 254) * 4 - (14 if y >= 117 else 0) + (8 if y in (114, 115) and 251 <= x <= 256 else 0); p[x, y] = ten(v) + (255,)
    for x in range(250, 263): p[x, 119] = ten(134) + (255,) if 253 <= x <= 258 else K     # v3: çene ucu bir piksel yuvarlandı
    for x in range(253, 259): p[x, 120] = K
    for x in range(252, 258): p[x, 113] = ten(88) + (255,)          # alt dudak gölgesi
    p[254, 117] = p[255, 117] = ten(104) + (255,)
    for y, xs in {111: (247, 248, 249, 261, 262, 263), 112: (247, 248, 261, 262, 263), 113: (247, 248, 262, 263), 114: (247, 248, 262, 263), 115: (248, 263), 116: (263,)}.items():
        for i, x in enumerate(xs): p[x, y] = S if x in (248, 262) else K
    return b
UZAK, YAKIN = (OX + 19.5, OY + 86), (OX + 182.5, OY + 170)
U = (YAKIN[0] - UZAK[0], YAKIN[1] - UZAK[1]); ACI = math.degrees(math.atan2(U[1], U[0])); BR = (math.cos(math.radians(ACI)), math.sin(math.radians(ACI)))
AGIZ = [(150, 118), (170, 118), (270, 158), (272, 180), (310, 180), (332, 150), (400, 112), (490, 112), (490, 130), (430, 175), (392, 235), (420, 262), (474, 305), (436, 360), (380, 325), (345, 320), (330, 370), (360, 455), (452, 494), (452, 516), (340, 546), (150, 486), (38, 300), (50, 198), (74, 198), (110, 275), (180, 292), (250, 235), (225, 215)]
def balta(kal=.78, olc=.188, t0=-19):
    s = Image.open(KL + 'katman/silah.png').convert('RGBA'); sp = s.load(); o = Image.new('RGBA', TUV); op = o.load()
    e0 = ((400 + 297 * 2.5) * OLCEK, 362 * 2.5 * OLCEK); e1 = ((400 + 705 * 2.5) * OLCEK, 572 * 2.5 * OLCEK); a = math.atan2(e1[1] - e0[1], e1[0] - e0[0]); u = (math.cos(a), math.sin(a))
    for y in range(TUV[1]):
        for x in range(TUV[0]):
            dx, dy = x - UZAK[0], y - UZAK[1]; t = dx * BR[0] + dy * BR[1]; n = (-dx * BR[1] + dy * BR[0]) / kal
            if t < t0 - 3: continue
            X, Y = round(e0[0] + t * u[0] - n * u[1]), round(e0[1] + t * u[1] + n * u[0])
            if 0 <= X < TUV[0] and 0 <= Y < TUV[1] and sp[X, Y][3]: op[x, y] = sp[X, Y]
    r, g, b = Image.open(KL + 'gemini/Gemini_Generated_Image.jpeg').convert('RGB').crop((100, 380, 900, 1200)).split(); m = ImageChops.lighter(r, b)
    al = ImageChops.multiply(ImageChops.subtract(g, m).point(lambda v: 0 if v > 60 else 255), maske([AGIZ], (800, 820))); w = Image.merge('RGBA', [r, ImageChops.darker(g, m), b, al]); k = 4
    q = bindir((TUV[0] * k, TUV[1] * k), w, (455, 332), ((UZAK[0] + BR[0] * t0) * k, (UZAK[1] + BR[1] * t0) * k), olc * k, 32.5 - ACI)
    h = sade(indir(q, 1 / k), 1.0, 16); o.alpha_composite(h); return o
def eller(g):
    m = maske([D([(0, 255), (156, 255), (156, 385), (112, 408), (60, 440), (0, 400)]), D([(646, 605), (810, 605), (810, 760), (646, 760)])]); o = Image.new('RGBA', TUV); o.paste(g, (0, 0), m); return o
def omuz():
    o = Image.open(KL + 'katman/omuz_demiri.png').convert('RGBA'); a = o.getchannel('A'); ic = a.filter(ImageFilter.MinFilter(5))
    q = o.convert('L').filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MedianFilter(5)).point(lambda v: v // 12 * 12)
    c = Image.merge('RGB', [q.point(lambda v, m=m: int(v * m)) for m in (.93, 1, 1.1)]); o.paste(c, (0, 0), ic); o.putalpha(a); return o
def kur():
    g = govde(); bosk = maske([D([(270, -20), (490, -20), (484, 128), (444, 172), (436, 205), (405, 226), (310, 230), (270, 150)])]); a = g.getchannel('A'); a.paste(0, (0, 0), bosk); g.putalpha(a)
    d = ImageDraw.Draw(g); d.polygon(D([(330, 205), (440, 170), (440, 225), (405, 262), (340, 262), (322, 225)]), fill=ten(112) + (255,)); d.line([(249, 121), (259, 121), (265, 118)], fill=ten(80) + (255,)); d.line([(251, 122), (258, 122)], fill=ten(96) + (255,))
    d.polygon(D([(292, 232), (346, 214), (346, 262), (300, 262)]), fill=ten(118) + (255,)); d.line(D([(284, 229), (300, 226), (346, 212)]), fill=(16, 17, 20, 255))
    T = v2(); b = cene(v2_parca(T, [BAS], 1.08)); k = v2_parca(T, KURK, 1.05)
    R = {'govde': g, 'bas': b, 'balta': balta(), 'eller': eller(g), 'omuz': omuz(), 'kurk': k}
    for ad, im in R.items(): im.save(KL + f'yerel_ornek_{ad}.png')
    return R
def ust(R, s):
    o = Image.new('RGBA', TUV)
    for k in s: o.alpha_composite(R[k])
    return o
SA, SB = ('govde', 'bas', 'omuz', 'balta', 'eller'), ('govde', 'kurk', 'bas', 'balta', 'eller')     # KARAR: saç örgüsü yok
if __name__ == '__main__':
    R = kur(); A, B = ust(R, SA), ust(R, SB); z = Image.new('RGB', (4 * 340, 4 * 350), (205, 210, 211))
    if len(sys.argv) > 1:
        for im, ad in ((A, 'a'), (B, 'b'), (R['govde'], 'g')): q = im.crop((60, 30, 400, 380)).resize((1360, 1400), 0); s = z.copy(); s.paste(q, (0, 0), q); s.save(sys.argv[1] + f'/yo_{ad}.png')
