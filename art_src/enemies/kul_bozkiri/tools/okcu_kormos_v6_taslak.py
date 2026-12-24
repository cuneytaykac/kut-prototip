"""Okçu Körmös v6 taslakları (kredisiz, yerel): v5'in başı, bacakları ve yayı; v4'ün kaslı gövdesi inceltilerek; sırtta sadak.
Çalışma ölçeği: börk ucundan ayağa 1356 px (çizim boyu 339'un 4 katı). Yalnız Pillow."""
import math, json
from PIL import Image, ImageDraw, ImageChops, ImageFilter
O = 'okcu_kormos/'
K = 1356 / 2437
def ac(ad):
    o = Image.open(O + ad).convert('RGBA'); return o.resize((round(o.width * K), round(o.height * K)), Image.LANCZOS)
W5, W4 = ac('okcu_v5_kesik.png'), ac('okcu_v4_kesik.png')
TW, TH = 900, 1400                     # tuval; v5 koordinatları aynen
def maske(poly, size=(TW, TH)):
    m = Image.new('L', size, 0); ImageDraw.Draw(m).polygon(poly, fill=255); return m
def kes(im, poly):
    m = maske(poly, im.size); o = im.copy(); o.putalpha(ImageChops.multiply(im.getchannel('A'), m)); return o
def tuval(im, dx=0, dy=0):
    t = Image.new('RGBA', (TW, TH)); t.alpha_composite(im, (dx, dy)); return t
# ---- renk: baltalının (v4'ün) kül grisi ten ve arduvaz kuşak ----
def rampa(im, kutu, kosul):
    p = im.load(); r = []
    for y in range(kutu[1], kutu[3]):
        for x in range(kutu[0], kutu[2]):
            c = p[x, y]
            if c[3] > 250 and kosul(c): r.append(c[:3])
    r.sort(key=lambda c: .3 * c[0] + .59 * c[1] + .11 * c[2]); n = len(r)
    return [r[int(i * (n - 1) / 15)] for i in range(16)]
L = lambda c: .3 * c[0] + .59 * c[1] + .11 * c[2]
TEN = rampa(W4, (330, 380, 560, 600), lambda c: abs(c[0] - c[2]) < 18 and L(c) > 40)
KUSAK = [(22,25,33),(30,34,45),(38,43,55),(47,53,68),(57,65,82),(68,77,96),(82,91,110),(98,107,126)]   # baltalının kuşağı, açığa ve koyuya uzatıldı
def esle(c, ramp):
    l = L(c); best = min(ramp, key=lambda q: abs(L(q) - l)); return best
def soguk(im):
    """v5 parçaları: pembeye kaçan ten ve pantolon kül grisine, parlak mavi arduvaza; koyu çizgi ve çizme aynen."""
    o = im.copy(); p = o.load()
    for y in range(o.height):
        for x in range(o.width):
            r, g, b, a = p[x, y]
            if not a: continue
            l = L((r, g, b))
            if b > r + 18 and b > g: q = esle((r, g, b), KUSAK)
            elif l < 45: continue
            elif r >= b - 6: q = esle((r, g, b), TEN)
            else: continue
            p[x, y] = q + (a,)
    return o
# ---- v5 parçaları ----
BAS5 = kes(W5, [(290,0),(520,0),(522,300),(470,318),(400,330),(330,300),(290,260)])
ALT5 = kes(W5, [(290,612),(575,612),(590,760),(600,1356),(150,1356),(160,1050),(250,1000),(300,700)])
YAY5 = kes(W5, [(0,40),(190,40),(190,760),(270,900),(270,1060),(0,1060),(0,700),(150,700),(150,600),(0,600)]) # yay ve kiriş, el ayrı
KIRIS5 = kes(W5, [(78,60),(104,60),(262,1040),(236,1040)])     # kiriş, önkolun arkasından geçtiği yer dahil
EL5 = kes(W5, [(0,590),(150,590),(150,712),(0,712)])
BOYUN5 = kes(W5, [(370,270),(480,270),(560,330),(560,420),(370,420)])
# ---- v4 gövdesi: baş, kol önü, oklar ve bel altı dışarıda; satır satır yeniden örneklenir (sütun atlanmaz) ----
G4 = kes(W4, [(255,332),(320,326),(340,320),(470,318),(470,356),(550,356),(552,300),(650,298),(700,330),(735,395),(728,428),
              (752,520),(752,640),(735,700),(722,835),(600,840),(600,700),(612,660),(300,662),(310,560),(300,492),(250,472)])
