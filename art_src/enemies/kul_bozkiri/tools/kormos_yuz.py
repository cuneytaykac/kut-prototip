"""Yürüyüşün 16 karesine v6 başını oturtur, küçük temizlikler, göz yeri. Girdi yurume_kare/, çıktı yurume_kare_v2/ (eskiler durur)."""
import json, math, sys
from multiprocessing import Pool
from kormos_yurume_dongu import *
REF = 62
def gri(im):
    p = im.load(); return [[(p[x, y][0] * 3 + p[x, y][1] * 6 + p[x, y][2]) / 10 if p[x, y][3] else -60 for x in range(W)] for y in range(H)]
def tepe(im):
    b = im.getbbox(); p = im.load(); xs = [x for x in range(W) if p[x, b[1]][3]]; return sum(xs) / len(xs), b[1]
def kayit(n):
    """Başın REF karesine göre yeri (dx, dy, açı°): miğfer ve yüz alanında en az fark."""
    A, B = gri(oku(REF)), gri(oku(n)); tx, ty = tepe(oku(REF)); ux, uy = tepe(oku(n)); ax, ay = round(tx), ty + 45; iy = None
    P = [(x, y) for y in range(ty + 12, ty + 74) for x in range(round(tx) - 24, round(tx) + 30, 2)]
    for ac in (-4, -3, -2, -1, 0, 1, 2, 3, 4):
        c, s = math.cos(math.radians(ac)), math.sin(math.radians(ac)); R = [(x, y, (x - ax) * c - (y - ay) * s + ax, (x - ax) * s + (y - ay) * c + ay) for x, y in P]
        for dy in range(round(uy - ty) - 4, round(uy - ty) + 5):
            for dx in range(round(ux - tx) - 5, round(ux - tx) + 6):
                t = sum(abs(A[y][x] - B[round(v) + dy][round(u) + dx]) for x, y, u, v in R) / len(R)
                if iy is None or t < iy[0]: iy = (t, dx, dy, ac)
    return n, iy
# --- keskin taban: ham karede bulanıklık alma, sonra aynı yöntemle indirme
def keskin(n):
    import kormos_yurume_kare as K
    from PIL import ImageFilter
    im = Image.open(f'{K.V}/{n:03d}.png').convert('RGB'); p = im.load(); w, h = im.size
    z = [[p[x, y][1] - max(p[x, y][0], p[x, y][2]) > 22 for x in range(w)] for y in range(h)]
    q = im.copy(); qp = q.load()
    for y in range(h):
        for x in range(w):
            if z[y][x]: qp[x, y] = (16, 18, 20)         # kenar koyuya doğru keskinleşsin, yeşil bulaşmasın
    u = q.filter(ImageFilter.UnsharpMask(1.4, 110, 2)); up = u.load()
    for y in range(h):
        for x in range(w):
            if z[y][x]: up[x, y] = p[x, y]
    K.D = AN + 'yurume_kare_keskin'; f = f'{K.D}/ham_{n:03d}.png'; u.save(f); import os
    g = f'{K.D}/{n:03d}.png'; os.replace(f, g); K.is_((g, K.palet(40)))
    o = Image.open(g); p = o.load(); b = o.load(); s = []
    for y in range(1, H - 1):                                   # v6'daki gibi kesintisiz koyu kontur (balta ağzı dışında)
        for x in range(125, W - 1):
            if p[x, y][3] and sum(p[x, y][:3]) > 150 and not all(p[x + i, y + j][3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))): s.append((x, y))
    for q in s: p[q] = (14, 16, 20, 255)
    o.save(g); return n
