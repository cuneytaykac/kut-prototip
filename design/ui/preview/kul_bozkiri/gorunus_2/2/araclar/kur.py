# python kur.py a_dovus <çıktı.png> : gerçek 3. oda, gerçek döşeme kuralı, karakterler gerçek boyunda. Yalnız resim klasörü ve renk tablosu değişir.
import math, os, re, sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter
import sahne as G, karakter as C
T = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../takim")).replace("\\", "/") + "/"
G.S = T; K, W, H = G.K, G.W, G.H
G.AYAK.update({"balbal_1": (68, 248), "balbal_2": (51, 175), "balbal_3": (58, 163), "balbal_4": (62, 105), "balbal_5": (52, 131), "kagni_tekeri": (104, 206), "catlak_tas_3": (98, 200), "ot_6": (48, 34)})
G.DERINLIK = True; G.DERIN = [1.0, 1.0, .97, .90, .82, .74, .66, .58, .52, .48]
import random, zlib
if not os.path.exists(T + "back_wall.png"):
    for a in ("back_wall", "back_lip"): Image.new("RGBA", (16, 16)).save(T + a + ".png")
KATLAR = [  # ad, yer (birim), izleme, döner, dikey kayma
    ("sky", (0, -56), 0, False, .2), ("sun", (-112, -78.5), .05, False, 0), ("clouds_low", (-3.25, 0), .04, True, .2), ("clouds", (-5.5, -5), .03, True, 0),
    ("mountain", (143.5, 40.4), .05, False, .2), ("mountain_light", (143.5, 40.4), .05, False, .2), ("birds", (224, 47.9), .06, False, .2), ("duman", (60, 34), .1, True, .2), ("hills", (0, 122.4), .1, True, .2),
    ("plain_far", (0, 151), .2, True, .2), ("camp", (-30.5, 99.4), .35, True, .2), ("plain_mid", (0, 160), .5, True, .2), ("plain_grass", (0, 160), .5, True, .2)]

def arka(kose, oda_h, yalniz=None):
    im = G.bos()
    for ad, (sx, sy), iz, doner, kay in KATLAR:
        if yalniz and ad not in yalniz: continue
        r = G.res(T + ad + ".png"); x = (sx - kose[0] * iz) * K; y = (sy + (oda_h - 270 - kose[1]) * kay) * K
        if doner:
            x = x % r.width - r.width
            while x < W: G.koy(im, r, x, y); x += r.width
        else: G.koy(im, r, x, y)
    return im

def golge(im, x, y, kose, en=14, guc=.40):
    """Ayak altı gölgesi: ışık sol üstten, gölge biraz sağa kayar"""
    w = round(en * K * 2); t = Image.new("L", (w + 40, 46)); d = ImageDraw.Draw(t); d.ellipse((20, 14, w + 20, 31), fill=round(255 * guc)); d.ellipse((20 + w * .2, 17, w + 20 - w * .2, 27), fill=round(255 * min(1, guc * 1.35)))
    t = t.filter(ImageFilter.BoxBlur(3)); g = Image.new("RGBA", t.size, (6, 34, 46, 255)); g.putalpha(t); G.koy(im, g, (x + 2.5 - kose[0]) * K - t.width / 2, (y - kose[1]) * K - 20)

def ayak(im, ad, x, ust, taban, kose):
    """Basamağın tutunduğu kaya ayağı ya da direk: tabana oturur, basamağın altında kesilir"""
    r = G.res(T + ad + ".png"); boy = round((taban - ust) * K) + 14; r = r.crop((0, max(0, r.height - boy), r.width, r.height)); G.koy(im, r, (x - kose[0]) * K - r.width / 2, (taban - kose[1]) * K - r.height + 6)

def hale(im, x, y, kose, r=34, c=(255, 138, 44), g=.5):
    t = Image.new("L", (r * 2, r * 2)); p = t.load()
    for j in range(r * 2):
        for i in range(r * 2):
            d = ((i - r) ** 2 + (j - r) ** 2) ** .5 / r
            if d < 1: p[i, j] = round(255 * g * int((1 - d) ** 1.6 * 6 + .5 * ((i + j) % 2)) / 6)
    q = Image.new("RGBA", t.size, c + (255,)); q.putalpha(t); G.koy(im, q, (x + 4 - kose[0]) * K - r, (y - 29.5 - kose[1]) * K - r)

def goz(im, x, y, kose, i, sag=False):
    G.figur(im, G.kormos_goz(i, sag), x, y, kose)

