"""Okçu Körmös v7 taslakları (kredisiz, yerel).
Üst gövde v4'ten BÜTÜN (baş, boyun, omuz, göğüs, karın, iki kol, kelepçe); saplı oklar, yay ve zincirler çıkar.
Bacaklar, çizme ve peştamal v5'ten: satır satır genişletilir (sütun atlanmaz), boy v4'ün bacak boyuna iner.
Yay v5'ten; v4'ün yay kolu yerinde kalır, yay yumruğun içine oturtulur. Sadak çapraz, ağzı arka omuz başının ardında.
İki kalınlık: 1 (omuz v4 gibi, yalnız bel hafif dar), 2 (omuz/üst kol satırlarında kolda ve belde daralma).
Çalışma ölçeği: v4 koordinatları (börk ucundan ayağa ~1350 px, çizim boyu 339'un 4 katı). Yalnız Pillow."""
import math
from PIL import Image, ImageDraw, ImageChops, ImageFilter
O = 'okcu_kormos/'
K = 1356 / 2437
def ac(ad):
    o = Image.open(O + ad).convert('RGBA'); return o.resize((round(o.width * K), round(o.height * K)), Image.LANCZOS)
W5, W4 = ac('okcu_v5_kesik.png'), ac('okcu_v4_kesik.png')
TW, TH = 1240, 1560                    # geniş tuval: hiçbir parça kenara değmez
OX, OY = 170, 120                       # v4 koordinatının tuvaldeki kayması
def maske(poly, size):
    m = Image.new('L', size, 0); ImageDraw.Draw(m).polygon(poly, fill=255); return m
def kes(im, poly, cikar=()):
    m = maske(poly, im.size); d = ImageDraw.Draw(m)
    for p in cikar: d.polygon(p, fill=0)
    o = im.copy(); o.putalpha(ImageChops.multiply(im.getchannel('A'), m)); return o
def tuval(im, dx=OX, dy=OY):
    t = Image.new('RGBA', (TW, TH)); t.alpha_composite(im, (dx, dy)); return t
L = lambda c: .3 * c[0] + .59 * c[1] + .11 * c[2]
def rampa(im, kutu, kosul):
    p = im.load(); r = []
    for y in range(kutu[1], kutu[3]):
        for x in range(kutu[0], kutu[2]):
            c = p[x, y]
            if c[3] > 250 and kosul(c): r.append(c[:3])
    r.sort(key=L); n = len(r); return [r[int(i * (n - 1) / 15)] for i in range(16)]
TEN = rampa(W4, (330, 380, 560, 600), lambda c: abs(c[0] - c[2]) < 18 and L(c) > 40)
KUSAK = [(22,25,33),(30,34,45),(38,43,55),(47,53,68),(57,65,82),(68,77,96),(82,91,110),(98,107,126)]
def esle(c, ramp): l = L(c); return min(ramp, key=lambda q: abs(L(q) - l))
def soguk(im):
    """v5 parçaları: pembeye kaçan ten kül grisine, parlak mavi kuşak arduvaza; koyu çizgi ve çizme aynen."""
    o = im.copy(); p = o.load(); b = o.getbbox()
    for y in range(b[1], b[3]):
        for x in range(b[0], b[2]):
            r, g, bb, a = p[x, y]
            if not a: continue
            l = L((r, g, bb))
            if bb > r + 18 and bb > g: q = esle((r, g, bb), KUSAK)
            elif l < 45: continue
            elif r >= bb - 6: q = esle((r, g, bb), TEN)
            else: continue
            p[x, y] = q + (a,)
    return o
# ---------------- v4 üst gövde: bütün ----------------
OK1 = [(636,120),(760,120),(760,180),(672,302),(655,304),(636,300)]          # omuz başındaki ok (dış kısmı)
OK2 = [(707,372),(900,320),(900,430),(707,430)]                               # arka omuzdaki ok
OK3 = [(754,570),(900,560),(900,625),(754,625)]                               # arka koldaki ok
GOVDE4 = kes(W4, [(240,0),(898,0),(898,860),(605,860),(605,642),(240,642)], cikar=(OK1, OK2, OK3))
YUMRUK4 = kes(W4, [(0,420),(30,410),(60,399),(96,399),(102,404),(128,404),(142,498),(240,498),(240,642),(300,642),
                   (300,636),(130,636),(100,612),(70,592),(40,562),(0,522)])