# --- baş
BAS = Image.open('kormos/kormos_v6_bas.png').convert('RGBA'); KX, KY = -44, 10      # v6 -> REF kayması
def bas_koy(o, dx, dy):
    """Videonun başını siler, v6 başını aynı yere koyar; çene altında açıkta kalan yer boyun tonuyla dolar."""
    p = o.load(); b = BAS.load(); kx, ky = KX + dx, KY + dy
    ort = lambda x, y: 0 <= x - kx < W and 0 <= y - ky < H and b[x - kx, y - ky][3]
    D_ = lambda q: [(x + dx, y + dy) for x, y in q]
    m = Image.new('L', (W, H)); d = ImageDraw.Draw(m)
    d.polygon(D_([(186, 48), (252, 48), (252, 92), (246, 97), (243, 116), (228, 126), (217, 126), (216, 131), (201, 131), (191, 129), (186, 112)]), fill=255); mp = m.load()
    bos = set()
    for y in range(40, 145):
        for x in range(180, 262):
            if mp[x, y] and p[x, y][3] and not ort(x, y):
                X, Y = x - dx, y - dy
                if X < 206 and Y < 128 or Y < 96 and X < 250: p[x, y] = (0, 0, 0, 0)             # miğferin/çenenin dışı: zemin
                else: bos.add((x, y))
    for x, y in bos:
        X, Y = x - dx, y - dy
        if X < 217 and Y >= 124:                # çenenin solu: omuz teni yukarı uzar, üstü kontur
            q = y
            while (x, q) in bos or sum(p[x, q][:3]) < 240 and q < y + 8: q += 1
            p[x, y] = p[x, q]
            if not p[x, y - 1][3]: p[x, y] = (14, 16, 20, 255)
        else: p[x, y] = (70, 76, 82, 255)       # çene altı gölge
    q = Image.new('RGBA', (W, H)); q.paste(BAS, (kx, ky)); o.alpha_composite(q); return o
# --- zincir: elin sağında uçan parça silinir; topuz (cx, cy, r) ve sapın eli bağlayan yeri korunur. Kutu: x0, y0, x1, y1
ZIN = {51: ((350, 233, 366, 246), (364, 224, 11)), 53: ((354, 194, 378, 242), (364, 221, 11)), 54: ((353, 193, 382, 234), (360, 216, 11)), 56: ((347, 193, 384, 230), (357, 217, 11)), 57: ((346, 192, 384, 226), (352, 219, 11)),
       59: ((331, 202, 378, 228), (338, 231, 11)), 60: ((333, 203, 376, 230), (335, 234, 11)), 62: ((325, 210, 366, 240), (330, 236, 11)), 63: ((327, 209, 366, 244), (331, 234, 11)), 65: ((334, 204, 358, 246), (332, 231, 11)), 66: ((333, 231, 352, 248), (337, 228, 11)), 68: ((330, 231, 346, 248), (344, 226, 11)), 70: ((334, 233, 350, 250), (350, 224, 11))}
def zincir(o, n):
    if n not in ZIN: return 0
    (x0, y0, x1, y1), (cx, cy, r) = ZIN[n]; p = o.load(); s = set()
    for y in range(y0, y1):
        for x in range(x0, x1):
            if p[x, y][3] and math.dist((x, y), (cx, cy)) > r and not (x <= cx and abs(y - cy) < r - 1): s.add((x, y))
    for q in s: p[q] = (0, 0, 0, 0)
    for x, y in {(x + i, y + j) for x, y in s for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))} - s:
        if p[x, y][3]: p[x, y] = (14, 16, 20, 255)
    return len(s)
def yap(tab, cik):
    """tab klasöründeki 16 kareyi işler; göz yerini döndürür."""
    import os
    os.makedirs(AN + cik, exist_ok=True); Y = {int(k): v for k, v in json.load(open(AN + 'bas_yeri.json')).items()}; G = {}
    for n in SEC:
        o = Image.open(f'{AN}{tab}/{n:03d}.png').convert('RGBA'); dx, dy = Y[n][1:3]; bas_koy(o, dx, dy); z = zincir(o, n); o.save(f'{AN}{cik}/{n:03d}.png'); G[n] = (KX + dx, KY + dy); print(n, 'baş', G[n], 'zincir', z)
    return G
if __name__ == '__main__' and sys.argv[1:] == ['kayit']:
    with Pool(6) as po: r = po.map(kayit, SEC)
    json.dump({n: i for n, i in r}, open(AN + 'bas_yeri.json', 'w')); [print(n, i) for n, i in r]
if __name__ == '__main__' and sys.argv[1:] == ['yap']:
    import os; os.makedirs(AN + 'yurume_kare_keskin', exist_ok=True)
    with Pool(6) as po: po.map(keskin, SEC)
    yap('yurume_kare', 'yurume_kare_v2'); yap('yurume_kare_keskin', 'yurume_kare_v2_keskin')
