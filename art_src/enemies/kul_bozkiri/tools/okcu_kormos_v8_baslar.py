"""Okçu Körmös v8: kabul edilen v7-1 gövdesine üç baş denemesi (kredisiz, yerel).
Gövde, boyun, kollar, bacaklar, yay, çapraz sadak, kelepçe v7-1'den aynen; yalnız boynun üstü değişir.
A kısa börk; B örgülü saç; C yüzü sargılı + yatık takke. Hepsi v4 koordinatında, çalışma ölçeğinde (339'un 4 katı) çizilir ve
v7 ile aynı ölçekle (gövde boyu 339) indirilir: gövde ölçeği DEĞİŞMEZ, başlık kısalınca toplam boy düşer."""
import math
from PIL import Image, ImageDraw, ImageChops, ImageFilter
import okcu_kormos_v7_taslak as T
O = T.O; OX, OY, TW, TH = T.OX, T.OY, T.TW, T.TH
CIZ = (18, 17, 20, 255)
TEN = T.TEN                                                     # v4 kül grisi ten, 16 ton (koyudan açığa)
SAC = [(12, 13, 16), (20, 21, 26), (29, 31, 37), (40, 43, 50), (54, 57, 65), (72, 75, 83)]
KECE = [(30, 31, 36), (40, 41, 47), (52, 53, 59), (64, 65, 71), (78, 79, 85), (94, 95, 100)]
BEZ = [(22, 23, 26), (31, 32, 35), (42, 42, 45), (54, 54, 56), (67, 66, 67), (82, 80, 80), (98, 95, 93)]
DERI = [(30, 27, 28), (44, 40, 40), (60, 55, 54)]
ISIK = [(38, 190, 196), (190, 255, 250)]                       # oyundaki göz ışığının iki rengi (eye_glow.png)
def Q(pts): return [(x + OX, y + OY) for x, y in pts]
def t(i): return TEN[max(0, min(15, i))] + (255,)
def katman(): return Image.new('RGBA', (TW, TH))
def sil(im, poly):
    m = Image.new('L', im.size, 255); ImageDraw.Draw(m).polygon(Q(poly), fill=0)
    im.putalpha(ImageChops.multiply(im.getchannel('A'), m)); return im
def boya(k, poly, renk): ImageDraw.Draw(k).polygon(Q(poly), fill=renk); return k
def cizgi(k, pts, renk=CIZ, en=5): ImageDraw.Draw(k).line(Q(pts), fill=renk, width=en, joint='curve'); return k
def kontur(im, k=3):
    a = im.getchannel('A').point(lambda v: 255 if v > 0 else 0); d = a.filter(ImageFilter.MaxFilter(2 * k + 1))
    o = Image.new('RGBA', im.size, CIZ); o.putalpha(ImageChops.subtract(d, a)); o.alpha_composite(im); return o
def kirp(k, poly):
    m = Image.new('L', k.size, 0); ImageDraw.Draw(m).polygon(Q(poly), fill=255)
    k.putalpha(ImageChops.multiply(k.getchannel('A'), m)); return k