UST4 = Image.new('RGBA', W4.size); UST4.alpha_composite(GOVDE4); UST4.alpha_composite(YUMRUK4)
# v4 kirişi: kolluğun üstünde ve altında boşlukta kalan lavanta çizgi silinir; kolluğun içindeki açık şerit kolluğun kendi deseni, dokunulmaz
def kiris_sil(im):
    p = im.load()
    for y in range(488, 648):
        if 517 <= y <= 612: continue
        for x in range(148, 182):
            r, g, b, a = p[x, y]
            if a and L((r, g, b)) > 100: p[x, y] = (0, 0, 0, 0)
    return im
# arka bilek: kelepçe kalır, zincir halkaları gider. Kelepçenin sağ ucundaki halka yeri, her satırda kelepçenin x 745'teki rengiyle örtülür.
def kelepce_temiz(im):
    p = im.load()
    for y in range(650, 700):
        for x in range(764, 791):
            p[x, y] = p[745, y]
    for y in range(700, 762):
        for x in range(764, 800): p[x, y] = (0, 0, 0, 0)
    d = ImageDraw.Draw(im); d.line([(791, 652), (791, 698)], fill=CIZ, width=4); d.line([(764, 699), (791, 699)], fill=CIZ, width=3)
    return im
CIZ = (18, 17, 20, 255)
UST4 = kelepce_temiz(kiris_sil(UST4)); YUMRUK4 = kiris_sil(YUMRUK4)
def sik(im, f_sag, f_on, a_sag=560, a_on=360, on_bas=240):
    """Satır satır: a_sag'ın sağı f_sag(y) oranında a_sag'a doğru, [on_bas, a_on] aralığı f_on(y) oranında a_on'a doğru daralır."""
    o = Image.new('RGBA', im.size)
    for y in range(im.height):
        s = im.crop((0, y, im.width, y + 1)); fs, fo = f_sag(y), f_on(y)
        sol = s.crop((0, 0, on_bas, 1)); o.alpha_composite(sol, (0, y))
        on = s.crop((on_bas, 0, a_on, 1)); w = max(1, round(on.width * fo)); o.alpha_composite(on.resize((w, 1), Image.LANCZOS), (a_on - w, y))
        orta = s.crop((a_on, 0, a_sag, 1)); o.alpha_composite(orta, (a_on, y))
        sag = s.crop((a_sag, 0, im.width, 1)); w = max(1, round(sag.width * fs)); o.alpha_composite(sag.resize((w, 1), Image.LANCZOS), (a_sag, y))
    return o
BEL_A = 470
def sik_bel(im, g):
    """Bel: 500. satırdan aşağıda BEL_A'nın sağı g(y) oranında daralır (bel arkası, arka kol ve yumruk birlikte içeri gelir)."""
    o = Image.new('RGBA', im.size)
    for y in range(im.height):
        s = im.crop((0, y, im.width, y + 1)); f = g(y)
        o.alpha_composite(s.crop((0, 0, BEL_A, 1)), (0, y))
        sag = s.crop((BEL_A, 0, im.width, 1)); w = max(1, round(sag.width * f)); o.alpha_composite(sag.resize((w, 1), Image.LANCZOS), (BEL_A, y))
    return o
def rampa_f(noktalar):
    def f(y):
        if y <= noktalar[0][0]: return noktalar[0][1]
        for (y0, v0), (y1, v1) in zip(noktalar, noktalar[1:]):
            if y <= y1: return v0 + (v1 - v0) * (y - y0) / (y1 - y0)
        return noktalar[-1][1]
    return f
