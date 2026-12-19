"""Yürüme videosunun karelerini v6 ölçüsüne sadık indirir: yeşil silinir, hücrenin orta rengi, v6'nın ortak paleti. Çizim, parça taşıma, koyultma yok.
Ölçek sabittir ve başlangıç karesinden gelir (kaynak pikseli 2 kat, 1152'lik kare). Çıktı: kormos/anim/yurume_kare/NNN.png (tuval 539x411, v6 ile aynı hiza)"""
import glob, math, os
from multiprocessing import Pool
from PIL import Image
AN = 'kormos/anim/'; V = AN + 'kormos_yurume_v1_frames'; D = AN + 'yurume_kare'; W, H = 539, 411
def palet(n=64):
    im = Image.open('kormos/kormos_v6_birlesik.png').convert('RGBA'); c = [q[:3] for q in im.get_flattened_data() if q[3]]
    s = Image.new('RGB', (len(c), 1)); s.putdata(c); q = s.quantize(n, method=0, kmeans=5, dither=0).getpalette()[:n * 3]
    return sorted({tuple(q[i:i + 3]) for i in range(0, len(q), 3)})
def parcalar(d, w, h):
    ob = []
    for n0 in range(w * h):
        if not d[n0]: continue
        d[n0] = 0; g = [n0]
        for n in g:
            x, y = n % w, n // w
            for a in (-1, 0, 1):
                for b in (-1, 0, 1):
                    if 0 <= x + a < w and 0 <= y + b < h and d[n + a + b * w]: d[n + a + b * w] = 0; g.append(n + a + b * w)
        ob.append(g)
    return sorted(ob, key=len, reverse=True)
def is_(a):
    f, pal = a; im = Image.open(f).convert('RGB'); w, h = im.size; p = im.load(); S = w / 1152 * 2; X0, Y0 = 91 - 109, 43 - 152; bel = {}
    z = [[p[x, y][1] - max(p[x, y][0], p[x, y][2]) > 22 for x in range(w)] for y in range(h)]; o = Image.new('RGBA', (W, H)); q = o.load()
    def en(c):
        if c not in bel: bel[c] = min(pal, key=lambda v: 2 * (v[0] - c[0]) ** 2 + 4 * (v[1] - c[1]) ** 2 + 3 * (v[2] - c[2]) ** 2)
        return bel[c]
    for y in range(H):
        for x in range(W):
            v = []; n = 0
            for j in range(max(0, int((y - Y0) * S)), min(h, math.ceil((y - Y0 + 1) * S))):
                for e in range(max(0, int((x - X0) * S)), min(w, math.ceil((x - X0 + 1) * S))):
                    n += 1
                    if not z[j][e]: v.append(p[e, j])
            if not n or len(v) < .5 * n: continue
            v = [(c[0], min(c[1], max(c[0], c[2]) + 2), c[2]) for c in v]; v.sort(key=sum); q[x, y] = en(v[len(v) // 2]) + (255,)
    ob = parcalar(bytearray(1 if t[3] else 0 for t in o.get_flattened_data()), W, H)
    for g in ob[1:]:
        if len(g) < 6:
            for n in g: q[n % W, n // W] = (0, 0, 0, 0)
    o.save(f'{D}/{os.path.basename(f)}'); return os.path.basename(f)[:3], o.getbbox(), [len(g) for g in ob[:4]]
if __name__ == '__main__':
    os.makedirs(D, exist_ok=True); F = sorted(glob.glob(V + '/*.png')); P = palet(); print(len(F), Image.open(F[0]).size, 'palet', len(P))
    with Pool(6) as po:
        for r in po.imap(is_, [(f, P) for f in F], 2): print(*r)
