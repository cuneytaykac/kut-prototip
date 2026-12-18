"""Videodaki hareketi ölçer: seçilen noktaları kareden kareye izler (yama eşleme). Çıktı: JSON {nokta: [[x, y], ...]} video pikseli.
kullanım: demirci_izle.py <kare_klasörü> <cikti.json> <ilk kare> ad=x,y ad=x,y ..."""
import json, os, sys
from multiprocessing import Pool
from PIL import Image, ImageChops, ImageStat
R, U = 26, 7          # yama yarıçapı, bir karede aranan en büyük yer değişimi
def izle(a):
    d, ilk, n, x, y = a; F = sorted(os.listdir(d)); ac = lambda i: Image.open(f"{d}/{F[i]}").convert("RGB"); yol = {ilk: (x, y)}
    for yon in (1, -1):
        p = (x, y); i = ilk; A = ac(i)
        while 0 <= i + yon < len(F):
            B = ac(i + yon); t = A.crop((p[0] - R, p[1] - R, p[0] + R, p[1] + R)); e = None
            for dx in range(-U, U + 1):
                for dy in range(-U, U + 1):
                    v = sum(ImageStat.Stat(ImageChops.difference(t, B.crop((p[0] + dx - R, p[1] + dy - R, p[0] + dx + R, p[1] + dy + R)))).mean) + .05 * (abs(dx) + abs(dy))
                    if e is None or v < e[0]: e = (v, dx, dy)
            p = (p[0] + e[1], p[1] + e[2]); i += yon; A = B; yol[i] = p
    return n, [yol[i] for i in range(len(F))]
if __name__ == "__main__":
    d, o, ilk = sys.argv[1], sys.argv[2], int(sys.argv[3]); N = [(s.split("=")[0], *map(int, s.split("=")[1].split(","))) for s in sys.argv[4:]]
    with Pool(8) as p: T = dict(p.map(izle, [(d, ilk, *n) for n in N]))
    json.dump(T, open(o, "w"))
    for n, v in T.items(): print(n, " ".join(f"{x - v[ilk][0]:+d},{y - v[ilk][1]:+d}" for x, y in v[::6]))
