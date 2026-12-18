# Demirci videosunun karelerini oyun boyuna indirir (durus: 720 px -> 294 px), arka planı siler. Renklere dokunmaz.
# kullanım: demirci_kare.py <video_kareleri> <cikti> <kare,kare,...>     tuval 320x330
import sys, os, math
from collections import deque
from multiprocessing import Pool
from PIL import Image, ImageFilter
S = 960 / 1200 * 3; W, H, X0, Y0 = 320, 330, 480 - 160 * S, 850 - 320 * S     # 850: yer çizgisi, tuvalde y=320
def bg(c): return max(c) - min(c) < 22 and sum(c) > 330 and sum(c) < 540
def kare(a):
    src, out, k, i = a
    im = Image.open(f"{src}/{k:03d}.png").convert("RGB"); w, h = im.size; p = im.load(); m = bytearray(w * h); d = deque()
    for x in range(w): d += [(x, 0), (x, h - 1)]
    for y in range(h): d += [(0, y), (w - 1, y)]
    while d:
        x, y = d.popleft()
        if not (0 <= x < w and 0 <= y < h) or m[y * w + x] or not bg(p[x, y]): continue
        m[y * w + x] = 255; d += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    for y in range(h):                                   # kol, bacak arasında kapalı kalan arka plan
        for x in range(w):
            if not m[y * w + x] and bg(p[x, y]) and sum(p[x, y]) > 420: m[y * w + x] = 254
    z = Image.frombytes("L", (w, h), bytes(m)).filter(ImageFilter.MedianFilter(5)).load()
    o = Image.new("RGBA", (W, H)); q = o.load()
    for y in range(H):
        for x in range(W):
            v = []; n = 0
            for j in range(int(Y0 + y * S), math.ceil(Y0 + (y + 1) * S)):
                for e in range(int(X0 + x * S), math.ceil(X0 + (x + 1) * S)):
                    if 0 <= e < w and 0 <= j < h:
                        n += 1
                        if not z[e, j]: v.append(p[e, j])
            if not n or len(v) < .55 * n: continue
            dk = [c for c in v if sum(c) < 120]; u = dk if len(dk) >= .5 * len(v) else [c for c in v if sum(c) >= 120] or v
            q[x, y] = tuple(sorted(c[t] for c in u)[len(u) // 2] for t in range(3)) + (255,)
    seen = set(); best = []
    for y in range(H):
        for x in range(W):
            if q[x, y][3] and (x, y) not in seen:
                c = [(x, y)]; seen.add((x, y))
                for a, b in c:
                    for e in (-1, 0, 1):
                        for f in (-1, 0, 1):
                            t = (a + e, b + f)
                            if t not in seen and 0 <= t[0] < W and 0 <= t[1] < H and q[t][3]: seen.add(t); c.append(t)
                if len(c) < 400:
                    for t in c: q[t] = (0, 0, 0, 0)
    o.save(f"{out}/{i:02d}.png"); return k, o.getbbox()
if __name__ == "__main__":
    src, out, ks = sys.argv[1:4]; os.makedirs(out, exist_ok=True)
    with Pool(8) as po: print(po.map(kare, [(src, out, int(k), i) for i, k in enumerate(ks.split(","))]))
