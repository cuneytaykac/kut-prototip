# Renk ölçüleri ve boyama. Lab (D65), dE76 (Şef'in ölçüsü) ve dE2000 (göze daha yakın ölçü).
import math
from functools import lru_cache
from PIL import Image, ImageChops, ImageFilter


@lru_cache(None)
def lab(r, g, b):
    f = lambda c: (c / 255) / 12.92 if c / 255 <= .04045 else ((c / 255 + .055) / 1.055) ** 2.4
    R, G, B = f(r), f(g), f(b)
    h = lambda t: t ** (1 / 3) if t > .008856 else 7.787 * t + 16 / 116
    x, y, z = h((.4124 * R + .3576 * G + .1805 * B) / .95047), h(.2126 * R + .7152 * G + .0722 * B), h((.0193 * R + .1192 * G + .9505 * B) / 1.08883)
    return 116 * y - 16, 500 * (x - y), 200 * (y - z)


def de76(a, b):
    return math.dist(a, b)


def de00(p, q):
    L1, a1, b1 = p; L2, a2, b2 = q; C = (math.hypot(a1, b1) + math.hypot(a2, b2)) / 2
    G = .5 * (1 - math.sqrt(C ** 7 / (C ** 7 + 25 ** 7))); a1 *= 1 + G; a2 *= 1 + G
    c1, c2 = math.hypot(a1, b1), math.hypot(a2, b2); h = lambda a, b: math.degrees(math.atan2(b, a)) % 360 if a or b else 0
    h1, h2 = h(a1, b1), h(a2, b2); dL, dC = L2 - L1, c2 - c1; d = h2 - h1
    if c1 * c2 == 0: d = 0
    elif d > 180: d -= 360
    elif d < -180: d += 360
    dH = 2 * math.sqrt(c1 * c2) * math.sin(math.radians(d / 2)); Lm, Cm = (L1 + L2) / 2, (c1 + c2) / 2
    hm = h1 + h2 if c1 * c2 == 0 else ((h1 + h2) / 2 if abs(h1 - h2) <= 180 else (h1 + h2 + (360 if h1 + h2 < 360 else -360)) / 2)
    T = 1 - .17 * math.cos(math.radians(hm - 30)) + .24 * math.cos(math.radians(2 * hm)) + .32 * math.cos(math.radians(3 * hm + 6)) - .2 * math.cos(math.radians(4 * hm - 63))
    Sl = 1 + .015 * (Lm - 50) ** 2 / math.sqrt(20 + (Lm - 50) ** 2); Sc = 1 + .045 * Cm; Sh = 1 + .015 * Cm * T
    Rt = -math.sin(math.radians(60 * math.exp(-((hm - 275) / 25) ** 2))) * 2 * math.sqrt(Cm ** 7 / (Cm ** 7 + 25 ** 7))
    return math.sqrt((dL / Sl) ** 2 + (dC / Sc) ** 2 + (dH / Sh) ** 2 + Rt * dC / Sc * dH / Sh)


def pikseller(im, maske=None):
    """Dolu pikseller (saydamlar atılır)"""
    im = im.convert("RGBA"); px = list(im.get_flattened_data()) if hasattr(im, "get_flattened_data") else list(im.getdata())
    if maske is not None:
        m = list(maske.get_flattened_data()) if hasattr(maske, "get_flattened_data") else list(maske.getdata())
        return [p[:3] for p, v in zip(px, m) if v > 127 and p[3] > 200]
    return [p[:3] for p in px if p[3] > 200]


def ort(P):
    L = [lab(*p) for p in P]; n = len(L)
    return tuple(sum(q[i] for q in L) / n for i in range(3))


def yayilma(P):
    L = [lab(*p)[0] for p in P]; m = sum(L) / len(L)
    return math.sqrt(sum((v - m) ** 2 for v in L) / len(L))


# ------------------------------------------------------------ boyama
def acik(im):
    """Göze göre açıklık (L*), 0-255"""
    r, g, b = im.convert("RGB").split()
    return im.convert("L")


def rampa(im, duraklar, guc=1.0, kazanc=1.0, kaydir=0):
    """Resmi açıklığına göre duraklar'daki renklere boyar (palet değişimi). duraklar: [(açıklık 0-255, (r,g,b)), ...]"""
    a = im.getchannel("A"); g = im.convert("RGB").convert("L").point(lambda v: max(0, min(255, round(v * kazanc + kaydir))))
    kan = []
    for i in range(3):
        t = []
        for v in range(256):
            for (v0, c0), (v1, c1) in zip(duraklar, duraklar[1:]):
                if v <= v1 or (v1, c1) == duraklar[-1]:
                    f = min(max((v - v0) / (v1 - v0), 0), 1); t.append(round(c0[i] + (c1[i] - c0[i]) * f)); break
        kan.append(g.point(t))
    yeni = Image.merge("RGB", kan)
    if guc < 1: yeni = Image.blend(im.convert("RGB"), yeni, guc)
    yeni.putalpha(a)
    return yeni


def carp(im, r, g, b, ek=(0, 0, 0)):
    k = im.split()
    return Image.merge("RGBA", tuple(q.point(lambda v, m=m, e=e: max(0, min(255, round(v * m + e)))) for q, m, e in zip(k, (r, g, b), ek)) + (k[3],))


def kenar_isigi(im, renk, kalin=2, yon=(0, 2), cevre=.45, guc=.95):
    """Siluetin içinde ince ışık: çepeçevre 'cevre' kadar, ışığın geldiği yanda 'guc' kadar"""
    a = im.getchannel("A").point(lambda v: 255 if v > 127 else 0)
    ic = a
    for _ in range(kalin): ic = ic.filter(ImageFilter.MinFilter(3))
    cev = ImageChops.subtract(a, ic)
    yonlu = ImageChops.subtract(a, ImageChops.offset(a, yon[0], yon[1]))
    m = ImageChops.lighter(cev.point(lambda v: round(v * cevre)), yonlu.point(lambda v: round(v * guc)))
    m = ImageChops.multiply(m, a); ust = Image.new("RGBA", im.size, tuple(renk) + (255,)); ust.putalpha(m)
    o = im.copy(); o.alpha_composite(ust)
    return o


def siluet_kenari(on, arka, maske, esik=15):
    """Siluet kenarında figürün içi ile arkasındaki resim: açıklık ve renk farkı eşiği geçen pay (%), ortalama dE2000"""
    M = maske.load(); O = on.load(); A = arka.load(); w, h = maske.size; ac = rk = n = 0; top = 0.0
    x0, y0, x1, y1 = maske.getbbox()
    for y in range(max(y0, 3), min(y1, h - 3)):
        for x in range(max(x0, 3), min(x1, w - 3)):
            if M[x, y] <= 127: continue
            for dx, dy in ((1, 0), (-1, 0), (0, -1)):
                if M[x + dx, y + dy] <= 127:
                    a = lab(*O[x, y][:3]); b = lab(*A[x + 2 * dx, y + 2 * dy][:3]); n += 1
                    ac += abs(a[0] - b[0]) > esik; rk += de00(a, b) > esik; top += de00(a, b)
    return 100 * ac / n, 100 * rk / n, top / n
