"""Okçu Körmös v3: ayakta duruş, üretim referansı (kredisiz, yerel). Karar (22 Aralık): beden belirgin ince ve uzun,
omuz baltalının en çok %70'i; börk kenarı yumuşak kıvrık keçe, gözler açık; ayaklar yakın, bacaklar neredeyse düz,
yay eli önde aşağıda, boştaki el açık; çapraz kayış kesintisiz. Beden Körmös'ten kopyalanmadı: elle kuruldu.
Körmös'ten alınanlar: yüz (baş katmanı, miğfer silinmiş), kuşak ve peştamal (daraltılmış), göz ışığı.
Kullanım: python tools/okcu_kormos_v3.py"""
import math, random, sys, os, json
sys.path.insert(0, os.path.dirname(__file__))
from okcu_kormos import ac, bos, lum, maske, kontur, golge, yay, W, H, O, CIZ, KUMAS, KEMIK, DEMIR
from okcu_kormos_v2 import doku, saplı_ok, oklar, zincir, KECE, SAP
from PIL import Image, ImageDraw, ImageFilter
TEN = [(46, 52, 60), (78, 84, 90), (111, 118, 122), (145, 152, 152), (170, 176, 174)]       # v6 teninden, basamaklar iri
SALVAR = [(58, 64, 71), (92, 99, 105), (128, 135, 137), (156, 162, 163)]
SARGI = [(24, 28, 34), (35, 40, 43), (47, 52, 56), (64, 70, 75)]
CIZME = [(20, 23, 28), (32, 36, 42), (48, 53, 60)]
DERI = (39, 42, 48); DERI_A = (69, 73, 80)
KOYU = (40, 45, 52)                                               # deri üstü ince çizgi (kas, kaburga)
ACIK = (176, 181, 180)