KALINLIK = {
    1: dict(sag=rampa_f([(0, 1.0)]), on=rampa_f([(0, 1.0)]), bel=rampa_f([(500, 1.0), (590, 0.93)])),
    2: dict(sag=rampa_f([(300, 1.0), (390, 0.87), (600, 0.86)]), on=rampa_f([(320, 1.0), (360, 0.9), (440, 0.9), (490, 1.0)]), bel=rampa_f([(500, 1.0), (590, 0.92)])),
}
def xs(x, y, n):   # sıkıştırmadan sonra v4 x'inin yeni yeri
    f = KALINLIK[n]
    if x >= 560: x = 560 + (x - 560) * f['sag'](y)
    elif 240 <= x < 360: x = 360 - (360 - x) * f['on'](y)
    if x >= BEL_A: x = BEL_A + (x - BEL_A) * f['bel'](y)
    return x
# ---------------- v5 alt beden ----------------
ALT5 = kes(W5, [(292,612),(578,612),(600,700),(606,1040),(700,1060),(700,1356),(222,1356),(222,1150),(268,1050),(282,990),(292,700)])
DY5, SY5 = 13, 0.98                    # kuşağın üstü v4'ün beline (y 625), bacak boyu v4'ünkine iner
CX5, CX4 = 424, 437
GEN = rampa_f([(612, 1.07), (720, 1.12), (880, 1.2), (1000, 1.15), (1100, 1.12), (1200, 1.06), (1290, 1.03)])
def alt_kur():
    a = soguk(ALT5); b = a.getbbox(); a = a.crop((0, b[1], a.width, b[3]))
    h = round(a.height * SY5); a = a.resize((a.width, h), Image.LANCZOS)
    o = Image.new('RGBA', (TW, TH))
    for yy in range(h):
        y5 = b[1] + yy / SY5; f = GEN(y5); s = a.crop((0, yy, a.width, yy + 1)); w = round(a.width * f)
        o.alpha_composite(s.resize((w, 1), Image.LANCZOS), (round(OX + CX4 - CX5 * f), OY + b[1] + DY5 + yy))
    return o
ALT = alt_kur()
# ---------------- v5 yayı: el çıkar, yumruğun içine oturur ----------------
YAY_OLCEK = 0.9
TUTUS5, TUTUS4 = (45, 651), (78, 482)  # v5'te yayın tutulduğu yer; v4 yumruğunun ortası
def yay_kur():
    # yalnız yay ve kiriş: v5'in eli ve önkolu (y 573-689 arası) dışarıda; kirişin o aradaki parçası düz çizgiyle bağlanır
    y = kes(W5, [(0,40),(205,40),(205,572),(0,572)])
    y.alpha_composite(kes(W5, [(0,690),(262,690),(262,1060),(0,1060)], cikar=([(0,690),(152,690),(152,714),(0,714)],)))
    d = ImageDraw.Draw(y); d.line([(189, 568), (202, 694)], fill=(4, 6, 4, 255), width=13); d.line([(189, 568), (202, 694)], fill=(150, 152, 163, 255), width=5)
    b = y.getbbox(); y = y.crop(b)
    y = y.resize((round(y.width * YAY_OLCEK), round(y.height * YAY_OLCEK)), Image.LANCZOS)
    dx = TUTUS4[0] - (TUTUS5[0] - b[0]) * YAY_OLCEK; dy = TUTUS4[1] - (TUTUS5[1] - b[1]) * YAY_OLCEK
    return tuval(y, round(OX + dx), round(OY + dy))
YAY = yay_kur()
# ---------------- sadak, kayış ----------------
CIZ = (18, 17, 20, 255)
DERI = [(25,24,27),(34,33,36),(45,43,46),(57,54,57),(70,67,69),(84,80,82)]          # soğuk, koyu deri
KAYIS = [(28,30,35),(39,42,48),(54,58,64),(72,76,82)]
AHSAP = [(33,30,30),(48,44,43),(64,59,57),(82,77,74)]
TUY = [(70,74,80),(104,108,114),(138,142,146),(170,173,175)]
def kontur(im, k=3):
    a = im.getchannel('A').point(lambda v: 255 if v > 0 else 0); d = a.filter(ImageFilter.MaxFilter(2 * k + 1))
    o = Image.new('RGBA', im.size, CIZ); o.putalpha(ImageChops.subtract(d, a)); o.alpha_composite(im); return o
