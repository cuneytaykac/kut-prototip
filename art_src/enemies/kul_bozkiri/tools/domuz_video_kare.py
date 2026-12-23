"""Domuz videosunun karelerini oyun boyuna sadık indirir: yeşil silinir, hücrenin orta rengi, domuz_v2'nin ortak paleti.
Silinen: yer gölgesi (koyu yeşil) ve toz (kahverengi), yalnız ayak hizasında; post videoda hafif kahverengiye kaydığı için
her karenin orta tonu ilk kareye eşitlenir. Çizim, parça taşıma, koyultma yok. Ölçek ve yer sabittir, başlangıç karesinden gelir. Çıktı: domuz/video_kare/NNN.png (560x368)."""
import glob
import math
import os
from multiprocessing import Pool
from PIL import Image
import domuz_sayfa as D

K = f'{D.KB}/domuz/'
V, C = K + 'domuz_hareket_v1_frames', K + 'video_kare'
W, H = 560, 368
YER = (88, 88)                       # domuz_v2'nin tuvaldeki sol üst köşesi
KOK = (YER[0] + 190, YER[1] + 271)   # ayak tabanı
X0, Y0 = YER[0] - 96, YER[1] - 190   # başlangıç karesinde v2 (192, 380)'de, 2 kat


POST = (152, 155, 154)               # ilk karede postun orta rengi (ham videoda)


def zemin(c, x, y):
    """Yeşil perde; ayak hizasında yer gölgesi; gövdenin gerisinde toz (önde aranmaz: kemik dişler de sıcak renkli)"""
    f = c[1] - max(c[0], c[2])
    return f > 22 or (y > 494 and f > 8) or (y > 480 and x > 400 and c[0] - c[2] > 12 and sum(c) > 130)


def palet(n=72):
    c = [q[:3] for q in Image.open(K + 'domuz_v2.png').convert('RGBA').get_flattened_data() if q[3]]
    s = Image.new('RGB', (len(c), 1))
    s.putdata(c)
    q = s.quantize(n, method=0, kmeans=5, dither=0).getpalette()[:n * 3]
    return sorted({tuple(q[i:i + 3]) for i in range(0, len(q), 3)})


def parcalar(o):
    d = bytearray(1 if t[3] else 0 for t in o.get_flattened_data())
    son = []
    for n0 in range(W * H):
        if not d[n0]:
            continue
        d[n0] = 0
        g = [n0]
        for n in g:
            x, y = n % W, n // W
            for a in (-1, 0, 1):
                for b in (-1, 0, 1):
                    if 0 <= x + a < W and 0 <= y + b < H and d[n + a + b * W]:
                        d[n + a + b * W] = 0
                        g.append(n + a + b * W)
        son.append(g)
    return sorted(son, key=len, reverse=True)


def indir(a):
    f, pal = a
    im = Image.open(f).convert('RGB')
    w, h = im.size
    p, S, bel = im.load(), w / 1152 * 2, {}
    post = [c for c in im.get_flattened_data() if c[1] - max(c[0], c[2]) < 10 and 115 < sum(c) / 3 < 190]
    kat = [POST[i] / sorted(c[i] for c in post)[len(post) // 2] for i in range(3)]
    o = Image.new('RGBA', (W, H))
    q = o.load()

    def en(c):
        if c not in bel:
            bel[c] = min(pal, key=lambda v: 2 * (v[0] - c[0]) ** 2 + 4 * (v[1] - c[1]) ** 2 + 3 * (v[2] - c[2]) ** 2)
        return bel[c]

    for y in range(H):
        for x in range(W):
            v, n = [], 0
            for j in range(max(0, int((y - Y0) * S)), min(h, math.ceil((y - Y0 + 1) * S))):
                for e in range(max(0, int((x - X0) * S)), min(w, math.ceil((x - X0 + 1) * S))):
                    n += 1
                    c = p[e, j]
                    if not zemin(c, e * 640 / w, j * 640 / h):
                        v.append(tuple(min(255, round(c[i] * kat[i])) for i in range(3)))
            if not n or len(v) < .5 * n:
                continue
            v = sorted(((c[0], min(c[1], max(c[0], c[2]) + 2), c[2]) for c in v), key=sum)
            q[x, y] = en(v[len(v) // 2]) + (255,)
    ob = parcalar(o)
    for g in ob[1:]:
        if len(g) < 12 or max(g) // W > 300:          # kopuk kırıntı ya da yerde kalan toz
            for n in g:
                q[n % W, n // W] = (0, 0, 0, 0)
    o.save(f'{C}/{os.path.basename(f)}')
    return os.path.basename(f)[:3], o.getbbox(), [len(g) for g in ob[:3]]


if __name__ == '__main__':
    os.makedirs(C, exist_ok=True)
    F, P = sorted(glob.glob(V + '/*.png')), palet()
    print(len(F), Image.open(F[0]).size, 'palet', len(P))
    with Pool(6) as po:
        for r in po.imap(indir, [(f, P) for f in F], 2):
            print(*r)
