# Oyunun gerçek odası ve döşeme kurallarıyla kare kurar. python kur.py <1|3> a|b <çıktı.png>
import os, sys
os.environ.setdefault("KUT_NO", "1")
from PIL import Image, ImageChops, ImageDraw
import sahne as sh
from sahne import K, W, H, bos, koy, esya, isaret, kare, res, oda, zemin, arka_plan, on_ot
from boya import TABLO, rampa, isikla, cirak_kat, malzemele
import cirak as ck
NO = os.environ["KUT_NO"]; T = TABLO[NO]
KA = {"idle": ("kormos/idle", 4, 3, (-202, -344)), "walk": ("kormos/walk", 6, 4, (-187, -344)), "attack": ("kormos/attack", 4, 4, (-314, -509)), "okcu": ("kormos_archer/idle", 4, 2, (-266, -344)), "okcu_at": ("kormos_archer/attack", 4, 4, (-266, -344))}


GOZ = {"walk": "walk_eye_glow", "attack": "attack_eye_glow"}   # göz ışığının yeri = yüzün yeri


def dusman(hal, i=0, sag=False):
    y, a, b, k = KA[hal]; f = kare(f"assets/character/{y}.png", a, b, i, k, sag)
    if NO == "3":
        h = f[0].transpose(Image.FLIP_LEFT_RIGHT) if sag else f[0]; kt = h.getbbox(); q = malzemele(h.crop(kt), hal.replace("okcu_at", "okcu")); im = Image.new("RGBA", h.size); im.paste(q, kt[:2]); im = im.transpose(Image.FLIP_LEFT_RIGHT) if sag else im
        return im, f[1]
    im = rampa(f[0], T["okcu" if "okcu" in hal else "dusman"])
    if hal == "okcu":   # tür farkı: kukuleta, yüz sargısı, sadak ve kuşak koyu mürdüm; ten ve demir gece mavisi ailesinde kalır
        kt = (f[0].transpose(Image.FLIP_LEFT_RIGHT) if sag else f[0]).getbbox(); m = Image.new("L", f[0].size); d = ImageDraw.Draw(m)
        for q in ([(66, -2), (77, -2), (85, 17), (87, 22), (86, 38), (82, 44), (66, 47), (51, 39), (51, 19), (59, 16)], [(92, 26), (98, 11), (116, 11), (116, 32), (101, 45), (91, 38)], [(54, 77), (88, 77), (88, 92), (55, 92)]): d.polygon([(x + kt[0], y + kt[1]) for x, y in q], fill=255)
        im = Image.composite(rampa(f[0], T["murdum"]), im, m.transpose(Image.FLIP_LEFT_RIGHT) if sag else m)
    if hal in GOZ or hal == "idle":                                   # yüz ve sakal kemik beyazı: göz ışığının çevresinde ayrı tablo
        yon = 1 if sag else -1; kut = (f[1][0] + 5 * yon - 1, f[1][1] - 139, f[1][0] + 5 * yon + 1, f[1][1] - 137) if hal == "idle" else kare(f"assets/character/kormos/{GOZ[hal]}.png", a, b, i, k, sag)[0].getbbox()
        if kut:
            cx, cy = (kut[0] + kut[2]) / 2, (kut[1] + kut[3]) / 2; m = Image.new("L", im.size); ImageDraw.Draw(m).ellipse((cx - 13, cy - 4, cx + 13, cy + 17), fill=255)
            im = Image.composite(rampa(f[0], T["yuz"]), im, m)
    return im, f[1]