def boru(m, b, r0, r1, ramp, gun=-0.5):
    o = Image.new('RGBA', (TW, TH)); p = o.load(); ux, uy = b[0] - m[0], b[1] - m[1]; ln = math.hypot(ux, uy); ux, uy = ux / ln, uy / ln
    R = max(r0, r1) + 2
    for y in range(int(min(m[1], b[1]) - R), int(max(m[1], b[1]) + R)):
        for x in range(int(min(m[0], b[0]) - R), int(max(m[0], b[0]) + R)):
            dx, dy = x - m[0], y - m[1]; t = dx * ux + dy * uy
            if t < 0 or t > ln: continue
            d = dx * -uy + dy * ux; r = r0 + (r1 - r0) * t / ln
            if abs(d) > r: continue
            u = d / r; i = int((1 - (u - gun) / 2.2) * len(ramp)); i = max(0, min(len(ramp) - 1, i))
            if t < 16: i = max(0, i - 2) if t > 7 else min(len(ramp) - 1, i + 1)
            for tb in (0.3, 0.68):
                if abs(t - tb * ln) < 7: i = max(0, i - 2)
            if abs(u - 0.38) < 0.06 and int(t) % 14 < 7: i = min(len(ramp) - 1, i + 1)
            p[x, y] = ramp[i] + (255,)
    return o
def ok(p0, p1, kalin=10, tuy=56):
    o = Image.new('RGBA', (TW, TH)); d = ImageDraw.Draw(o); ux, uy = p1[0] - p0[0], p1[1] - p0[1]; ln = math.hypot(ux, uy); ux, uy = ux / ln, uy / ln
    nx, ny = -uy, ux
    d.line([p0, p1], fill=AHSAP[1] + (255,), width=kalin)
    d.line([(p0[0] + nx * 2, p0[1] + ny * 2), (p1[0] + nx * 2, p1[1] + ny * 2)], fill=AHSAP[3] + (255,), width=3)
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
    o = Image.new('RGBA', (TW, TH)); ux, uy = m[0] - b[0], m[1] - b[1]; ln = math.hypot(ux, uy); a0 = math.atan2(uy, ux)
    for i, (da, boy) in enumerate(oklar):
        a = a0 + math.radians(da); off = (i - (len(oklar) - 1) / 2) * 15
        p0 = (m[0] - math.cos(a0) * 30 - math.sin(a0) * off, m[1] - math.sin(a0) * 30 + math.cos(a0) * off)
        o.alpha_composite(kontur(ok(p0, (p0[0] + math.cos(a) * boy, p0[1] + math.sin(a) * boy)), 2))
    o.alpha_composite(kontur(boru(m, b, r0, r1, DERI), 3))
    d = ImageDraw.Draw(o); nx, ny = -uy / ln, ux / ln
    d.polygon([(m[0] + nx * r0 * .8, m[1] + ny * r0 * .8), (m[0] - nx * r0 * .8, m[1] - ny * r0 * .8),
               (m[0] - nx * r0 * .6 - ux / ln * 9, m[1] - ny * r0 * .6 - uy / ln * 9), (m[0] + nx * r0 * .6 - ux / ln * 9, m[1] + ny * r0 * .6 - uy / ln * 9)], fill=(14, 12, 14, 255))
    return o
def kayis(noktalar, en=22):
    o = Image.new('RGBA', (TW, TH)); d = ImageDraw.Draw(o)
    d.line(noktalar, fill=KAYIS[1] + (255,), width=en, joint='curve')
    d.line([(x - 3, y - 6) for x, y in noktalar], fill=KAYIS[3] + (255,), width=3)
    return kontur(o, 2)
def P(x, y, n): return (OX + xs(x, y, n), OY + y)       # v4 noktası -> tuval (kalınlığa göre)
SADAK_B = dict(m=(700, 236), b=(478, 590), oklar=[(-10, 150), (0, 190), (10, 140)], kayis=[(590, 300), (640, 282), (676, 262)])
SADAK_C = dict(m=(812, 640), b=(700, 870), oklar=[(-14, 140), (-4, 178), (6, 150), (15, 125)], kayis=None)
def kur(n, yer='B', govde_dahil=True):
    f = KALINLIK[n]; ust = tuval(sik_bel(sik(UST4, f['sag'], f['on']), f['bel']))
    s = SADAK_B if yer == 'B' else SADAK_C
    o = Image.new('RGBA', (TW, TH))
    o.alpha_composite(sadak(P(*s['m'], n), P(*s['b'], n), s['oklar']))
    govde = Image.new('RGBA', (TW, TH)); govde.alpha_composite(ALT); govde.alpha_composite(ust)
    o.alpha_composite(govde)
    if s['kayis']: o.alpha_composite(kayis([P(x, y, n) for x, y in s['kayis']]))
    # yay ve kiriş bedenin önünde, yay kolunun (önkol ve yumruk) arkasında
    o.alpha_composite(YAY)
    on = tuval(YUMRUK4); o.alpha_composite(on)
    return o, govde