B4 = (0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5)      # benek sırası
def uyari(im, gozler, uz, hale=24, guc=.74, yas=1.08):
    """Saldırı uyarısı: göz üstünde beyaz öz (turkuaz halka, ince koyu çizgi), iki yana kısa ışık, yüzü aydınlatan turkuaz hâle.
    gozler: [(x, y, yarı yükseklik)] ekran pikseli, ilki yakın göz. uz: ışığın iki yana boyu; ucuna doğru incelir, beneklenip söner, koyu çizgisi yoktur.
    İki göz arasında ışık yoktur: burun kökü görünür. Hâle açık yeri daha çok boyar: burun, elmacık, miğfer kenarı ve bıyık okunur kalır"""
    TK, AC, KY = (24, 196, 204), (255, 255, 255), (5, 26, 34); px = im.load(); cx, cy, r0 = gozler[0]; x0, y0 = round(cx), round(cy)
    lum = lambda p: (.3 * p[0] + .59 * p[1] + .11 * p[2]) / 255; es = lambda X, Y: (B4[(X % 4) + (Y % 4) * 4] + .5) / 16
    def ko(X, Y, c, k):
        if not (0 <= X < W and 0 <= Y < H) or k <= 0: return
        p = px[X, Y]; A = p[3] / 255; k = min(1, k); a = k + A * (1 - k); px[X, Y] = tuple(round((q * k + o * A * (1 - k)) / a) for q, o in zip(c, p[:3])) + (round(a * 255),)
    ara_ = (min(gozler[0][0], gozler[1][0]) + .5, max(gozler[0][0], gozler[1][0]) - .5) if len(gozler) > 1 else (1, 0)      # iki göz bebeği arası
    for j in range(-hale, hale + 1):                    # hâle: yüzde güçlü, boşlukta seyrek ve soluk
        for i in range(-hale, hale + 1):
            d = math.hypot(i, j * 1.15) / hale; X, Y = x0 + i, y0 + j
            if d >= 1 or not (0 <= X < W and 0 <= Y < H): continue
            g = math.floor((1 - d) ** 1.25 * 5 + es(X, Y)) / 5
            if px[X, Y][3] > 200: l = lum(px[X, Y]); ko(X, Y, (30 + 150 * l, 150 + 105 * l, 165 + 88 * l), g * guc * (.55 + min(.45, l * 1.2)))
            else: ko(X, Y, (70, 226, 228), g * .42)
    for i in range(-uz, uz + 1):                        # ışık çizgisi
        u = abs(i) / uz; X = x0 + i
        if ara_[0] <= X <= ara_[1]: continue
        for j in range(-2, 3):
            h = (2.4 if len(gozler) < 2 or (i > 0) == (gozler[0][0] > gozler[1][0]) else 1.9) * (1 - u) ** .8; k = 1 if abs(j) <= h - .4 else 0; sol = min(1, (1 - u) * 1.9)
            if k and (sol > .8 or es(X, y0 + j) < sol): ko(X, y0 + j, AC if j == 0 and u < .62 else TK, .35 + .6 * sol)
    def ic(X, Y): return max((1 - math.hypot((X - gx) / (r * yas), (Y - gy) * (1.25 if Y > gy else 1) / r)) * r for gx, gy, r in gozler)
    for Y in range(y0 - 9, y0 + 10):                    # öz: yalnız gözün üstünde
        for X in range(x0 - 22, x0 + 23):
            d = ic(X, Y)
            if d > 1.15: ko(X, Y, AC, 1)
            elif d > 0: ko(X, Y, TK, 1)
            elif d > -1.05 and not (abs(Y - y0) <= 1) and not (ara_[0] + 1 < X < ara_[1] - 2): ko(X, Y, KY, .8)

KOR = (3.8, 2.1, 21)                                    # yakın göz, uzak göz (yarı yükseklik), ışığın iki yana boyu
def kormos_uyari(im, x, y, kose, i, sag=False, en=1.0):
    """Göz yeri oyunun kendi göz ışığı karesinden okunur: iki küme, yakın göz büyük"""
    t, k = G.kormos_goz(i, sag); a = t.getchannel("A").load(); N = {(q, r) for r in range(t.height) for q in range(t.width) if a[q, r] > 60}; KM = []
    while N:
        s = [N.pop()]; P = []
        while s:
            q = s.pop(); P.append(q)
            for n in ((q[0] + u, q[1] + v) for u in (-1, 0, 1) for v in (-1, 0, 1)):
                if n in N: N.remove(n); s.append(n)
        KM.append(P)
    KM.sort(key=len, reverse=True); ox, oy = (x - kose[0]) * K - k[0], (y - kose[1]) * K - k[1]
    uyari(im, [(ox + sum(q[0] for q in P) / len(P), oy + sum(q[1] for q in P) / len(P), r) for P, r in zip(KM[:2], (KOR[0] * en, KOR[1] * en))], KOR[2])

