"""Körmös yürüme hazırlığı (yerel, kredisiz): video başlangıç karesi ve KABA anahtar duruşlar.
Duruşlar yalnız hareketi anlatır; oyuna girmez, videoya da verilmez. Çıktı: kormos/anim/kormos_yurume_*.png"""
import sys, math
from PIL import Image, ImageDraw
K6 = 'kormos/kormos_v6_'; AN = 'kormos/anim/'; TUV = (539, 411); YESIL = (3, 132, 53)
oku = lambda k: Image.open(K6 + k + '.png').convert('RGBA')
ADIM = 144                                   # kaynak piksel; 18 birim
def poli(im, ps):
    m = Image.new('L', TUV); ImageDraw.Draw(m).polygon(ps, fill=255); o = Image.new('RGBA', TUV); o.paste(im, (0, 0), m); return Image.composite(im, o, m)
def dondur(im, p0, p1, ac):
    """p0 çevresinde ac radyan döndürüp p1'e koyar (en yakın piksel)."""
    c, s = math.cos(ac), math.sin(ac)
    return im.transform(TUV, Image.AFFINE, (c, s, p0[0] - c * p1[0] - s * p1[1], -s, c, p0[1] + s * p1[0] - c * p1[1]), Image.NEAREST)
aci = lambda a, b: math.atan2(b[1] - a[1], b[0] - a[0])
beden, giyim, bas, silah, eller = (oku(k) for k in ('beden', 'giyim', 'bas', 'silah', 'eller'))
# giyimi ayır: bacak sargıları / peştamal ve kuşak ucu / gerisi
SAR = [(150, 284), (250, 284), (252, 350), (150, 350)], [(288, 290), (360, 290), (360, 356), (288, 356)]
sargi = Image.new('RGBA', TUV); [sargi.alpha_composite(poli(giyim, q)) for q in SAR]
pest = poli(giyim, [(226, 222), (283, 222), (283, 305), (244, 305), (244, 283), (226, 270)])
ust_g = giyim.copy(); q = ust_g.load(); a, b = sargi.load(), pest.load()
for y in range(TUV[1]):
    for x in range(TUV[0]):
        if a[x, y][3] or b[x, y][3] or y > 255 and x < 345: q[x, y] = (0, 0, 0, 0)
tam = beden.copy(); tam.alpha_composite(sargi)
B = {  # kalça, diz, bilek (v6'da) + parça çokgenleri
 'uzak': dict(k=(240, 224), d=(214, 284), b=(220, 345), ust=[(226, 208), (256, 222), (246, 284), (238, 293), (190, 293), (188, 250)], alt=[(188, 281), (252, 281), (244, 348), (200, 348)], cizme=[(172, 344), (242, 344), (242, 374), (172, 374)]),
 'yakin': dict(k=(298, 226), d=(322, 292), b=(336, 350), ust=[(272, 222), (316, 222), (346, 302), (288, 298), (276, 276)], alt=[(286, 289), (348, 289), (352, 354), (312, 354)], cizme=[(308, 350), (362, 350), (362, 374), (308, 374)])}
ust_b = beden.copy(); q = ust_b.load()
for y in range(222, TUV[1]):
    for x in range(TUV[0]):
        if y > 262 or x < (318 if y < 232 else 331): q[x, y] = (0, 0, 0, 0)
