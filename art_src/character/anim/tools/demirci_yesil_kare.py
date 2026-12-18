"""Düz yeşil zeminli görsel ya da video karesini oyun boyuna sadık indirir: yeşil silinir, hücrenin orta rengi, ortak palet.

demirci_resim_kare.indir'den farkı: zemin renginden tanınır (kapalı boşluklar da gider) ve açık gri pikseller silinmez, yani namlu kalır.
Namlu için palete gri çelik basamakları eklenir; yalnız renksiz ve önlükten açık pikseller bunlara oturur.
"""
import math
from PIL import Image
from demirci_resim_kare import A, paletler
CELIK = [(v, v + 1, v + 4) for v in range(112, 240, 16)]


def yesil(c, pay=22): return c[1] - max(c[0], c[2]) > pay


def maske(im):
    """255: zemin."""
    im = im.convert("RGB"); w, h = im.size; b = im.tobytes(); return Image.frombytes("L", (w, h), bytes(255 if b[i + 1] - max(b[i], b[i + 2]) > 22 else 0 for i in range(0, len(b), 3)))


def parcalar(m, en=60):
    """Figürün bağlı parçaları (büyükten küçüğe), her biri piksel sırası listesi."""
    w, h = m.size; d = bytearray(255 - v for v in m.tobytes()); ob = []
    for n0 in range(w * h):
        if not d[n0]: continue
        d[n0] = 0; g = [n0]
        for n in g:
            x, y = n % w, n // w
            for a in (-1, 0, 1):
                for b in (-1, 0, 1):
                    if 0 <= x + a < w and 0 <= y + b < h and d[n + a + b * w]: d[n + a + b * w] = 0; g.append(n + a + b * w)
        if len(g) >= en: ob.append(g)
    return sorted(ob, key=len, reverse=True)


def indir(im, m, S, x0, y0, W, H, kor, g, k):
    """im'in (x0, y0) köşesinden başlayan W x H hücresi; kor: hücre biriminde."""
    p = im.load(); z = m.load(); w, h = im.size; o = Image.new("RGBA", (W, H)); q = o.load(); bel = {}; g = [v for v in g if not (v[1] > 165 and v[0] - v[2] > 125)]      # korun sarısı tene bulaşmasın
    def en(c, pal, ad):
        if (c, ad) not in bel: bel[c, ad] = min(pal, key=lambda v: 2 * (v[0] - c[0]) ** 2 + 4 * (v[1] - c[1]) ** 2 + 3 * (v[2] - c[2]) ** 2 + 3 * (v[0] - v[2] - c[0] + c[2]) ** 2)
        return bel[c, ad]
    for y in range(H):
        for x in range(W):
            v = []; n = 0
            for j in range(max(0, int(y0 + y * S)), min(h, math.ceil(y0 + (y + 1) * S))):
                for e in range(max(0, int(x0 + x * S)), min(w, math.ceil(x0 + (x + 1) * S))):
                    n += 1
                    if not z[e, j]: v.append(p[e, j])
            if not n or len(v) < .5 * n: continue
            v = [c for c in v if c[1] <= max(c[0], c[2]) + 4] or [(c[0], max(c[0], c[2]), c[2]) for c in v]      # kenara bulaşan yeşil
            dk = [c for c in v if sum(c) < 130]; u = dk if len(dk) >= .5 * len(v) else [c for c in v if sum(c) >= 130] or v
            c = tuple(sorted(t[i] for t in u)[len(u) // 2] for i in range(3)); korda = math.hypot(x - kor[0], y - kor[1]) < 9 and c[0] > 190 and c[0] - c[2] > 80
            celik = min(c) > 100 and max(c) - min(c) < 26
            q[x, y] = (en(c, k, 1) if korda else en(c, CELIK, 2) if celik else en(c, g, 0)) + (255,)
    return o