def okcu(i=0, sag=False):
    return G.kare("assets/character/kormos_archer/idle.png", 4, 2, i, (-202, -330), sag)

def altlik(im, x0, x1, y, kose, ek=""):
    """Tek sıra bloğun kesik yanını ve altını örten kırık kaya"""
    r = G.res(T + f"altlik_{round((x1 - x0) / 16)}{ek}.png"); G.koy(im, r, ((x0 + x1) / 2 - kose[0]) * K - r.width / 2, (y - kose[1]) * K)

OT = [("ot_2", 90), ("ot_3", 120), ("ot_4", 96), ("ot_5", 170), ("ot_3", 120), ("ot_5", 170), ("ot_6", 110)]
def ot_dik(im, parcalar, pay, tohum, kose):
    """grass_field.gd'nin dikme kuralı: kümeler, aralarında boşluk; pay = otlu bölüm"""
    r = random.Random(zlib.crc32(tohum.encode())); borc = r.uniform(0, 20)
    for sol, sag, y in parcalar:
        x = sol + r.uniform(4, 20); dik = 0
        while x < sag - 12:
            if dik > (x - sol) * pay + borc: x += 14; continue
            for _ in range(r.randint(2, 4)):
                ad, w = r.choice(OT); w /= K
                if x + w > sag - 1: break
                p = G.res(T + ad + ".png"); fy = min(G.AYAK[ad][1] / K, 11.5); G.koy(im, p, (x - kose[0]) * K, (y - fy - kose[1]) * K); x += w * r.uniform(.78, .98); dik += w * .88
            x += 14 * r.uniform(1, 2)
        borc += (sag - sol) * pay - dik

def halka(im, x, y, kose, r=22, pay=.7, kilit=True, zemin=None):
    """Geliş halkası: turkuaz, ortası beyaz, çevresi koyu çizgili (bugünkü slam_entrance.gd elipsinin yerine)"""
    R, S = r * K, r * K * .2 + 2; w, h = round(R + 12), round(S + 12); t = Image.new("RGBA", (2 * w, 2 * h)); p = t.load(); TK, AC, KY = (24, 196, 204), (255, 255, 255), (5, 26, 34)
    for j in range(2 * h):
        for i in range(2 * w):
            X, Y = (i - w + .5) / R, (j - h + .5) / S; d = math.hypot(X, Y)
            if d == 0: continue
            g = (d - 1) * d / math.hypot(X / R, Y / S)                       # çizgiye uzaklık, piksel
            c = AC if abs(g) < 1.3 else TK if abs(g) < 4 else KY if abs(g) < 6.5 else None
            if c: p[i, j] = c + (255,)
            elif d < pay and g < 0: p[i, j] = KY + (120,)
            elif g < 0: p[i, j] = TK + (70,)
    G.koy(im, t, (x - kose[0]) * K - w, (y - 1 - kose[1]) * K - h)

DI = lambda f: C.isikli(f, golge=C.SICAK_GOLGE)

def gosterge(im):
    """Can kutuları ve sarı kıvılcım: ortak/kur.py ile aynı yer ve renk (siyah çubuk oyundan kalkıyor, konmadı)"""
    d = ImageDraw.Draw(im, "RGBA")
    for i in range(5): d.rectangle(((8 + 10 * i) * K, 8 * K, (15 + 10 * i) * K - 1, 15 * K - 1), fill=(219, 140, 61, 255))
    d.rectangle((9 * K, 21 * K, 14 * K - 1, 26 * K - 1), fill=(255, 204, 77, 255))