def olcek_boy(govde):
    b = govde.getbbox(); return b, b[3] - b[1]
def indir(o, govde, boy):
    """Ölçek bedenin boyundan (börk ucu - ayak): yay ve oklar bu boya sayılmaz. Kırpma her şeyi kapsar, 2 px pay bırakır."""
    gb, H = olcek_boy(govde); k = boy / H; b = o.getbbox()
    q = o.crop((b[0] - 8, b[1] - 8, b[2] + 8, b[3] + 8))
    r = q.convert('RGBa').resize((round(q.width * k), round(q.height * k)), Image.BOX).convert('RGBA')
    r.putalpha(q.getchannel('A').resize(r.size, Image.BOX).point(lambda v: 255 if v > 127 else 0))
    return r.crop(r.getbbox())
def omuz_en(govde, boy=339):
    """Şef'in ölçtüğü yer: börk ucundan boyun %28–%33'ü (omuz ve üst kol), gövde merkezinden iki yana kesintisiz dolu aralık."""
    b, H = olcek_boy(govde); a = govde.getchannel('A').load(); cx = OX + 450; en = []
    for y in range(b[1] + int(H * .28), b[1] + int(H * .33)):
        l = r = cx
        while a[l - 1, y] > 60: l -= 1
        while a[r + 1, y] > 60: r += 1
        en.append((r - l) * boy / H)
    en.sort(); return en[0], en[len(en) // 2], en[-1]
def bel_uyluk(govde, boy=339):
    """Bel: v4'ün y 612-622 satırlarında gövde merkezinden kesintisiz en dar aralık (kol ve kuşak dışında). Uyluk: iki bacak birlikte, y 880-900 en geniş."""
    b, H = olcek_boy(govde); a = govde.getchannel('A').load(); s = boy / H; bel = []
    for y in range(OY + 612, OY + 622):
        l = r = OX + 437
        while a[l - 1, y] > 60: l -= 1
        while a[r + 1, y] > 60: r += 1
        bel.append((r - l) * s)
    uy = []
    for y in range(OY + 880, OY + 900):
        xs_ = [x for x in range(TW) if a[x, y] > 60]; uy.append((xs_[-1] - xs_[0]) * s)
    return min(bel), max(uy)
def kenar_denetimi(im, pay=4):
    a = im.getchannel('A'); w, h = im.size
    kutular = [(0, 0, w, pay), (0, h - pay, w, h), (0, 0, pay, h), (w - pay, 0, w, h)]
    return sum(1 for k in kutular if a.crop(k).getbbox())
if __name__ == '__main__':
    for n in (1, 2):
        o, g = kur(n); o.save(O + f'okcu_v7_{n}_calisma.png')
        r339 = indir(o, g, 339); r339.save(O + f'okcu_v7_{n}_339.png'); indir(o, g, 170).save(O + f'okcu_v7_{n}_170.png')
        print(n, 'tuval kenarına değen kenar sayısı:', kenar_denetimi(o), ' omuz (en az, orta, en çok):', [round(v, 1) for v in omuz_en(g)],
              ' bel, uyluk:', [round(v, 1) for v in bel_uyluk(g)], ' 339 boyut', r339.size)
    o, g = kur(1, 'C'); o.save(O + 'okcu_v7_1C_calisma.png'); indir(o, g, 339).save(O + 'okcu_v7_1C_339.png'); indir(o, g, 170).save(O + 'okcu_v7_1C_170.png')
    print('1C tuval kenarı:', kenar_denetimi(o))