CX4, CX5 = 456, 430
def olcek(y4):   # omuzda 0,84, belde 0,78
    t = min(1, max(0, (y4 - 380) / (640 - 380))); return 0.84 + (0.78 - 0.84) * t
def y5(y4): return 315 + 0.9 * (y4 - 300)
def daralt(im):
    o = Image.new('RGBA', (TW, TH)); b = im.getbbox()
    for y4 in range(b[1], b[3]):
        s = olcek(y4); satir = im.crop((0, y4, im.width, y4 + 1))
        w = round(im.width * s); r = satir.resize((w, 1), Image.LANCZOS)
        dx = round(CX5 - CX4 * s)
        yy0, yy1 = round(y5(y4)), round(y5(y4 + 1))
        for yy in range(yy0, max(yy0 + 1, yy1)): o.alpha_composite(r, (max(0, dx), yy), (max(0, -dx), 0))
    return o
GOVDE = daralt(G4)
ImageDraw.Draw(GOVDE).rectangle((641, 398, 690, 428), fill=(0, 0, 0, 0))    # v4'ün sırttaki ok artığı
# ---- yay kolunun önkolu (v4, kolluklu): dirsekten bileğe; döndürülüp v5'in eline bağlanır ----
ONKOL4 = kes(W4, [(305,500),(305,615),(200,620),(95,560),(80,520),(110,480),(200,495)])
E4, B4 = (300, 560), (120, 510)        # dirsek, bilek (v4)
E5 = (round(CX5 + olcek(560) * (E4[0] - CX4)), round(y5(E4[1])))
EL_HEDEF = (125, 640)                   # v5 elinin bilek ucu
def onkol():
    a0 = math.atan2(B4[1] - E4[1], B4[0] - E4[0]); a1 = math.atan2(EL_HEDEF[1] - E5[1], EL_HEDEF[0] - E5[0])
    uz0 = math.dist(E4, B4); uz1 = math.dist(E5, EL_HEDEF); s = uz1 / uz0
    q = ONKOL4.crop((60, 460, 330, 640)); q = q.resize((round(q.width * s), round(q.height * s)), Image.LANCZOS)
    ex, ey = (E4[0] - 60) * s, (E4[1] - 460) * s
    pad = 400; t = Image.new('RGBA', (q.width + 2 * pad, q.height + 2 * pad)); t.alpha_composite(q, (pad, pad))
    r = t.rotate(math.degrees(a0 - a1), resample=Image.BICUBIC, center=(ex + pad, ey + pad))
    return tuval(r, round(E5[0] - ex - pad), round(E5[1] - ey - pad)), s
# ---- çizim yardımcıları ----
CIZ = (18, 17, 20, 255)
DERI = [(26,23,24),(38,33,32),(52,45,42),(68,59,54),(86,75,68),(104,92,83)]      # eski, koyu deri (soğuk kahve-gri)
KAYIS = [(28,30,35),(39,42,48),(54,58,64),(72,76,82)]
AHSAP = [(34,28,26),(52,43,38),(70,59,52),(88,76,66)]
TUY = [(70,74,80),(104,108,114),(138,142,146),(170,173,175)]
DEMIR = [(26,28,32),(44,48,54),(66,71,78),(96,102,108),(130,136,140)]
def kontur(im, k=3):
    a = im.getchannel('A').point(lambda v: 255 if v > 0 else 0); d = a.filter(ImageFilter.MaxFilter(2 * k + 1))
    o = Image.new('RGBA', im.size, CIZ); o.putalpha(ImageChops.subtract(d, a)); o.alpha_composite(im); return o
def boru(m, b, r0, r1, ramp, gun=-0.5):
    """m ağız, b dip; eksene dik konuma göre bantlı gölge (ışık sol üstten)."""
    o = Image.new('RGBA', (TW, TH)); p = o.load(); ux, uy = b[0] - m[0], b[1] - m[1]; ln = math.hypot(ux, uy); ux, uy = ux / ln, uy / ln
    xs = [m[0], b[0]]; ys = [m[1], b[1]]; R = max(r0, r1) + 2
    for y in range(int(min(ys) - R), int(max(ys) + R)):
        for x in range(int(min(xs) - R), int(max(xs) + R)):
            dx, dy = x - m[0], y - m[1]; t = dx * ux + dy * uy
            if t < 0 or t > ln: continue
            d = dx * -uy + dy * ux; r = r0 + (r1 - r0) * t / ln
            if abs(d) > r: continue
            u = d / r; i = int((1 - (u - gun) / 2.2) * len(ramp)); i = max(0, min(len(ramp) - 1, i))
            if t < 16: i = max(0, i - 2) if t > 7 else min(len(ramp) - 1, i + 1)        # ağız bandı
            for tb in (0.3, 0.68):                                                       # iki kayış bileziği
                if abs(t - tb * ln) < 7: i = max(0, i - 2)
            if abs(u - 0.38) < 0.06 and int(t) % 14 < 7: i = min(len(ramp) - 1, i + 1)   # dikiş
            p[x, y] = ramp[i] + (255,)
    return o