def pul(px, r, x, y, uz, soluk):
    """Yanık kâğıt pulu: kavisli, uzunca, rüzgâra yatık. Bir kenarı kömür, öteki kenarı kül; ucu yenik"""
    aci = math.radians(r.uniform(-34, -8) + (r.random() < .2) * r.uniform(30, 60)); en = uz * r.uniform(.30, .44); bk = r.uniform(-.6, .6) * uz * .5; c, s = math.cos(aci), math.sin(aci); yen = r.uniform(.45, .8); ters = r.random() < .5
    for j in range(-int(uz) - 2, int(uz) + 3):
        for i in range(-int(uz) - 2, int(uz) + 3):
            u = (i * c + j * s) / uz; v = -i * s + j * c - bk * (1 - u * u) + bk * .5
            if abs(u) > 1: continue
            w = en * (1 - abs(u) ** 2.4) + .35; q = v / w
            if abs(q) > 1 or (u > yen and q > .1 + math.sin(i * 1.9) * .4): continue
            if ters: q = -q
            t = (74, 74, 78) if q > .52 else (122, 124, 126) if q > -.15 else (172, 172, 166)
            X, Y = round(x + i), round(y + j)
            if not (0 <= X < W and 0 <= Y < H): continue
            o = px[X, Y]; koyu = .3 * o[0] + .59 * o[1] + .11 * o[2] < 85
            if koyu: t = tuple(min(255, k + 34) for k in t)      # koyu kayanın önünde pul bir ton açılır
            px[X, Y] = tuple(round(a + (b - a) * soluk) for a, b in zip(o[:3], t)) + (255,)

