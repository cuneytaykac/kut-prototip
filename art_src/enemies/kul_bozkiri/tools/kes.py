"""Sahne denemelerindeki figürleri zeminden ayırır. Yalnız Pillow.
Dıştan akıtma: pikselin rengi aynı yükseklikteki zemine yakınsa ve dış çizgi değilse zemin sayılır."""
import os
from collections import deque
from PIL import Image, ImageFilter
K = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/'
# ad: (resim, kutu, ayak çizgisi y, renk eşiği, çizgiyi kalınlaştırma, figür içindeki zemin tohumları)
FIG = {
    'cirak_v1': ('v1', (270, 200, 660, 1303), 26, 5, []),
    'kormos_v1': ('v1', (680, 280, 1330, 1306), 26, 3, [(1010, 600), (1100, 720), (1090, 740), (1270, 860), (1230, 680)]),
    'domuz_v1': ('v1', (1400, 450, 2330, 1306), 26, 5, [(1860, 1250), (1850, 1150)]),
    'cirak_v2': ('v2', (240, 320, 600, 1352), 26, 5, []),
    'kormos_v2': ('v2', (720, 240, 1370, 1362), 26, 5, [(810, 650), (920, 570)]),
    'domuz_v2': ('v2', (1360, 460, 2430, 1344), 26, 5, [(2376, 1016), (1990, 1220), (1970, 1180), (1780, 1270)]),
}
ZEMIN_X = {'v1': (20, 250, 1335, 1400, 2350, 2540), 'v2': (20, 190, 1330, 1360, 2440, 2540)}
def kes(ad):
    r, kutu, esik, kalin, tohum = FIG[ad]
    tam = Image.open(K + f'sahne_deneme_{r}.png').convert('RGB'); T = tam.load()
    im = tam.crop(kutu); w, h = im.size; px = im.load()
    X = ZEMIN_X[r]; ornek = [x for i in range(0, 6, 2) for x in range(X[i], X[i + 1], 9)]
    satir = [{tuple(c // 6 for c in T[x, y]) for x in ornek} for y in range(0, tam.height)]
    yakin = bytearray(w * h); cizgi = Image.new('L', (w, h)); C = cizgi.load()
    for y in range(h):
        Y = y + kutu[1]; s = set()
        for d in range(-24, 25, 6):
            if 0 <= Y + d < tam.height: s |= satir[Y + d]
        s = [tuple(c * 6 + 3 for c in k) for k in s]; bellek = {}
        golge = r == 'v2' and Y > 1230   # v2'de ayak altındaki koyu gölge de zemindir
        for x in range(w):
            p = px[x, y]
            if p not in bellek:
                bellek[p] = min(sum((a - b) ** 2 for a, b in zip(p, q)) for q in s) < esik * esik
                if golge and max(p) < 46: bellek[p] = sum((a - b) ** 2 for a, b in zip(p, (20, 25, 30))) < 81
            yakin[y * w + x] = bellek[p]
            if max(p) < (19 if golge else 30): C[x, y] = 255
    if kalin > 1: C = cizgi.filter(ImageFilter.MaxFilter(kalin)).load()
    dis = bytearray(w * h); q = deque((x, y) for x in range(w) for y in (0, h - 1))
    q.extend((x, y) for y in range(h) for x in (0, w - 1)); q.extend((x - kutu[0], y - kutu[1]) for x, y in tohum)
    while q:
        x, y = q.popleft()
        if not (0 <= x < w and 0 <= y < h): continue
        i = y * w + x
        if dis[i] or not yakin[i] or C[x, y]: continue
        dis[i] = 1; q.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))
    for _ in range(kalin // 2 + 1):   # kalınlaştırılan payı geri ver, çizginin kendisi kalsın
        ek = [i for i in range(w * h) if not dis[i] and yakin[i] and max(px[i % w, i // w]) >= (19 if r == 'v2' and i // w + kutu[1] > 1230 else 30) and
              ((i % w and dis[i - 1]) or (i % w < w - 1 and dis[i + 1]) or (i >= w and dis[i - w]) or (i < w * (h - 1) and dis[i + w]))]
        for i in ek: dis[i] = 1
    # kopuk küçük zemin artıklarını at
    gor = bytearray(dis); 
    for b in range(w * h):
        if gor[b]: continue
        par = [b]; gor[b] = 1; k = 0
        while k < len(par):
            i = par[k]; k += 1; x = i % w
            for j in ((i - 1) if x else -1, (i + 1) if x < w - 1 else -1, i - w, i + w):
                if 0 <= j < w * h and not gor[j]: gor[j] = 1; par.append(j)
        if len(par) < 9000:
            for i in par: dis[i] = 1
    o = im.convert('RGBA'); o.putalpha(Image.frombytes('L', (w, h), bytes(0 if d else 255 for d in dis))); return o
if __name__ == '__main__':
    import sys
    from concurrent.futures import ProcessPoolExecutor
    with ProcessPoolExecutor(6) as e: ler = list(e.map(kes, FIG))
    s = Image.new('RGB', (2700, 620), (200, 60, 200)); x = 10
    for ad, o in zip(FIG, ler):
        o.save(sys.argv[1] + f'/{ad}.png')
        o = o.resize((o.width // 2, o.height // 2), 0); s.paste(o, (x, 20), o); x += o.width + 15
    s.crop((0, 0, x, 600)).save(sys.argv[1] + '/kes.png')