def ok(p0, p1, kalin=10, tuy=56, kirik=False):
    """p0 sadağın içinde, p1 dışarıdaki uç (gez). Tüy dış uçta."""
    o = Image.new('RGBA', (TW, TH)); d = ImageDraw.Draw(o); ux, uy = p1[0] - p0[0], p1[1] - p0[1]; ln = math.hypot(ux, uy); ux, uy = ux / ln, uy / ln
    nx, ny = -uy, ux
    d.line([p0, p1], fill=AHSAP[1] + (255,), width=kalin)
    d.line([(p0[0] + nx * 2, p0[1] + ny * 2), (p1[0] + nx * 2, p1[1] + ny * 2)], fill=AHSAP[3] + (255,), width=3)
    if kirik:
        return o
    for yan in (1, -1):
        q = [(p1[0] - ux * 6, p1[1] - uy * 6)]
        for j in range(6):
            t = 6 + tuy * j / 5; w = 15 * (1 - abs(j - 2.5) / 3.5) + (3 if j % 2 else -2)
            q.append((p1[0] - ux * t + yan * nx * (kalin / 2 + w), p1[1] - uy * t + yan * ny * (kalin / 2 + w)))
        q.append((p1[0] - ux * (tuy + 8), p1[1] - uy * (tuy + 8)))
        d.polygon(q, fill=(TUY[2] if yan > 0 else TUY[1]) + (255,))
        for j in range(1, 5):
            t = 8 + tuy * j / 5; d.line([(p1[0] - ux * t, p1[1] - uy * t), (p1[0] - ux * (t - 10) + yan * nx * 14, p1[1] - uy * (t - 10) + yan * ny * 14)], fill=TUY[0] + (255,), width=2)
    d.ellipse((p1[0] - 6, p1[1] - 6, p1[0] + 6, p1[1] + 6), fill=TUY[3] + (255,))
    return o
def sadak(m, b, oklar, r0=36, r1=31):
    """oklar: (açı farkı derece, boy, kırık mı). Arkadan öne: oklar, boru, ağzın karanlığı."""
    o = Image.new('RGBA', (TW, TH)); ux, uy = m[0] - b[0], m[1] - b[1]; ln = math.hypot(ux, uy); a0 = math.atan2(uy, ux)
    for i, (da, boy, kir) in enumerate(oklar):
        a = a0 + math.radians(da); off = (i - (len(oklar) - 1) / 2) * 15
        p0 = (m[0] - math.cos(a0) * 30 + -math.sin(a0) * off, m[1] - math.sin(a0) * 30 + math.cos(a0) * off)
        p1 = (p0[0] + math.cos(a) * boy, p0[1] + math.sin(a) * boy)
        o.alpha_composite(kontur(ok(p0, p1, kirik=kir), 2))
    tb = kontur(boru(m, b, r0, r1, DERI), 3)
    agiz = Image.new('RGBA', (TW, TH)); d = ImageDraw.Draw(agiz); nx, ny = -uy / ln, ux / ln
    d.polygon([(m[0] + nx * r0 * .8, m[1] + ny * r0 * .8), (m[0] - nx * r0 * .8, m[1] - ny * r0 * .8),
               (m[0] - nx * r0 * .6 - ux / ln * 9, m[1] - ny * r0 * .6 - uy / ln * 9), (m[0] + nx * r0 * .6 - ux / ln * 9, m[1] + ny * r0 * .6 - uy / ln * 9)], fill=(14, 12, 14, 255))
    # boru okların dibini örter, okların dışarıdaki kısmı görünür
    s = Image.new('RGBA', (TW, TH)); s.alpha_composite(o); s.alpha_composite(tb); s.alpha_composite(agiz)
    for i, (da, boy, kir) in enumerate(oklar):    # oklar ağzın önünde de görünsün: yalnız ağzın dışındaki parçaları tekrar
        pass
    return s