def kul_tanesi(im, s, kume=7, uzak=()):
    """Havada seyrek yanık pul: rüzgâr yönünde uzayan küçük kümeler. Karakterlere, izlere ve can kutularına değmez (uzak = o katmanlar)"""
    r = random.Random(s); yasak = Image.new("L", (W // 8, H // 8)); ImageDraw.Draw(yasak).rectangle((0, 0, 270 // 8, 150 // 8), fill=255)
    for k in uzak: yasak = ImageChops.lighter(yasak, k.getchannel("A").resize(yasak.size, Image.BOX).point(lambda v: 255 if v > 6 else 0))
    yasak = yasak.filter(ImageFilter.MaxFilter(11)).load(); px = im.load(); M = []; dene = 0
    while len(M) < kume and dene < 4000:
        dene += 1; x, y = r.uniform(60, W - 60), r.uniform(60, H * .80)
        if any(math.hypot((x - a) * .8, (y - b) * 1.3) < 300 for a, b in M): continue
        T = []; n = r.choice((3, 4, 4, 5))
        for i in range(n):
            t = (i + r.uniform(-.3, .3)) / n * 2 - 1; T.append((x + t * 80 + r.uniform(-8, 8), y - t * 26 + r.uniform(-20, 20), (r.uniform(10, 13) if i == n // 2 else r.uniform(4.5, 8)), r.uniform(.72, .92)))
        if any(not (12 < a < W - 12 and 12 < b < H - 12) or yasak[int(a) // 8, int(b) // 8] for a, b, _, _ in T): continue
        M.append((x, y))
        for a, b, u, sl in T: pul(px, r, a, b, u, sl)

def govde(ku, x, y, taban, ad, z): ayak(z, ad, x, y, taban, ku)

def a_dovus(kat=None, halkali=False):
    ku = (320, 189); s = G.oda("Steppe3_Climb"); im = arka(ku, 544); L = {"arka": im.copy()}
    z = G.bos()                                         # gövdeler ve süs heykeller: zeminin arkasında
    ayak(z, "ayak_1", 464, 284, 384, ku); ayak(z, "ayak_3", 544, 292, 384, ku); ayak(z, "ayak_2", 632, 282, 384, ku)
    for ad, x, y in (("balbal_3", 344, 384), ("balbal_5", 728, 320)): G.esya(z, ad, x, y, ku)
    im.alpha_composite(z); L["sus"] = z
    ze = G.zemin(s, ku)
    for x0, x1, y in ((432, 496, 256), (528, 560, 272), (608, 656, 256)): altlik(ze, x0, x1, y, ku)
    altlik(ze, 384, 448, 192, ku, 'b')
    for ad, x, y in (("iz_kaburga", 372, 424), ("iz_zincir", 566, 412), ("iz_teker", 640, 432), ("iz_kok", 726, 356), ("iz_kok", 474, 420)):
        r = G.res(T + ad + ".png"); G.koy(ze, r, (x - ku[0]) * K - r.width / 2, (y - ku[1]) * K - r.height / 2)
    im.alpha_composite(ze); L["zemin"] = ze
    e = G.bos()
    ot_dik(e, ((304, 688, 384), (432, 496, 256), (528, 560, 272), (608, 656, 256), (688, 752, 320)), .5, "Steppe3_Climb", ku)
    G.esya(e, "kul_yigini_1", 424, 384, ku); G.esya(e, "balbal_1", 632, 256, ku); hale(e, 632, 256, ku, 30, g=.34); G.isaret(e, 632, 256, ku)
    G.esya(e, "kagni_tekeri", 532, 384, ku); G.esya(e, "catlak_tas_3", 484, 256, ku)
    im.alpha_composite(e); L["esya"] = e; D = G.bos(); P = G.bos(); f = G.bos()
    K1 = DI(C.cevir(C.dusman(G.kare("assets/character/kormos/walk.png", 6, 4, 14, (-187, -344), False)))); K2 = DI(C.dusman(G.kormos("attack", 5))); OK = DI(C.cevir(C.dusman(okcu(0), True)))
    for x, y, w in ((456, 256, 10), (404, 384, 14), (676, 384, 14), (598, 384, 11)):
        golge(f, x, y, ku, w)
    f.putalpha(ImageChops.multiply(f.getchannel("A"), ze.getchannel("A"))); im.alpha_composite(f)
    if halkali:                                         # geliş halkası göğün önünde: biri kilitli, biri büyürken
        halka(im, 632, 256, ku, 22, .95); halka(im, 544, 272, ku, 15, .5)
    G.figur(D, OK, 454, 256, ku)
    G.figur(D, K1, 404, 384, ku)
    G.figur(D, K2, 674, 384, ku); L["yalin"] = D.copy(); kormos_uyari(D, 674, 384, ku, 5)
    G.figur(P, C.isikli(C.cirak("attack_1", 0)), 598, 384, ku)
    im.alpha_composite(D); im.alpha_composite(P); kul_tanesi(im, 5, 6, (D, P, ze)); gosterge(im); L["dusman"] = L["yalin"]; L["cirak"] = P
    return (im, L) if kat else im

def yay(im, no, x, y, kose, yol, renk=(189, 214, 240), kontur=(8, 40, 54), sol=False):
    """sword_trail.gd: aynı yay noktaları, aynı kalınlık kuralı. Yalnız kontur koyu petrol"""
    t = open(G.P + "scenes/player_effects.tscn", encoding="utf-8").read(); oku = lambda k: [[float(v) for v in m.split(",")] for m in re.findall(k + r" = PackedVector2Array\(([^)]*)\)", t)][no]
    al = lambda k: list(zip(*[iter(oku(k))] * 2)); uc, sap = al("tip_points"), al("hilt_points")
    def ornek(p, r):
        n = len(p) - 1; a = min(max(r, 0), 1) * n; i = min(int(a), n - 1); f = a - i; g = lambda j: p[min(max(j, 0), n)]; o = []
        for k in (0, 1):
            q0, q1, q2, q3 = g(i - 1)[k], g(i)[k], g(i + 1)[k], g(i + 2)[k]; o.append(.5 * (2 * q1 + (q2 - q0) * f + (2 * q0 - 5 * q1 + 4 * q2 - q3) * f * f + (3 * q1 - q0 - 3 * q2 + q3) * f ** 3))
        return o
    boy = sum(math.dist(a, b) for a, b in zip(uc, uc[1:])) / 8; H_ = {}
    ac = tuple(round(v + (255 - v) * .65) for v in renk); go = tuple(round(v * .65) for v in renk)
    n = int(boy / .2)
    for j in range(n + 1):
        r = j / n
        if r < yol: continue
        h, u = ornek(sap, r), ornek(uc, r); bl = math.dist(h, u) / 8; en = min(bl * .6, boy * .2); gen = max(en * ((r - yol) / (1 - yol)) ** .7, 1); d = 0
        while d < gen:
            f = d / (bl or 1); X = (u[0] + (h[0] - u[0]) * f) / 8; Y = (u[1] + (h[1] - u[1]) * f) / 8; H_[(math.floor(X), math.floor(Y))] = ac if d / gen < .34 else renk if d / gen < .72 else go; d += .2
    dr = ImageDraw.Draw(im); P = lambda c: ((x + (-c[0] - 1 if sol else c[0]) - kose[0]) * K, (y + c[1] - kose[1]) * K)
    for c in H_: a, b = P(c); dr.rectangle((a - 1, b - 1, a + K, b + K), fill=kontur + (255,))
    for c, v in H_.items(): a, b = P(c); dr.rectangle((a, b, a + K - 1, b + K - 1), fill=v + (255,))

def on_ot(im, kose, oda_h):
    r = G.res(T + "grass_front.png"); x = (-kose[0] * 1.15 * K) % r.width - r.width
    while x < W: G.koy(im, r, x, (247.5 - (kose[1] - (oda_h - 270))) * K); x += r.width

def toz(im, x, y, kose, yon, s, n=26):
    r = random.Random(s); d = ImageDraw.Draw(im)
    for _ in range(n):
        q = r.random(); a = (x + yon * q * 34 - kose[0]) * K; b = (y - (r.random() ** 1.6) * 10 * (1 - q * .4) - kose[1]) * K; g = r.choice((4, 4, 8)); d.rectangle((a, b, a + g - 1, b + g - 1), fill=r.choice(((201, 190, 164), (165, 153, 130), (226, 214, 184))) + (255,))

def b_ova(kat=None):
    ku = (160, 2); s = G.oda("Steppe1_Fight"); im = arka(ku, 272); L = {"arka": im.copy()}; z = G.bos()
    for ad, x, y in (("balbal_4", 376, 208),): G.esya(z, ad, x, y, ku)
    im.alpha_composite(z); L["sus"] = z; ze = G.zemin(s, ku); im.alpha_composite(ze); L["zemin"] = ze; e = G.bos()
    ot_dik(e, ((0, 192, 208), (192, 272, 240), (272, 384, 208), (384, 656, 240)), .5, "Steppe1_Fight", ku)
    G.esya(e, "kul_yigini_1", 232, 240, ku)
    for x, y in ((168, 208), (584, 240)): G.esya(e, "balbal_1", x, y, ku); hale(e, x, y, ku, 30, g=.34); G.isaret(e, x, y, ku)
    G.esya(e, "kagni_tekeri", 300, 208, ku); G.esya(e, "catlak_tas_1", 448, 240, ku); G.esya(e, "catlak_tas_3", 544, 240, ku)
    im.alpha_composite(e); L["esya"] = e; f = G.bos(); D = G.bos(); P = G.bos()
    for x, w in ((408, 13), (496, 26), (330, 0)):
        if w: golge(f, x, 240, ku, w)
    f.putalpha(ImageChops.multiply(f.getchannel("A"), ze.getchannel("A"))); im.alpha_composite(f)
    halka(im, 346, 208, ku, 22, .8)                                                                       # sırada gelen Körmös'ün ineceği yer
    toz(im, 518, 240, ku, 1, 4, 34); toz(im, 416, 240, ku, 1, 9, 8)
    dm = lambda i: G.kare("assets/character/domuz/body.png", 8, 9, i, (-230, -343), False)
    G.figur(D, DI(C.domuz(dm(36))), 498, 240, ku); g = Image.open(G.P + "assets/character/domuz/eye_glow.png").convert("RGBA"); L["goz"] = g
    dz = domuz_goz(36); gx, gy = (498 - ku[0]) * K + dz[0], (240 - ku[1]) * K + dz[1]; L["yalin"] = D.copy(); uyari(D, [(gx, gy, KOR[0] + .6)], KOR[2] + 7, 32, yas=1.4)
    G.figur(P, C.isikli(C.cirak("attack_1", 2)), 408, 240, ku)
    im.alpha_composite(D); yi = G.bos(); yay(yi, 0, 408, 240, ku, .30); im.alpha_composite(yi); im.alpha_composite(P); on_ot(im, ku, 272); kul_tanesi(im, 8, 6, (D, P, yi, L["zemin"])); gosterge(im); L["dusman"] = L["yalin"]; L["cirak"] = P; L["iz"] = yi
    return (im, L) if kat else im

def domuz_goz(i):
    """Göz deliği: demir yüzün içindeki en koyu küme (oyunda EyeGlow yeri veride)"""
    f, kk = G.kare("assets/character/domuz/body.png", 8, 9, i, (-230, -343), False); b = f.getbbox(); w = b[2] - b[0]; h = b[3] - b[1]; t = [(C.lum(f.getpixel((x, y))), x, y) for x in range(b[0] + int(w * .10), b[0] + int(w * .22)) for y in range(b[1] + int(h * .38), b[1] + int(h * .62)) if f.getpixel((x, y))[3] > 200]
    t.sort(); t = t[:14]; return sum(q[1] for q in t) / 14 - kk[0], sum(q[2] for q in t) / 14 - kk[1]

if __name__ == "__main__":
    globals()[sys.argv[1]]().convert("RGB").save(sys.argv[2])