def yan_golge(im, isik_solda):
    """3. tasarım: ışığa uzak yan petrol gölgeye girer; açık figür kesilip yapıştırılmış durmasın"""
    b = im.getbbox(); a = im.getchannel("A"); r = im.convert("RGB"); m = Image.new("L", im.size); p = m.load(); B = (0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5)
    for y in range(b[1], b[3]):
        for x in range(b[0], b[2]):
            u = (x - b[0]) / (b[2] - b[0]); u = u if isik_solda else 1 - u; v = max(0, min(1, (u - .38) * 1.5 + (y - b[1]) / (b[3] - b[1]) * .30)); p[x, y] = round(255 * min(1, round(v * 6 + (B[(y // 2 % 4) * 4 + x // 2 % 4] / 16 - .5) * .9) / 6))
    q = Image.composite(ImageChops.multiply(r, Image.new("RGB", im.size, (186, 201, 208))), r, m).convert("RGBA"); q.putalpha(a); return q


def figur(im, f, x, y, ku, gunes_x, golge=46):
    px, py = (x - ku[0]) * K, (y - ku[1]) * K; g = Image.new("RGBA", (golge * 2, 16)); d = ImageDraw.Draw(g)
    for k, a in ((0, 70), (1, 60), (2, 60)): d.ellipse((k * golge * .16, k * 2, golge * 2 - k * golge * .16, 13 - k * 2), fill=T["golge"] + (a + k * 45,))
    koy(im, g, px - golge, py - 4)
    if NO == "3": f = (yan_golge(f[0], gunes_x < px), f[1])
    q, kok = isikla(f, NO, sol=gunes_x < px); koy(im, q, px - kok[0], py - kok[1])


def gosterge(im):
    d = ImageDraw.Draw(im, "RGBA")
    for i in range(5): d.rectangle(((8 + 10 * i) * K, 8 * K, (15 + 10 * i) * K - 1, 15 * K - 1), fill=(219, 140, 61, 255))
    d.rectangle((9 * K, 21 * K, 14 * K - 1, 26 * K - 1), fill=(255, 204, 77, 255))


def otlar(im, s, ku, satirlar, bos_yer=()):
    """Kuru ot, basılan üstlerde öbek öbek (GrassField'in yerine)"""
    import random
    r = random.Random(4)
    for (x0, x1, y) in satirlar:
        x = x0 + 3
        while x < x1 - 4:
            if not any(a <= x <= b for a, b in bos_yer) and r.random() < .55: esya(im, r.choice(["ot_2", "ot_3", "ot_5", "ot_3"]), x, y + .6, ku)
            x += r.choice([9, 14, 22, 31, 44])


def cadir(im, x, y, ku, ayna=False):
    """Yıkık keçe çadır ve ince dumanı; soluk, arkada"""
    c, d = res(sh.S + "yikik_cadir.png"), res(sh.S + "cadir_dumani.png"); ox, tx = 190, 172
    if ayna: c = c.transpose(Image.FLIP_LEFT_RIGHT); ox, tx = c.width - ox, c.width - tx
    px, py = round((x - ku[0]) * K - ox), round((y - ku[1]) * K - 304); koy(im, d, px + tx - 24, py + 66 - 328); koy(im, c, px, py)


def kul_tanesi(im, ku, tohum, kume, gx, gy=590):
    """Havada yanık kâğıt gibi koyu gri pullar: köşeli, kenarı açık gri, rüzgârla savrulan küçük kümeler; çevresinde ince toz. Oyunda parçacık olur"""
    import random, math
    r = random.Random(tohum); k = Image.new("RGBA", (W // 2, H // 2)); d = ImageDraw.Draw(k); ko, ac = T["pul"]
    for _ in range(kume):
        cx, cy = r.randrange(40, W - 40), int(r.triangular(170, 900, 560)); yak = r.choice((.7, 1, 1, 1.5))      # yak: göze yakınlık
        for _ in range(r.choice((2, 3, 3, 4))):
            s = r.gauss(0, 60) * yak; x, y = (cx + s) / 2, (cy + s * .30 + r.gauss(0, 20) * yak) / 2; L, E = r.uniform(2.2, 4.4) * yak, r.uniform(1.0, 2.0) * yak; a = math.radians(r.gauss(20, 38)); ca, sa = math.cos(a), math.sin(a)
            P = [(-L, -E * r.uniform(.1, .7)), (-L * r.uniform(.1, .5), -E), (L * .8, -E * r.uniform(.2, .9)), (L, E * r.uniform(0, .6)), (L * r.uniform(-.2, .4), E), (-L * .8, E * r.uniform(.3, 1))]; Q = [(x + u * ca - v * sa, y + u * sa + v * ca) for u, v in P]
            t = r.random() * .5; d.polygon(Q, fill=tuple(round(p + (q - p) * t) for p, q in zip(ko, ac)) + (235,)); d.line(Q[:3], fill=ac + (235,))
        for _ in range(r.randrange(4, 9)):
            s = r.gauss(0, 90) * yak; d.point(((cx + s) / 2, (cy + s * .3 + r.gauss(0, 34)) / 2), fill=ko + (170,))
    im.alpha_composite(k.resize((W, H), 0))


def _havuz(H_, kat=1.0):
    """Işık havuzlarının maskesi: 255 aydınlık. Kenarı serpme noktayla dağılır"""
    m = Image.new("L", (W // 2, H // 2)); p = m.load(); B = (0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5)
    for cx, cy, rx, ry in H_:
        for y in range(max(0, int(cy - ry) // 2), min(H // 2, int(cy + ry) // 2 + 1)):
            for x in range(max(0, int(cx - rx) // 2), min(W // 2, int(cx + rx) // 2 + 1)):
                d = (((x * 2 - cx) / rx) ** 2 + ((y * 2 - cy) / ry) ** 2) ** .5; v = max(0, min(1, (1 - d) * 2.4)); v = v * v * (3 - 2 * v); q = round(v * 8 + (B[(y % 4) * 4 + x % 4] / 16 - .5) * .9) / 8
                p[x, y] = max(p[x, y], round(255 * kat * max(0, min(1, q))))
    return m.resize((W, H), 0)


def golgele(im, H_, koyu_renk=(138, 164, 176)):
    """3. tasarım: havuzun dışı bulutun gölgesinde (petrol), içi altın ışıkta"""
    if NO != "3" or not H_: return im
    a = im.getchannel("A"); r = im.convert("RGB"); r2 = ImageChops.screen(r, ImageChops.multiply(r, Image.new("RGB", im.size, (120, 78, 18)))); koyu = ImageChops.multiply(r, Image.new("RGB", im.size, koyu_renk)); q = Image.composite(r2, koyu, _havuz(H_)).convert("RGBA"); q.putalpha(a); return q


def huzme(im, H_):
    """3. tasarım: yırtıktan yere inen geniş ışık huzmeleri. (üst sol, üst sağ, üst y, alt sol, alt sağ, alt y, güç)"""
    if NO != "3": return
    m = Image.new("L", (W // 2, H // 2)); p = m.load(); B = (0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5)
    for a0, a1, y0, b0, b1, y1, g in H_:
        for y in range(y0 // 2, y1 // 2):
            u = (y * 2 - y0) / (y1 - y0); s, e = a0 + (b0 - a0) * u, a1 + (b1 - a1) * u; w = max(e - s, 1); gy = min(1, u * 5) * (1 - .45 * u)
            for x in range(max(0, int(s) // 2), min(W // 2, int(e) // 2 + 1)):
                q = (x * 2 - s) / w; k_ = min(1, q * 5) * min(1, (1 - q) * 5) * (.75 + .25 * (abs(q - .42) > .10)); v = g * gy * k_; v = max(0, round(v * 40 + (B[(y % 4) * 4 + x % 4] / 16 - .5) * .9) / 40); p[x, y] = min(255, p[x, y] + round(255 * v))
    k = Image.new("RGBA", im.size, (255, 224, 150, 0)); k.putalpha(m.resize((W, H), 0)); im.alpha_composite(k)


def yer_isigi(im, H_):
    """Havuzun ovadaki ucu: basılan yerin hemen ardında yatık, ince bir aydınlık"""
    if NO != "3": return
    k = Image.new("RGBA", im.size, (222, 178, 98, 0)); k.putalpha(_havuz([(x, y - 2, rx * .92, 26) for x, y, rx, _ in H_], .55)); im.alpha_composite(k)


def a_dovus(kat=None):
    ku = (276, 199); s = oda("Steppe3_Climb"); b = (ku[1], 544.0); im = arka_plan(ku[0], 14.0, *b); gx = (120 - ku[0] * .05) * K + 748; kul_tanesi(im, ku, 5, 9, gx)
    ayak = bos(); q = lambda ad, x, y, dx, boy=9999: (lambda r: koy(ayak, r.crop((0, 0, r.width, min(r.height, boy))), (x - ku[0]) * K - dx, (y - ku[1]) * K))(res(sh.S + ad + ".png"))
    cadir(ayak, 511, 385, ku, ayna=True); q("ayak_kaya", 464, 268, 145, 470); q("ayak_iskele", 610, 269, 8); q("ayak_direk", 544, 281, 78, 416); im.alpha_composite(ayak)
    HV = [(470, 712, 340, 84), (1500, 712, 250, 84), (750, 200, 230, 130), (1430, 150, 230, 200), (1072, 290, 110, 60)]; huzme(im, [(1000, 1090, 300, 505, 800, 742, .40), (1200, 1310, 330, 1120, 1440, 742, .40), (1100, 1180, 480, 800, 1010, 742, .16)]); yer_isigi(im, [(470, 745, 340, 0), (1500, 745, 250, 0)]); e = bos()
    esya(e, "balbal_1", 344, 384.5, ku); esya(e, "balbal_3", 728, 320.5, ku); esya(e, "kul_yigini_1", 424, 385, ku)
    im.alpha_composite(e); im.alpha_composite(golgele(zemin(s, ku, [("iz_kok", 330, 389), ("iz_teker", 372, 432), ("iz_kaburga", 470, 418), ("iz_zincir", 594, 428), ("iz_kok", 700, 326)]), HV, (178, 196, 204))); e = bos()
    otlar(e, s, ku, [(304, 688, 384), (432, 496, 256), (528, 560, 272), (608, 656, 256), (688, 752, 320), (280, 304, 448)], bos_yer=((395, 455), (590, 650)))
    esya(e, "sicrama_tasi", 632, 256, ku); isaret(e, 632, 256, ku); esya(e, "catlak_tas_3", 484, 256, ku); esya(e, "kagni_tekeri", 598, 384, ku)
    im.alpha_composite(golgele(e, HV))
    figur(im, dusman("okcu", 0, False), 450, 256, ku, gx); figur(im, dusman("idle", 0, True), 366, 384, ku, gx, 60)
    figur(im, ck.cirak("attack_1", 3, True, None, cirak_kat), 420, 384, ku, gx, 40)
    figur(im, dusman("attack", 5, False), 664, 384, ku, gx, 64); g = kare("assets/character/kormos/attack_eye_glow.png", 4, 4, 5, (-314, -509), False); gb = g[0].getbbox(); uyari(im, (664 - ku[0]) * K - g[1][0] + (gb[0] + gb[2]) / 2, (384 - ku[1]) * K - g[1][1] + (gb[1] + gb[3]) / 2); koy(im, g[0], (664 - ku[0]) * K - g[1][0], (384 - ku[1]) * K - g[1][1])
    im.alpha_composite(on_ot(ku[0], *b)); gosterge(im)
    return im


GOZLER = {32: (-107.4, -81.2), 33: (-113.9, -108.9), 34: (-135.4, -137.0), 35: (-136.6, -136.1), 36: (-141.5, -128.5), 37: (-139.6, -124.0), 38: (-136.6, -121.1), 39: (-134.7, -123.3), 40: (-134.8, -123.3), 41: (-138.0, -128.7), 42: (-140.8, -129.6), 43: (-141.5, -127.9)}
IZ = [((-75, -343, -126, -285, -146, -218, -112, -165, -46, -133, 39, -117, 125, -125, 222, -164, 265, -207), (-80, -234, -72, -222, -60, -205, -38, -192, -5, -184, 35, -180, 80, -181, 130, -190, 166, -200)),
      ((138, -5, 168, -34, 179, -68, 185, -117, 165, -211, 127, -263), (77, -88, 78, -91, 80, -109, 82, -129, 73, -163, 71, -179)),
      ((-8, -373, 55, -358, 115, -328, 168, -280, 205, -220, 223, -160, 224, -105, 211, -47, 185, 3), (-9, -307, 35, -290, 75, -262, 108, -225, 127, -185, 133, -150, 130, -115, 120, -85, 107, -56))]


def kilic_izi(im, vurus, x, y, ku, yon, gecen=.018, renk=(189, 214, 240)):
    """sword_trail.gd ile aynı hesap: 1 birimlik hücreler, dıştan içe üç ton, kuyruğundan eriyen hilal"""
    import math
    uc, kab = ([(q[i], q[i + 1]) for i in range(0, len(q), 2)] for q in IZ[vurus]); L = sum(math.dist(uc[i], uc[i - 1]) for i in range(1, len(uc))) * .125
    def al(P, t):
        a = min(max(t, 0), 1) * (len(P) - 1); i = min(int(a), len(P) - 2); f = a - i; p0, p1, p2, p3 = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]
        return tuple(.5 * (2 * p1[k] + (p2[k] - p0[k]) * f + (2 * p0[k] - 5 * p1[k] + 4 * p2[k] - p3[k]) * f * f + (3 * p1[k] - p0[k] - 3 * p2[k] + p3[k]) * f ** 3) for k in (0, 1))
    hc, yak = {}, {}; n = math.ceil(L / .3)
    for s in range(n + 1):
        t = s / n; hx_, hy_ = (v * .125 for v in al(kab, t)); tx, ty = (v * .125 for v in al(uc, t)); bx, by = tx - hx_, ty - hy_; B = math.hypot(bx, by); w = min(B * .6, L * .2); d = 0
        while d < w:
            px, py = tx - bx / B * d, ty - by / B * d; c = (math.floor(px), math.floor(py)); u = (px - c[0] - .5) ** 2 + (py - c[1] - .5) ** 2
            if u < yak.get(c, 9e9): yak[c] = u; hc[c] = (t, d, w)
            d += .3
    p = gecen / .10; ac = tuple(round(v + (255 - v) * .65) for v in renk); go = tuple(round(v * .65) for v in renk); k = bos(); D = ImageDraw.Draw(k)
    for (cx, cy), (t, d, w) in hc.items():
        if t < p: continue
        g = max(w * ((t - p) / max(1 - p, .001)) ** .7, 1); s = d / g
        if s >= 1: continue
        r = ac + (255,) if s < .34 else renk + (255,) if s < .72 else go + (153,); X = (x - ku[0] + (cx if yon > 0 else -cx - 1)) * K; Y = (y - ku[1] + cy) * K; D.rectangle((X, Y, X + K - 1, Y + K - 1), fill=r)
    im.alpha_composite(k)


UYARI = os.environ.get("KUT_UYARI", "1") == "1"


def uyari(im, x, y, renk=(70, 255, 236)):
    """Öneri: göz ışığının çevresinde ışık yuvası ve kısa yatay çizgi (bugün yalnız göz ışığı var)"""
    if not UYARI: return
    if NO == "3":                                                   # açık yüzde ışık erimesin: göz çukuru kararır
        c = Image.new("RGBA", (44, 36)); ImageDraw.Draw(c).ellipse((2, 2, 41, 33), fill=(16, 34, 42, 110)); ImageDraw.Draw(c).ellipse((8, 6, 35, 29), fill=(10, 22, 28, 225)); koy(im, c, x - 22, y - 18)
    k = Image.new("RGBA", (132, 84)); p = k.load()
    for j in range(84):
        for i in range(132):
            u, v = (i // 2 * 2 - 65) / 2, (j // 2 * 2 - 41) / 2; r = (u * u + v * v) ** .5; a = max(0, 1 - r / 15) ** 1.5 * .62; a = max(a, max(0, 1 - abs(u) / 32) ** 1.3 * (abs(v) < 1.1) * 1.0, max(0, 1 - abs(v) / 15) ** 1.4 * (abs(u) < 1.1) * .8); q = round(min(1, a * (1.5 if NO == "3" else 1)) * 6) / 6
            if q > 0: w = q ** 2 * .55; p[i, j] = tuple(round(c + (255 - c) * w) for c in renk) + (round(255 * min(1, q)),)
    koy(im, k, x - 66, y - 42)


def domuz(i, sag=False):
    f = kare("assets/character/domuz/body.png", 8, 9, i, (-230, -343), sag); im = rampa(f[0], T["domuz"]); g = None
    if i in GOZLER:
        e = Image.open(sh.P + "assets/character/domuz/eye_glow.png").convert("RGBA"); e = e.transpose(Image.FLIP_LEFT_RIGHT) if sag else e; e = e.convert("RGBa").resize((e.width // 2, e.height // 2), Image.BOX).convert("RGBA"); gx, gy = GOZLER[i]; g = (e, round((-gx if sag else gx) / 2 - e.width / 2), round(gy / 2 - e.height / 2))
    return im, f[1], g


def b_ova():
    ku = (212, 2); s = oda("Steppe1_Fight"); b = (ku[1], 272.0); im = arka_plan(ku[0], 14.0, *b); gx = (120 - ku[0] * .05) * K + 748; kul_tanesi(im, ku, 9, 9, gx)
    HV = [(1180, 925, 400, 84), (1800, 800, 190, 80), (352, 770, 190, 110), (1490, 860, 230, 200)]; huzme(im, [(1010, 1100, 250, 180, 560, 830, .42), (1060, 1190, 470, 800, 1165, 954, .24), (1300, 1400, 270, 1450, 1720, 830, .36)]); yer_isigi(im, [(1180, 958, 400, 0)]); e = bos(); cadir(e, 640, 241, ku); esya(e, "balbal_2", 376, 208.5, ku); esya(e, "balbal_4", 520, 241, ku); esya(e, "kul_yigini_1", 232, 241, ku); im.alpha_composite(e)
    im.alpha_composite(golgele(zemin(s, ku, [("iz_kaburga", 330, 250), ("iz_kok", 420, 243), ("iz_zincir", 560, 252)]), HV, (178, 196, 204))); e = bos()
    otlar(e, s, ku, [(212, 288, 240), (290, 398, 208), (402, 640, 240), (644, 692, 208)], bos_yer=((285, 318), (428, 470), (566, 606), (652, 676)))
    esya(e, "kagni_tekeri", 300, 208, ku); esya(e, "catlak_tas_1", 448, 240, ku); esya(e, "sicrama_tasi", 584, 240, ku); isaret(e, 584, 240, ku); im.alpha_composite(golgele(e, HV))
    figur(im, dusman("walk", 6, False), 660, 208, ku, gx, 60)
    dx, cx = 536, 484; d = domuz(36, False); figur(im, d[:2], dx, 240, ku, gx, 92); g = d[2]; uyari(im, (dx - ku[0]) * K + g[1] + g[0].width / 2, (240 - ku[1]) * K + g[2] + g[0].height / 2); koy(im, g[0], (dx - ku[0]) * K + g[1], (240 - ku[1]) * K + g[2])
    figur(im, ck.cirak("attack_1", 3, False, None, cirak_kat), cx, 240, ku, gx, 40); kilic_izi(im, 0, cx, 240, ku, 1)
    im.alpha_composite(on_ot(ku[0], *b)); gosterge(im)
    return im


if __name__ == "__main__":
    im = {"a": a_dovus, "b": b_ova}[sys.argv[2]](); im.convert("RGB").save(sys.argv[3]); print(sys.argv[3])