def kayis(noktalar, en=22):
    o = Image.new('RGBA', (TW, TH)); d = ImageDraw.Draw(o)
    d.line(noktalar, fill=KAYIS[1] + (255,), width=en, joint='curve')
    d.line([(x - 3, y - 6) for x, y in noktalar], fill=KAYIS[3] + (255,), width=3)
    return kontur(o, 2)
def halka(merkez, a=17, b=26, kalin=9, kirik=True):
    o = Image.new('RGBA', (TW, TH)); d = ImageDraw.Draw(o); x, y = merkez
    d.ellipse((x - a, y - b, x + a, y + b), outline=DEMIR[2] + (255,), width=kalin)
    d.arc((x - a + 2, y - b + 2, x + a - 2, y + b - 2), 200, 290, fill=DEMIR[4] + (255,), width=3)
    if kirik:
        d.polygon([(x + 2, y + b - 14), (x + a + 2, y + b - 6), (x + a - 4, y + b + 2), (x - 2, y + b + 2)], fill=(0, 0, 0, 0))
    return kontur(o, 2)
def bilek_temiz(govde):
    """C: kelepçeyi siler; yerine hemen üstteki önkolun derisini kaydırarak koyar."""
    g = govde.copy(); m = maske([(568,585),(668,585),(668,672),(568,672)])
    ust = g.crop((560, 495, 680, 585)); kat = Image.new('RGBA', (TW, TH)); kat.alpha_composite(ust, (560, 585))
    kat.putalpha(ImageChops.multiply(kat.getchannel('A'), m)); temiz = g.copy()
    a = ImageChops.multiply(g.getchannel('A'), ImageChops.invert(m)); temiz.putalpha(a); temiz.alpha_composite(kat)
    return temiz
TASLAK = {
    'A': dict(sadak=((612, 222), (530, 640), [(-12, 150, False), (-3, 185, False), (6, 160, True), (14, 135, False)]), kayis=[(546, 333), (575, 312), (598, 296)], bilek='kelepce'),
    'B': dict(sadak=((660, 268), (430, 610), [(-10, 150, False), (0, 190, False), (10, 140, False)]), kayis=[(546, 333), (590, 312), (628, 300)], bilek='halka'),
    'C': dict(sadak=((705, 606), (585, 840), [(-14, 140, False), (-4, 178, False), (6, 150, True), (15, 125, False)]), kayis=[(546, 333), (572, 326), (590, 338)], bilek='yok'),
}
def kur(ad):
    t = TASLAK[ad]; o = Image.new('RGBA', (TW, TH)); m, b, oklar = t['sadak']
    o.alpha_composite(sadak(m, b, oklar))
    o.alpha_composite(soguk(tuval(BOYUN5)))
    o.alpha_composite(bilek_temiz(GOVDE) if t['bilek'] == 'yok' else GOVDE)
    o.alpha_composite(kayis(t['kayis']))
    o.alpha_composite(soguk(tuval(ALT5))); o.alpha_composite(soguk(tuval(BAS5)))
    o.alpha_composite(tuval(KIRIS5)); o.alpha_composite(soguk(tuval(EL5))); o.alpha_composite(tuval(YAY5)); o.alpha_composite(ONK)
    if t['bilek'] == 'halka': o.alpha_composite(halka((654, 700)))
    return o
def indir(o, boy):
    b = o.getbbox(); q = o.crop(b); k = boy / q.height
    r = q.convert('RGBa').resize((round(q.width * k), boy), Image.BOX).convert('RGBA'); r.putalpha(q.getchannel('A').resize(r.size, Image.BOX).point(lambda v: 255 if v > 127 else 0)); return r
def omuz(im):
    """Omuz eni: boyun %22–%30'u arasındaki satırlarda en geniş dolu aralık (yay ve kiriş hariç, yalnız beden)."""
    a = im.getchannel('A').load(); h = im.height; en = 0
    for y in range(int(h * .22), int(h * .30)):
        xs = [x for x in range(im.width) if a[x, y]]
        if xs: en = max(en, xs[-1] - xs[0])
    return en
ONK, _ = onkol()
if __name__ == '__main__':
    for ad in TASLAK:
        o = kur(ad); o.save(O + f'okcu_v6_taslak_{ad}_calisma.png')
        r339 = indir(o, 339); r339.save(O + f'okcu_v6_taslak_{ad}_339.png'); indir(o, 170).save(O + f'okcu_v6_taslak_{ad}_170.png')
        print(ad, r339.size)
