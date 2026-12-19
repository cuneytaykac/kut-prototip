"""Balta vuruşu videosunun karelerini oyun boyuna indirir; yürüyüş v4 ile aynı çizim (ham ile keskinin yarısı, v6 paleti, koyu kontur).
Tuval 640x640, v6 hizası (75, 245). Bütün kareler aynı ölçek ve aynı yerde: ayağa hizalama yok. kullanım: kare N N N ... | hepsi"""
import math, os, sys
from multiprocessing import Pool
from PIL import Image, ImageFilter
import kormos_yurume_kare as K
AN = 'kormos/anim/'; V = AN + 'kormos_vurus_v1_frames/'; D = AN + 'vurus_kare_bassiz/'; N = 640; KOY = (14, 16, 20, 255)
def zemin(p, w, h):
    """Yeşil ya da (yalnız balta ağzının altında, sol altta) kızıl kahve toprak: tasarımda yok, silinir."""
    def bos(x, y):
        r, g, b = p[x, y]; return g - max(r, b) > 22 or y > 590 and x < 175 and (r - b > 14 or g - max(r, b) > 8 or y > 618 and (r > b + 4 or r + g + b < 170))
    return [[bos(x, y) for x in range(w)] for y in range(h)]
def indir(im, z, pal):
    w, h = im.size; p = im.load(); S = w / N; o = Image.new('RGBA', (N, N)); q = o.load(); bel = {}
    def en(c):
        if c not in bel: bel[c] = min(pal, key=lambda v: 2 * (v[0] - c[0]) ** 2 + 4 * (v[1] - c[1]) ** 2 + 3 * (v[2] - c[2]) ** 2)
        return bel[c]
    for y in range(N):
        for x in range(N):
            v = []; n = 0
            for j in range(int(y * S), min(h, max(int(y * S) + 1, math.ceil((y + 1) * S - 1e-6)))):
                for e in range(int(x * S), min(w, max(int(x * S) + 1, math.ceil((x + 1) * S - 1e-6)))):
                    n += 1
                    if not z[j][e]: v.append(p[e, j])
            if not n or len(v) < .5 * n: continue
            v = [(c[0], min(c[1], max(c[0], c[2]) + 2), c[2]) for c in v]; v.sort(key=sum); q[x, y] = en(v[len(v) // 2]) + (255,)
    return o
def kare(n, kayit=True):
    im = Image.open(f'{V}{n:03d}.png').convert('RGB'); w, h = im.size; p = im.load(); z = zemin(p, w, h); ham = indir(im, z, K.palet(64)); q = im.copy(); qp = q.load()
    for y in range(h):
        for x in range(w):
            if z[y][x]: qp[x, y] = (16, 18, 20)
    u = q.filter(ImageFilter.UnsharpMask(1.4, 110, 2)); k = indir(u, z, K.palet(40)); p = k.load(); s = []
    for y in range(1, N - 1):
        for x in range(1, N - 1):
            if p[x, y][3] and 150 < sum(p[x, y][:3]) and not all(p[x + i, y + j][3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))): s.append((x, y))
    for c in s: p[c] = KOY
    m = Image.blend(k.convert('RGB'), ham.convert('RGB'), .5); m = Image.composite(m, k.convert('RGB'), k.getchannel('A'))
    for c in s: m.putpixel(c, tuple((a + b) // 2 for a, b in zip(KOY[:3], ham.getpixel(c)[:3])))
    m.putalpha(k.getchannel('A')); p = m.load(); ob = K.parcalar(bytearray(1 if t[3] else 0 for t in m.get_flattened_data()), N, N); sil = [len(g) for g in ob[1:]]
    for g in ob[1:]:
        if True:
            for c in g: p[c % N, c // N] = (0, 0, 0, 0)
    if kayit: m.save(f'{D}{n:03d}.png')
    return n, m.getbbox(), sil[:4]
if __name__ == '__main__':
    os.makedirs(D, exist_ok=True); F = [int(a) for a in sys.argv[2:]] if sys.argv[1] == 'kare' else range(len(os.listdir(V)))
    with Pool(6) as po: [print(*r) for r in po.imap(kare, F)]
