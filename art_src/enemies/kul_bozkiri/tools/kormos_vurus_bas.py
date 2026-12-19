"""Vuruş karelerinde başın yeri ve eğimi: 0. kareye (v6 duruşu) göre. Kolun örttüğü noktalar dışarıda kalsın diye en iyi %65 nokta sayılır."""
import json, math
from multiprocessing import Pool
from PIL import Image, ImageFilter
V = 'kormos/anim/kormos_vurus_v1_frames/'; TEPE = {10: (354, 283), 11: (355, 283), 12: (357, 282), 18: (364, 284), 20: (366, 284), 30: (371, 284), 41: (340, 290), 45: (256, 369), 46: (256, 369)}; REF = (343, 289)
def yuk(n):
    im = Image.open(f'{V}{n:03d}.png').convert('RGB').filter(ImageFilter.GaussianBlur(.7)); p = im.load()
    return [[-60 if p[x, y][1] - max(p[x, y][0], p[x, y][2]) > 22 else (p[x, y][0] * 3 + p[x, y][1] * 6 + p[x, y][2]) / 10 for x in range(640)] for y in range(640)]
def tepe(B):
    for y in range(200, 420):
        s = [x for x in range(240, 400) if B[y][x] > -60]
        if len(s) > 1 and max(s) - min(s) < 9 and all(min(abs(x - sum(s) / len(s)) for x in [q for q in range(240, 400) if B[y + 4][q] > -60] or [0]) < 4 for _ in (0,)): return round(sum(s) / len(s)), y
def is_(n):
    A, B = yuk(0), yuk(n); t = TEPE.get(n) or tepe(B); ax, ay = 343, 330
    P = [(x, y, A[y][x]) for y in range(298, 356, 2) for x in range(320, 366, 2) if A[y][x] > -60]; iy = []
    def puan(dx, dy, ac, P):
        c, s = math.cos(math.radians(ac)), math.sin(math.radians(ac)); d = []
        for x, y, a in P:
            u, v = (x - ax) * c + (y - ay) * s + ax + dx, -(x - ax) * s + (y - ay) * c + ay + dy; d.append(abs(a - B[round(v)][round(u)]))     # ac +: saat yönünün tersi (burun aşağı)
        d.sort(); m = d[:int(len(d) * .65)]; return sum(m) / len(m)
    tx, ty = t[0] - REF[0], t[1] - REF[1]
    for ac in range(-12, 25, 3):
        # tepe sabitken dönme merkezi kayar
        r = math.radians(ac); hx, hy = REF[0] - ax, REF[1] - ay; kx, ky = hx * math.cos(r) + hy * math.sin(r) - hx, -hx * math.sin(r) + hy * math.cos(r) - hy
        for ex in range(-6, 7, 2):
            for ey in range(-6, 7, 2): q = (round(tx - kx) + ex, round(ty - ky) + ey, ac); iy.append((puan(*q, P[::2]), q))
    iy.sort(); en = iy[0]
    for _, (dx, dy, ac) in iy[:4]:
        for a in range(ac - 2, ac + 3):
            for ex in range(-2, 3):
                for ey in range(-2, 3): q = (dx + ex, dy + ey, a); z = (puan(*q, P), q); en = min(en if len(en) == 2 and en[1] != iy[0][1] else (1e9, 0), z) if en[1] == iy[0][1] else min(en, z)
    return n, t, round(en[0], 1), en[1]
if __name__ == '__main__':
    N = [2, 5, 6, 8, 10, 11, 12, 18, 20, 30, 41, 45, 46, 48, 56, 72, 74, 76, 78, 80, 82, 84, 86, 88, 92, 96]
    with Pool(6) as po: R = po.map(is_, N, 1)
    [print(*r) for r in R]; json.dump({r[0]: r[3] for r in R}, open('kormos/anim/vurus_bas_olcum.json', 'w'))
