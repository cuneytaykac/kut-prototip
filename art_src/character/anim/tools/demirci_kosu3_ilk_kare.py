"""Yeni koşu videosunun ilk karesi: demirci_run_v2 videosunun 61. karesi, gri zemini düz yeşile çevrildi, 40 piksel sağa alındı. Figürün içine dokunulmaz.

python tools/demirci_kosu3_ilk_kare.py   → demirci_kosu3_ilk_kare.png (960 x 960)
Yalnız dış kenardaki yarı saydam pikseller yeniden karıştırılır (gri + koyu kenar → yeşil + aynı koyu kenar).
Alttaki koyu yeşil yer şeridi ve işaretler mankeninkiyle aynıdır (0. kare); figüre değmez.
"""
import os, sys
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from demirci_kosu3_manken import yer_ciz

A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); YESIL, KAY, N = (3, 132, 53), 40, 61
im = Image.open(sorted(os.path.join(f"{A}/demirci_run_v2_frames", f) for f in os.listdir(f"{A}/demirci_run_v2_frames") if f.endswith(".png"))[N]).convert("RGB")
W, H = im.size; p = im.load()


def yerel(y0, x0):                                  # zemin düz değil: köşelerden doğrusal ara değer
    k = [[tuple(sorted(p[x + i, y + j][c] for i in range(-8, 9, 4) for j in range(-8, 9, 4))[12] for c in range(3)) for x in (12, W - 13)] for y in (12, H - 13)]; return k


K = yerel(0, 0)


def zemin(x, y):
    u, v = x / (W - 1), y / (H - 1); return tuple((K[0][0][c] * (1 - u) + K[0][1][c] * u) * (1 - v) + (K[1][0][c] * (1 - u) + K[1][1][c] * u) * v for c in range(3))


def uzak(x, y): g = zemin(x, y); q = p[x, y]; return max(abs(q[c] - g[c]) for c in range(3))


U = [[uzak(x, y) for x in range(W)] for y in range(H)]; ESIK = 20


def gri(x, y):                                      # sıkıştırmanın bıraktığı açık gri saçak: renksiz ve kenar çizgisinden açık
    c = p[x, y]; return max(c) - min(c) < 26 and 88 < sum(c) / 3


dis = [[False] * W for _ in range(H)]; yig = [(x, y) for x in range(W) for y in (0, H - 1)] + [(x, y) for y in range(H) for x in (0, W - 1)]
for x, y in yig: dis[y][x] = True
while yig:
    x, y = yig.pop()
    for a, b in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
        if 0 <= a < W and 0 <= b < H and not dis[b][a] and (U[b][a] <= ESIK or gri(a, b)): dis[b][a] = True; yig.append((a, b))
# içeride kalan zemin adaları (kapalı boşluklar)
ada = []; gor = [[False] * W for _ in range(H)]
for y in range(H):
    for x in range(W):
        if not dis[y][x] and not gor[y][x] and U[y][x] <= 9:
            q, s = [(x, y)], []; gor[y][x] = True
            while q:
                a, b = q.pop(); s.append((a, b))
                for c, d in ((a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)):
                    if not gor[d][c] and not dis[d][c] and U[d][c] <= 12: gor[d][c] = True; q.append((c, d))
            if len(s) >= 60: ada.append((len(s), min(a for a, _ in s), min(b for _, b in s), max(a for a, _ in s), max(b for _, b in s), s))
o = Image.new("RGB", (W, H), YESIL); yer_ciz(o, 0); w = o.load(); kenar = 0
for y in range(H):
    for x in range(W):
        if dis[y][x] or x + KAY >= W: continue
        c = p[x, y]
        d = min((abs(i) + abs(j) for i in range(-2, 3) for j in range(-2, 3) if 0 <= x + i < W and 0 <= y + j < H and dis[y + j][x + i]), default=9)
        if d <= 2:                                  # dış kenar: koyu kenar çizgisi ile zeminin karışımı
            g = zemin(x, y); k = min((p[x + i, y + j] for i in range(-3, 4) for j in range(-3, 4) if 0 <= x + i < W and 0 <= y + j < H and not dis[y + j][x + i]), key=sum); pay = sum((g[i] - k[i]) ** 2 for i in range(3)); a = max(0.0, min(1.0, sum((g[i] - c[i]) * (g[i] - k[i]) for i in range(3)) / pay)) if pay else 1.0
            if a < .97 and max(c) - min(c) < 40: c = tuple(round(k[i] * a + YESIL[i] * (1 - a)) for i in range(3)); kenar += 1
        w[x + KAY, y] = c
o.save(f"{A}/demirci_kosu3_ilk_kare.png"); print("zemin adaları:", [q[:5] for q in ada], "| yeniden karışan kenar pikseli:", kenar)