leyen = poli(beden, [(226, 200), (316, 200), (312, 226), (276, 244), (244, 232)])
def bacak(ad, kalca, bilek, tilt):
    b = B[ad]; l1, l2 = math.dist(b['k'], b['d']), math.dist(b['d'], b['b']); d = min(math.dist(kalca, bilek), l1 + l2 - .5)
    u = aci(kalca, bilek); kalan = math.dist(kalca, bilek) - d
    g = math.acos((l1 * l1 + d * d - l2 * l2) / (2 * l1 * d)); diz = (kalca[0] + l1 * math.cos(u + g), kalca[1] + l1 * math.sin(u + g))
    o = Image.new('RGBA', TUV); dr = ImageDraw.Draw(o)
    for (x, y), w in ((diz, 14), (bilek, 11)): dr.ellipse((x - w, y - w, x + w, y + w), fill=(34, 37, 42, 255))   # eklem dolgusu
    o.alpha_composite(dondur(poli(tam, b['cizme']), b['b'], bilek, tilt))
    o.alpha_composite(dondur(poli(sargi, b['alt']), b['d'], diz, aci(diz, bilek) - aci(b['d'], b['b'])))
    o.alpha_composite(dondur(poli(tam, b['ust']), b['k'], kalca, aci(kalca, diz) - aci(b['k'], b['d'])))
    if kalan > 1: print(ad, 'yetişmedi', round(kalan))
    return o
def salla(im, kok, m):
    """Asılı parça: kökten aşağı indikçe yana kayar."""
    o = Image.new('RGBA', TUV); s, d = im.load(), o.load()
    for y in range(TUV[1]):
        k = round(m * max(0, y - kok) / 60)
        for x in range(TUV[0]):
            if s[x, y][3] and 0 <= x + k < TUV[0]: d[x + k, y] = s[x, y]
    return o
Z, M = 371, 272
Y0, N0 = 345, 350   # ayak yerdeyken bilek yüksekliği
h = ADIM / 2
DURUS = [  # ad, gövde dx, dy, uzak (kalça, bilek, çizme açısı), yakın (…), kumaş
 ('1 TEMAS', 0, 11, ((250, 235), (M - h, Y0 - 3), .22), ((290, 237), (M + h, N0 - 20), -.6), 6),
 ('2 GEÇİŞ', -3, 1, ((252, 225), (258, Y0), 0), ((286, 227), (306, N0 - 28), -.5), -4),
 ('3 TEMAS', 0, 11, ((282, 235), (M + h, Y0 - 20), -.6), ((262, 237), (M - h, N0 - 3), .22), 6),
 ('4 GEÇİŞ', 3, 1, ((256, 225), (278, Y0 - 28), -.5), ((286, 227), (284, N0), 0), -4)]
def ciz(d):
    ad, dx, dy, u, y, k = d; o = Image.new('RGBA', TUV); kay = lambda im: im.transform(TUV, Image.AFFINE, (1, 0, -dx, 0, 1, -dy))
    o.alpha_composite(bacak('uzak', *u)); o.alpha_composite(kay(leyen)); o.alpha_composite(bacak('yakin', *y))
    for im in (ust_b, salla(pest, 224, k), salla(ust_g, 187, 0), bas, silah, eller): o.alpha_composite(kay(im))
    return o
def baslangic():
    """1152x1152, düz yeşil; figür 2 kat (en yakın piksel), tabanı alttan %17 yukarıda, göz ışığı kapalı."""
    f = oku('birlesik'); k = f.getbbox(); f = f.crop(k).resize(((k[2] - k[0]) * 2, (k[3] - k[1]) * 2), 0)
    s = Image.new('RGB', (1152, 1152), YESIL); cx = 576 - (270 - k[0]) * 2; s.paste(f, (cx, 960 - f.height), f); s.save(AN + 'kormos_yurume_bas.png'); return f.size, (cx, 960 - f.height)
if __name__ == '__main__':
    print('başlangıç', baslangic()); R = [ciz(d) for d in DURUS]
    for i, r in enumerate(R): r.save(AN + f'kormos_yurume_kaba_{i + 1}.png')
    if len(sys.argv) > 1:
        s = Image.new('RGB', (1300, 760), (200, 210, 208))
        for i, r in enumerate(R): t = r.crop((80, 40, 400, 400)).resize((640, 720), 0).resize((325, 365), 1) if 0 else r.crop((80, 40, 400, 400)); s.paste(t.resize((640, 720), 0).crop((0, 340, 640, 720)), (i % 2 * 650, i // 2 * 380), t.resize((640, 720), 0).crop((0, 340, 640, 720)))
        s.save(sys.argv[1] + '/yur.png')