def hacim(m, rampa, r=5, isik=.9, cukur=.55, taban=.1):
    """Hacimli gölge: maskenin bulanığı kubbe gibi okunur (kenar koyu), sol üst ile sağ alt farkı ışık yönünü verir."""
    b = m.filter(ImageFilter.GaussianBlur(r)); B = b.load(); M = m.load(); o = bos(); p = o.load(); x0, y0, x1, y1 = m.getbbox(); s = max(2, r // 2 + 1)
    for y in range(y0, y1):
        for x in range(x0, x1):
            if not M[x, y]: continue
            v = taban + cukur * B[x, y] / 255 + isik * (B[max(0, x - s), max(0, y - s)] - B[min(W - 1, x + s), min(H - 1, y + s)]) / 255
            p[x, y] = rampa[max(0, min(len(rampa) - 1, int(v * len(rampa))))] + (255,)
    return o
DERI_R = [(46, 52, 60), (88, 94, 100), (138, 145, 146), (168, 174, 172)]   # ten bantları: koyu kenar, gölge, orta, ışık
def kay(m, dx, dy): return m.transform((W, H), Image.AFFINE, (1, 0, -dx, 0, 1, -dy), Image.NEAREST)
def bant(m, rampa, g=4, i=3, yan=(1, .5)):
    """Piksel çizer gibi düz bantlar: orta ton; sağ alt kenarda g px gölge, en dışta 1 px koyu; sol üst kenarda i px ışık.
    rampa: [en koyu, gölge, orta, ışık]. Işık sol üstten."""
    from PIL import ImageChops as C
    o = bos(); o.paste(rampa[2] + (255,), (0, 0), m)
    gol = C.subtract(m, kay(m, -round(g * yan[0]), -round(g * yan[1]))); o.paste(rampa[1] + (255,), (0, 0), gol)
    dis = C.subtract(m, kay(m, -1, -1)); o.paste(rampa[0] + (255,), (0, 0), C.multiply(dis, gol))
    isk = C.subtract(m, kay(m, round(i * yan[0]), round(i * yan[1]))); isk = C.subtract(isk, gol); o.paste(rampa[3] + (255,), (0, 0), isk)
    return o
def uzuv_maske(noktalar, yaricap):
    m = Image.new('L', (W, H)); d = ImageDraw.Draw(m)
    for (a, ra), (b, rb) in zip(zip(noktalar, yaricap), zip(noktalar[1:], yaricap[1:])):
        n = max(2, int(math.dist(a, b)))
        for k in range(n + 1):
            u = k / n; x = a[0] + (b[0] - a[0]) * u; y = a[1] + (b[1] - a[1]) * u; rr = ra + (rb - ra) * u
            d.ellipse((x - rr, y - rr, x + rr, y + rr), fill=255)
    return m
def uzuv(noktalar, yaricap, rampa=None, cizgi=True):
    rampa = rampa or DERI_R
    o = bant(uzuv_maske(noktalar, yaricap), rampa, g=max(2, round(max(yaricap) * .45)), i=max(2, round(max(yaricap) * .3)))
    return kontur(o) if cizgi else o
def eski_uzuv(noktalar, yaricap, rampa=TEN, cizgi=True):
    """Noktalardan geçen, yarıçapı değişen uzuv (omuz, dirsek, bilek). Işık sol üstten."""
    m = Image.new('L', (W, H)); d = ImageDraw.Draw(m)
    for (a, ra), (b, rb) in zip(zip(noktalar, yaricap), zip(noktalar[1:], yaricap[1:])):
        n = max(2, int(math.dist(a, b)))
        for i in range(n + 1):
            u = i / n; x = a[0] + (b[0] - a[0]) * u; y = a[1] + (b[1] - a[1]) * u; r = ra + (rb - ra) * u
            d.ellipse((x - r, y - r, x + r, y + r), fill=255)
    o = hacim(m, rampa, r=max(3, int(max(yaricap) * .6)))
    return kontur(o) if cizgi else o
def ciz(o, pts, renk=KOYU, w=1): ImageDraw.Draw(o).line(pts, fill=renk + (255,), width=w)
def kd(y): return .80 if y < 182 else (1.0 if y > 214 else .80 + (y - 182) / 32 * .20)   # üst gövde daralması (bel altı aynı)
def T(pts): return [(265 + (x - 265) * kd(y), y) for x, y in pts]                    # omuz eni: baltalının en çok %70'i
def cizT(o, pts, renk=KOYU, w=1): ciz(o, T(pts), renk, w)
def maskeT(poly): return maske(T(poly))

# ---------- ölçüler (çizim px; ayak 371. satırda) ----------
OMUZ_Y, OMUZ_SOL, OMUZ_SAG = 138, 226, 302       # omuz eni 76 px: baltalının (111) %68'i
GOVDE = [(238, 127), (252, 123), (272, 122), (286, 126), (300, 133), (305, 142), (302, 156), (297, 172), (290, 190), (288, 214),
         (243, 214), (241, 192), (233, 172), (227, 156), (223, 144), (225, 135)]
YAKIN_KOL = ([(229, 146), (226, 168), (223, 191), (215, 210), (209, 233)], [11.5, 9.5, 7, 8.5, 6])         # omuz, pazı, dirsek, önkol, bilek
UZAK_KOL = ([(298, 146), (302, 168), (305, 191), (308, 211), (307, 233)], [10.5, 8.5, 6.5, 8, 5.5])
YAKIN_BACAK = [(251, 222), (249, 262), (246, 293)], [15, 14, 14]
UZAK_BACAK = [(279, 222), (280, 262), (278, 293)], [14, 13, 13]
YAKIN_BALDIR = [(247, 298), (246, 320), (244, 350)], [9, 9.5, 6.5]
UZAK_BALDIR = [(278, 298), (279, 320), (279, 350)], [8.5, 9, 6]

def beden():
    o = bos()
    boyun = maskeT([(253, 110), (276, 108), (279, 130), (250, 132)])
    o.alpha_composite(kontur(bant(boyun, DERI_R, g=6, i=2)))
    cizT(o, [(256, 116), (262, 132)], DERI_R[1]); cizT(o, [(274, 114), (270, 130)], DERI_R[1])        # boyun kirişleri
    g = bant(maskeT(GOVDE), DERI_R, g=15, i=4, yan=(1, .1)); o.alpha_composite(kontur(g))      # sağ yan düzlem gölgede: üç çeyrek dönüş
    for a_, b_ in (((228, 139), (233, 160)), ((302, 141), (299, 158))): cizT(o, [a_, b_], DERI_R[1], 2)   # omuz başını gövdeden ayıran çizgi
    cizT(o, [(256, 134), (243, 137), (231, 140)], DERI_R[3]); cizT(o, [(256, 135), (243, 138), (231, 141)], DERI_R[1])   # köprücük kemiği
    cizT(o, [(268, 134), (282, 136), (296, 139)], DERI_R[3]); cizT(o, [(268, 135), (282, 137), (296, 140)], DERI_R[0])
    cizT(o, [(263, 140), (264, 164)], DERI_R[1])                                                     # göğüs kemiği
    cizT(o, [(237, 156), (247, 163), (261, 162)], DERI_R[1], 2); cizT(o, [(268, 163), (280, 164), (290, 158)], DERI_R[0], 2)   # küçük göğüs kasının alt gölgesi
    for i, y in enumerate((171, 178, 185)):                                              # kaburgalar: iki yanda kısa yaylar
        cizT(o, [(237 + i, y), (243 + i, y + 2), (250, y + 1)], DERI_R[1]); cizT(o, [(280, y + 1), (286 - i, y + 2), (292 - i, y)], DERI_R[0])
    cizT(o, [(264, 168), (265, 206)], DERI_R[1]); cizT(o, [(257, 184), (272, 184)], DERI_R[1]); cizT(o, [(258, 196), (272, 196)], DERI_R[1])
    o.alpha_composite(uzuv(*UZAK_BACAK, SALVAR)); o.alpha_composite(uzuv(*YAKIN_BACAK, SALVAR))
    for (a, b) in (((244, 240), (247, 286)), ((276, 236), (280, 284))): cizT(o, [a, b], SALVAR[0])   # şalvar kırışığı
    return o
def uzak_kol():
    o = uzuv(T(UZAK_KOL[0]), UZAK_KOL[1])
    el = maskeT([(301, 232), (312, 231), (315, 246), (313, 260), (306, 262), (302, 252), (298, 244)])      # açık, gevşek el
    o.alpha_composite(kontur(bant(el, TEN[:4], g=3, i=2)))
    for x in (305, 309): cizT(o, [(x, 248), (x + 1, 260)])
    cizT(o, [(300, 238), (297, 250)])                                                     # başparmak
    cizT(o, [(292, 160), (304, 160)], DERI_R[1]); cizT(o, [(307, 166), (310, 188)], DERI_R[0])
    return o
def yakin_kol():
    o = uzuv(T(YAKIN_KOL[0]), YAKIN_KOL[1])
    cizT(o, [(222, 160), (232, 160)], DERI_R[1]); cizT(o, [(231, 166), (228, 186)], DERI_R[1]); cizT(o, [(216, 198), (211, 222)], DERI_R[1])   # omuz başı, pazı, önkol kası
    return o
def giyim():
    v = ac('giyim')
    kus = bos(); kus.paste(v, (0, 0), maske([(225, 184), (324, 184), (324, 226), (300, 300), (236, 300), (225, 262)]))
    k = .58; p = kus.load(); o = bos(); q = o.load()                                    # kuşak ve peştamal: ortadan daralt
    for y in range(184, 300):
        for x in range(W):
            xs = int(round(272 + (x - 266) / k))
            if 0 <= xs < W and p[xs, y][3]: q[x, y] = p[xs, y]
    o = o.transform((W, H), Image.AFFINE, (1, 0, 0, 0, 1, -12), Image.NEAREST)          # bel biraz aşağıda: gövde uzun
    s = bos()
    for b in (YAKIN_BALDIR, UZAK_BALDIR):                                                # sargılar: dizden bileğe
        u = uzuv(*b, SARGI, cizgi=True); d = ImageDraw.Draw(u); (a, _, c) = b[0]; r0 = b[1][0]
        for t in range(4, int(math.dist(a, c)), 6):
            yy = a[1] + (c[1] - a[1]) * t / math.dist(a, c); xx = a[0] + (c[0] - a[0]) * t / math.dist(a, c)
            d.line([(xx - r0, yy - 1), (xx + r0, yy + 1)], fill=CIZ)
        s.alpha_composite(u)
    for x0 in (262, 225):                                                               # çizme: burun sola
        m = maske([(x0 + 8, 342), (x0 + 28, 342), (x0 + 30, 362), (x0 + 28, 371), (x0 - 6, 371), (x0 - 6, 364), (x0 + 4, 356)])
        s.alpha_composite(kontur(bant(m, CIZME + [(64, 70, 78)], g=4, i=2)))
    s.alpha_composite(o)
    d = ImageDraw.Draw(s)                                                                # çapraz kayış: sol kalçadan sağ omzun üstüne, kesintisiz
    yol = T([(243, 204), (258, 182), (276, 160), (292, 142), (300, 134), (306, 130)])
    d.line(yol, fill=CIZ, width=8); d.line(yol, fill=DERI + (255,), width=6); d.line([(p[0] - 2, p[1] - 2) for p in yol], fill=DERI_A + (255,), width=1)
    return s
def kelepceler():
    o = bos(); d = ImageDraw.Draw(o)
    for (a, b) in [T(q) for q in (((212, 226), (210, 236)), ((307, 224), (307, 234)))]:
        d.line([a, b], fill=CIZ, width=14); d.line([a, b], fill=DEMIR[0] + (255,), width=11); d.line([(a[0] - 4, a[1]), (b[0] - 4, b[1])], fill=DEMIR[1] + (255,), width=2)
    zincir(d, *T([(216, 238)])[0], 4); zincir(d, *T([(312, 238)])[0], 2)
    return o
def yumruk():
    o = bos(); m = maskeT([(200, 236), (214, 234), (218, 242), (216, 252), (202, 253), (198, 246)])
    o.alpha_composite(kontur(bant(m, TEN[:4], g=3, i=2)))
    for y in (241, 246): cizT(o, [(203, y), (213, y)])
    cizT(o, [(203, 236), (214, 238)], TEN[4])                                            # başparmak kabzanın üstünde
    return o
def bas_v3():
    b = ac('bas'); p = b.load()
    for y in range(H):
        for x in range(W):
            if p[x, y][3] and (y < 86 or (x > 279 and y < 112)): p[x, y] = (0, 0, 0, 0)    # miğfer ve enselik gider; gözler (87–98) kalır
    o = bos()
    kul = [(276, 80), (292, 78), (302, 92), (306, 112), (304, 126), (294, 128), (288, 114), (282, 98)]   # kulaklık enseye iner
    o.alpha_composite(kontur(doku(maske(kul), KECE[:4], seed=5)))
    ciz(o, [(286, 84), (292, 104), (298, 124)], KECE[0])
    kub = [(246, 79), (250, 65), (257, 54), (266, 46), (276, 40), (286, 37), (294, 36), (299, 38), (297, 42), (292, 46), (289, 56), (288, 67), (288, 79)]
    o.alpha_composite(kontur(doku(maske(kub), KECE)))                                    # ucu arkaya kıvrık, alçak koni
    ciz(o, [(285, 39), (275, 58), (270, 78)], KECE[1])
    kv = Image.new('L', (W, H)); ImageDraw.Draw(kv).rounded_rectangle((239, 75, 292, 86), radius=5, fill=255)   # yumuşak, yuvarlak kıvrık kenar: alnın üstünde
    kv = kontur(doku(kv, KECE[1:], seed=9)); o.alpha_composite(kv)
    ciz(o, [(243, 78), (266, 77), (288, 78)], KECE[4]); ciz(o, [(243, 84), (266, 85), (289, 84)], KECE[0])
    b.alpha_composite(o); return b
OKLAR = [(300, 139, 30, 52, True), (294, 162, 74, 58, False), (290, 196, 104, 62, False)]   # omuz başı, sırt üstü, sırt altı
def duruş():
    L = {}
    OK = [(*T([(x, y)])[0], a, u, f) for x, y, a, u, f in OKLAR]
    L['oklar_arka'] = oklar(OK, False); L['uzak_kol'] = uzak_kol(); L['beden'] = beden(); L['giyim'] = giyim()
    L['oklar_on'] = oklar(OK, True); L['bas'] = bas_v3()
    L['yay'], _ = yay(*T([(206, 244)])[0], aci=-10); L['yakin_kol'] = yakin_kol()
    e = kelepceler(); e.alpha_composite(yumruk()); L['eller'] = e; L['goz_isik'] = ac('goz_isik')
    return L
SIRA = ['oklar_arka', 'uzak_kol', 'beden', 'giyim', 'oklar_on', 'bas', 'yay', 'yakin_kol', 'eller']
if __name__ == '__main__':
    from okcu_kormos_v2 import yaz, referans
    random.seed(7); yaz('v3_hazir', duruş(), SIRA)
    referans('uretim_ref_v3_hazir.png', f'{O}okcu_v3_hazir.png')