def doku(k, poly, ramp, adim=9, tohum=1, taban=None):
    """Keçe ve bez dokusu: v4 ham resminin ~9 px'lik iri pikselleri gibi, poligonun içine rastgele tonlu kareler."""
    import random
    rnd = random.Random(tohum); d = ImageDraw.Draw(k); xs = [p[0] for p in poly]; ys = [p[1] for p in poly]
    m = Image.new('L', k.size, 0); ImageDraw.Draw(m).polygon(Q(poly), fill=255); mp = m.load()
    for y in range(min(ys), max(ys), adim):
        for x in range(min(xs), max(xs), adim):
            if not mp[x + OX + adim // 2, y + OY + adim // 2] if 0 <= x + OX + adim // 2 < TW else True: continue
            i = (taban(x, y) if taban else len(ramp) // 2) + rnd.choice((-1, 0, 0, 0, 1))
            d.rectangle((x + OX, y + OY, x + OX + adim - 1, y + OY + adim - 1), fill=ramp[max(0, min(len(ramp) - 1, i))] + (255,))
    return kirp(k, poly)
# ---------------- ortak yüz düzeltmesi (A, B): v4 yüzünün kendi pikselleri üstünde ----------------
L = lambda c: .3 * c[0] + .59 * c[1] + .11 * c[2]
def icinde(poly):
    m = Image.new('L', (TW, TH), 0); ImageDraw.Draw(m).polygon(Q(poly), fill=255); return m.load()
BIYIK = [(282,248),(380,254),(384,292),(344,306),(300,308),(282,302)]            # v4'ün kalın, sarkık bıyığı
INCE = [(288,259),(336,262),(338,271),(299,272),(298,297),(289,298)]             # kalan ince bıyık: üst dudak ve öndeki ince uç
def yuz_duzelt(ust, uzat=1.1, x1=428):
    p = ust.load(); mb, mi = icinde(BIYIK), icinde(INCE); kaynak = ust.copy(); kp = kaynak.load()
    for y in range(248 + OY, 310 + OY):
        for x in range(280 + OX, 386 + OX):
            c = p[x, y]
            if mb[x, y] and not mi[x, y] and c[3] and L(c) < 62:
                if x - OX < 342:                                                              # ön: üst dudak ve çene, açık ten (v4 çenesinden)
                    sx = 312 + OX + (x - 280 - OX) % 36; sy = 306 + OY + (y - 248 - OY) % 24
                else:                                                                         # arka: çökük yanak, gölgedeki ten
                    sx = 388 + OX + (x - 280 - OX) % 40; sy = 258 + OY + (y - 248 - OY) % 40
                p[x, y] = kp[sx, sy]
    # çökük yanak: elmacık ışığının altı koyulaşır
    mh = icinde([(326,270),(394,266),(412,280),(400,302),(352,302)])
    for y in range(264 + OY, 304 + OY):
        for x in range(320 + OX, 414 + OX):
            if mh[x, y] and p[x, y][3]: r, g, b, a = p[x, y]; p[x, y] = (int(r * .78), int(g * .78), int(b * .8), a)
    d = ImageDraw.Draw(ust)
    d.line(Q([(298,289),(318,292)]), fill=CIZ, width=4)                                     # ağız
    d.line(Q([(302,298),(316,300)]), fill=TEN[12] + (255,), width=3)                        # alt dudak ışığı
    d.polygon(Q([(289,261),(334,263),(337,269),(297,271)]), fill=SAC[1] + (255,))              # ince bıyık: üst dudak
    d.polygon(Q([(288,261),(298,265),(299,297),(293,300),(289,286)]), fill=SAC[1] + (255,))     # öndeki ince, sarkık uç
    d.line(Q([(298,264),(332,266)]), fill=SAC[4] + (255,), width=2)                         # bıyığın ışığı
    # uzun yüz: göz çizgisinin altı (y 250-350) 1,1 kat aşağı uzar; çene boynun üstüne biner
    if uzat != 1:
        b = (268 + OX, 250 + OY, x1 + OX, 350 + OY); parca = ust.crop(b)
        parca = parca.resize((parca.width, round(parca.height * uzat)), Image.LANCZOS)
        ust.alpha_composite(parca, (b[0], b[1]))
    return ust
def uzak_goz(on):
    """Uzaktaki göz çukuru: v4'te yüzün ön kenarında açık bir şeritti; 3/4 bakışta daralmış, koyu ve açık bir çukur olur."""
    ImageDraw.Draw(on).polygon(Q([(297,213),(309,213),(312,226),(309,240),(299,242),(295,230)]), fill=(8, 8, 10, 255))
    ImageDraw.Draw(on).line(Q([(312,214),(314,238)]), fill=TEN[13] + (255,), width=3)       # çukurun arka kenarında elmacık ışığı
    return on
# ---------------- A: kısa börk ----------------
def bas_A(ust):
    sil(ust, [(240,-20),(600,-20),(600,163),(240,163)])           # uzun, kıvrık ucu: kenarın üstü gider
    yuz_duzelt(ust)
    on = katman()
    kubbe = [(300,164),(304,132),(318,110),(345,96),(395,90),(445,94),(478,108),(494,130),(498,164)]
    k = katman(); boya(k, kubbe, KECE[3] + (255,))
    doku(k, kubbe, KECE, tohum=3, taban=lambda x, y: 4 - (x > 430) - (x > 470) - (y > 140) + (y < 112))
    cizgi(k, [(326,108),(360,96),(400,93)], KECE[5] + (255,), 4)                           # tepedeki ışık
    cizgi(k, [(440,100),(448,140),(450,163)], KECE[1] + (255,), 4)                          # keçenin dikişi
    on.alpha_composite(kontur(k, 3)); uzak_goz(on)
    return ust, on
# ---------------- B: örgülü saç, ince deri alın bağı ----------------
def orgu(k, pts, en=26, uc=True):
    """Örgü: eksen boyunca sırayla sol ve sağ boğumlar; ucu deri bağlı ve püsküllü."""
    d = ImageDraw.Draw(k); L = [0]
    for a, b in zip(pts, pts[1:]): L.append(L[-1] + math.dist(a, b))
    def nokta(s):
        for i in range(len(pts) - 1):
            if s <= L[i + 1]:
                u = (s - L[i]) / (L[i + 1] - L[i]); a, b = pts[i], pts[i + 1]
                return a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u, (b[0] - a[0]) / (L[i + 1] - L[i]), (b[1] - a[1]) / (L[i + 1] - L[i])
        a, b = pts[-2], pts[-1]; return b[0], b[1], (b[0] - a[0]) / (L[-1] - L[-2]), (b[1] - a[1]) / (L[-1] - L[-2])
    s, yan, adim = 0, 1, en * 0.62
    son = L[-1] - (22 if uc else 0)
    while s < son:
        x, y, ux, uy = nokta(s); nx, ny = -uy, ux; r = en / 2
        cx, cy = x + nx * yan * r * 0.28 + OX, y + ny * yan * r * 0.28 + OY
        d.ellipse((cx - r * .72, cy - r * .72, cx + r * .72, cy + r * .72), fill=SAC[3] + (255,))
        d.ellipse((cx - r * .45 - nx * yan * 3, cy - r * .45 - ny * yan * 3, cx + r * .2, cy + r * .2), fill=SAC[4] + (255,))
        d.line((cx - nx * yan * r * .7, cy - ny * yan * r * .7, cx + ux * r * .6, cy + uy * r * .6), fill=SAC[1] + (255,), width=3)
        s += adim; yan = -yan
    if uc:
        x, y, ux, uy = nokta(son); nx, ny = -uy, ux
        d.line((x + OX, y + OY, x + OX + ux * 8, y + OY + uy * 8), fill=DERI[1] + (255,), width=round(en * .7))   # deri bağ
        d.line((x + OX - nx * 6, y + OY - ny * 6, x + OX - nx * 6 + ux * 8, y + OY - ny * 6 + uy * 8), fill=DERI[2] + (255,), width=3)
        for j in (-1, 0, 1):                                                                                     # püskül
            d.line((x + OX + ux * 8, y + OY + uy * 8, x + OX + ux * 22 + nx * j * 7, y + OY + uy * 22 + ny * j * 7), fill=SAC[2] + (255,), width=5)
    return k
def bas_B(ust):
    sil(ust, [(240,-20),(600,-20),(600,206),(560,330),(548,366),(470,366),(432,330),(432,206),(240,206)])  # börk, kenar, kulaklık
    yuz_duzelt(ust, x1=432)
    on = katman()
    # ense, yan boyun ve trapez (kulaklığın örttüğü yer): iri pikselli ten
    ense = [(424,214),(470,226),(500,262),(516,300),(562,312),(566,370),(424,370)]
    k = katman(); boya(k, ense, t(8))
    doku(k, ense, TEN, adim=9, tohum=21, taban=lambda x, y: 5 + (x > 490) * 2 + (y > 310) * 2 + (x > 520 and y > 320) * 2)
    cizgi(k, [(500,262),(516,300),(562,312)], CIZ, 5); cizgi(k, [(440,300),(470,330),(500,350)], t(4), 4)
    on.alpha_composite(k)
    # kafatası ve alın: kaş kemiği göz çukurunun üstünde (çukur açık kalır)
    kafa = [(290,209),(292,190),(304,172),(330,150),(372,136),(420,136),(462,150),(494,178),(510,214),(510,250),(498,276),(450,282),(424,262),(424,209)]
    k = katman(); boya(k, kafa, t(9))
    doku(k, kafa, TEN, adim=9, tohum=4, taban=lambda x, y: 10 + (x < 340) * 2 - (x > 400) * 2)
    cizgi(k, [(302,207),(364,205)], t(14), 4)                                                # kaş kemiği ışığı
    # saç: alnın üstünden geriye taranmış; ensede toplanıp örgülere ayrılır
    sac = [(306,178),(322,156),(360,138),(410,132),(456,144),(490,168),(508,206),(514,246),(504,276),(480,290),(452,284),(438,250),(428,218),(408,196),(360,184),(322,184)]
    boya(k, sac, SAC[2] + (255,))
    doku(k, sac, SAC, adim=8, tohum=7, taban=lambda x, y: 2 + (y < 160) - (x > 480))
    for j in range(5):                                                                       # geriye taranan teller
        y0 = 152 + j * 9
        cizgi(k, [(334 + j * 12, 174 - j * 5), (370, y0 - 4 + j * 2), (430, y0 + 2 + j * 4), (476, y0 + 30 + j * 6), (500, y0 + 72 + j * 6)], SAC[4] + (255,), 3)
    boya(k, [(428,226),(444,224),(452,250),(442,268),(430,258)], t(5)); cizgi(k, [(434,234),(442,252)], t(2), 3)   # kulak
    on.alpha_composite(kontur(k, 3))
    # örgüler: biri enseden (sadağın önüne değil, ense ile sadağın arasına), öteki omzun önünden göğse
    o1 = katman(); orgu(o1, [(488,276),(506,306),(520,342),(528,380),(532,414)], en=24); on.alpha_composite(kontur(o1, 3))
    o2 = katman(); orgu(o2, [(456,276),(466,312),(474,350),(478,392),(478,436)], en=26); on.alpha_composite(kontur(o2, 3))
    uzak_goz(on)
    return ust, on
# ---------------- C: yüzü sargılı, yatık keçe takke ----------------
def bas_C(ust):
    sil(ust, [(240,-20),(600,-20),(600,163),(240,163)])
    sil(ust, [(240,163),(600,163),(600,206),(560,330),(548,366),(470,366),(432,330),(432,206),(240,206)])
    sil(ust, [(272,248),(432,244),(432,330),(272,330)])
    on = katman()
    # alın ve kaş (takkenin altında, gözün üstünde kalan şerit)
    alin = [(290,209),(292,196),(300,186),(425,186),(430,209)]                                # yalnız çukurun üstü
    k = katman(); boya(k, alin, t(9)); doku(k, alin, TEN, adim=9, tohum=8, taban=lambda x, y: 10 + (x < 340) * 2)
    cizgi(k, [(302,207),(364,205)], t(14), 4); cizgi(k, [(290,209),(292,196),(300,186)], CIZ, 5)
    on.alpha_composite(k)
    alin = None
    # sargı: burun, ağız, boyun ve ensenin üstünden kat kat; ucu enseden sarkar
    bez = [(286,248),(330,247),(372,246),(420,240),(452,214),(486,212),(506,240),(516,282),(540,312),(566,330),(568,370),(470,372),(420,366),(352,364),(318,356),(302,340),(296,322),(292,306),(288,292),(284,280),(278,266),(282,256)]
    k = katman(); boya(k, bez, BEZ[3] + (255,))
    doku(k, bez, BEZ, adim=9, tohum=11, taban=lambda x, y: 3 - (y > 300) + (x < 330) - (x > 480))
    katlar = [[(280,262),(318,268),(352,262),(398,258),(444,246),(498,262)],
              [(286,288),(330,296),(372,286),(420,284),(470,296),(512,318)],
              [(292,312),(326,318),(360,326),(404,316),(452,322),(500,340)],
              [(300,336),(344,346),(392,340),(440,350),(488,356),(540,352)]]
    for j, kat in enumerate(katlar):                                                         # kat izleri: eğri, düzensiz
        cizgi(k, kat, BEZ[0] + (255,), 5)
        cizgi(k, [(x + 2, y - 6) for x, y in kat[:4 - j % 2]], BEZ[5] + (255,), 3)
    for a, b in (((340,272),(356,296)), ((410,290),(398,312)), ((372,330),(388,346)), ((460,262),(476,290))):   # yırtık ve buruşuk
        cizgi(k, [a, b], BEZ[1] + (255,), 4)
    cizgi(k, [(300,256),(306,268),(298,282)], BEZ[1] + (255,), 4)                            # burnun altındaki çukur
    for x0, y0 in ((320,356),(352,362),(386,364),(422,366)):                       # alt kenarda saçak
        cizgi(k, [(x0, y0), (x0 - 4, y0 + 12)], BEZ[2] + (255,), 5)
    on.alpha_composite(kontur(k, 3))
    # ensede sarkan uç: iki şerit, saçaklı
    u = katman(); boya(u, [(496,252),(520,262),(552,318),(574,372),(560,390),(546,384),(540,350),(512,300)], BEZ[2] + (255,))
    boya(u, [(512,262),(530,272),(560,330),(586,368),(578,382),(566,372),(548,330)], BEZ[1] + (255,))
    for x0, y0 in ((548,386),(560,390),(572,384),(582,376)): cizgi(u, [(x0, y0), (x0 + 3, y0 + 14)], BEZ[2] + (255,), 4)
    on.alpha_composite(kontur(u, 3))
    # yatık keçe takke: alçak, arkaya yatık, kenarsız
    tak = [(292,196),(300,170),(328,150),(372,138),(420,140),(462,152),(492,176),(500,206),(470,214),(420,206),(360,198)]
    k = katman(); boya(k, tak, KECE[3] + (255,))
    doku(k, tak, KECE, tohum=5, taban=lambda x, y: 3 + (y < 160) - (x > 450))
    cizgi(k, [(300,196),(360,190),(420,198),(470,208)], KECE[1] + (255,), 5)                # alt kenar kıvrımı
    cizgi(k, [(330,152),(372,142),(410,143)], KECE[5] + (255,), 4)
    on.alpha_composite(kontur(k, 3)); uzak_goz(on)
    return ust, on
# ---------------- kurulum ----------------
def kur8(bas_fn):
    f = T.KALINLIK[1]; ust = T.tuval(T.sik_bel(T.sik(T.UST4, f['sag'], f['on']), f['bel']))
    r = bas_fn(ust) if bas_fn else (ust, katman())
    ust, on = r[0], r[1]; arka = r[2] if len(r) > 2 else katman()
    s = T.SADAK_B; o = katman()
    o.alpha_composite(T.sadak(T.P(*s['m'], 1), T.P(*s['b'], 1), s['oklar']))
    o.alpha_composite(arka)
    govde = katman(); govde.alpha_composite(T.ALT); govde.alpha_composite(ust)
    o.alpha_composite(govde); o.alpha_composite(T.kayis([T.P(x, y, 1) for x, y in s['kayis']])); o.alpha_composite(on)
    o.alpha_composite(T.YAY); o.alpha_composite(T.tuval(T.YUMRUK4))
    return o, govde
_, G7 = kur8(None); GB = G7.getbbox(); K339 = 339 / (GB[3] - GB[1])   # v7-1 gövdesinin ölçeği: hepsinde aynı
def indir(o, k=K339):
    r = o.convert('RGBa').resize((round(TW * k), round(TH * k)), Image.BOX).convert('RGBA')
    r.putalpha(o.getchannel('A').resize(r.size, Image.BOX).point(lambda v: 255 if v > 127 else 0)); return r
def isik(r339):
    """Göz çukurlarındaki en koyu pikseller turkuaz yanar (oyundaki eye_glow renkleri)."""
    o = r339.copy(); p = o.load(); x0, y0 = round((292 + OX) * K339), round((208 + OY) * K339); x1, y1 = round((368 + OX) * K339), round((244 + OY) * K339)
    koyu = [(x, y) for y in range(y0, y1) for x in range(x0, x1) if p[x, y][3] and sum(p[x, y][:3]) < 60]
    for grup in ([q for q in koyu if q[0] < round((316 + OX) * K339)], [q for q in koyu if q[0] >= round((316 + OX) * K339)]):   # iki çukur ayrı yanar
        if not grup: continue
        cx = sum(x for x, _ in grup) / len(grup); cy = sum(y for _, y in grup) / len(grup); rr = 2.3 if len(grup) > 20 else 1.2
        for x, y in grup: p[x, y] = (ISIK[1] if math.dist((x, y), (cx, cy)) < rr else ISIK[0]) + (255,)
    return o
BASLAR = {'v7': None, 'A': bas_A, 'B': bas_B, 'C': bas_C}
if __name__ == '__main__':
    for ad, fn in BASLAR.items():
        o, g = kur8(fn); r = indir(o); b = r.getbbox()
        r.save(O + f'okcu_v8_{ad}_339tuval.png'); isik(r).save(O + f'okcu_v8_{ad}_339tuval_isik.png')
        gb = indir(g).getbbox()
        print(ad, 'beden boyu (339 ölçekte):', gb[3] - gb[1], ' tepe y:', gb[1])
