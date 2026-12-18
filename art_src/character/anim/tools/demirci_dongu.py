"""Koşu videosunda kusursuz kapanan döngüyü arar. kullanım: demirci_dongu.py <kare_klasörü> [ilk kare]"""
import os, sys
from PIL import Image, ImageChops, ImageStat
d = sys.argv[1]; ilk = int(sys.argv[2]) if len(sys.argv) > 2 else 14; fs = sorted(os.listdir(d))
I = [Image.open(f"{d}/{f}").convert("RGB").resize((240, 240), Image.BOX) for f in fs]; n = len(I)
D = lambda a, b: ImageStat.Stat(ImageChops.difference(I[a], I[b]).convert("L")).mean[0]
T = {p: sum(D(i, i + p) for i in range(ilk, n - p, 3)) / len(range(ilk, n - p, 3)) for p in range(6, 31)}
print("tekrar aralığı -> ortalama fark", {p: round(v, 2) for p, v in T.items()})
R = sorted((sum(D(s + k, s + k + p) for k in (-1, 0, 1)) / 3, s, p) for p in sorted(T, key=T.get)[:5] for s in range(ilk, n - p - 1))
print("en iyi kapanan (fark, başlangıç, boy)", [(round(a, 2), s, p) for a, s, p in R[:12]])
for i in range(0, n, 1):
    im = Image.open(f"{d}/{fs[i]}").convert("RGB"); bgc = im.getpixel((5, 5)); m = ImageChops.difference(im, Image.new("RGB", im.size, bgc)).convert("L").point(lambda v: 255 if v > 26 else 0); b = m.getbbox()
    print(i, b, "en", b[2] - b[0], end=" | " if i % 4 != 3 else "\n")
