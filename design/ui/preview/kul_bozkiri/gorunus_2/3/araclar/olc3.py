# Farkları ölçer: python olc3.py a|b renk ... (düşman, düşmansız kare ile karşılaştırılıp bulunur)
import subprocess, sys, os, math
from PIL import Image, ImageChops, ImageFilter
from renk import lab, de76
G = "C:/Users/User/AppData/Local/Temp/claude/s/537372608083/scratchpad/gor/"
YER = {"a": dict(kormos=(320, 570, 440, 742), okcu=(620, 58, 750, 230), balta=(1520, 540, 1640, 742)), "b": dict(kormos=(960, 785, 1112, 950), domuz=(1184, 815, 1420, 945), okcu=(391, 650, 511, 822), yurur=(1720, 650, 1882, 822))}
TAS = {"a": (1360, 20, 1540, 226), "b": (1430, 745, 1600, 948)}
def ort(im, m):
    P = [p for p, v in zip(im.get_flattened_data(), m.get_flattened_data()) if v]; n = len(P) or 1; L = [lab(*p) for p in P]; return tuple(sum(q[i] for q in L) / n for i in range(3))
def kos(*q): subprocess.run(["node", "-e", f"const{{ciz}}=require('./kur.js');ciz('{q[0]}','{q[1]}',{{dusmansiz:{q[3]}}}).yaz('{q[2]}')"], check=True)
for ad in sys.argv[1]:
    kos(ad, "kul", G + "bos.png", 1); bos = Image.open(G + "bos.png").convert("RGB"); L = bos.convert("L"); h = L.histogram(); print(ad, "ortalama açıklık", round(sum(i * v for i, v in enumerate(h)) / sum(h)))
    for r in sys.argv[2:]:
        kos(ad, r, G + f"o_{ad}_{r}.png", 0); im = Image.open(G + f"o_{ad}_{r}.png").convert("RGB"); f = ImageChops.difference(im, bos).convert("L").point(lambda v: 255 if v > 3 else 0); s = []
        for k, b in YER[ad].items():
            m = f.crop(b).filter(ImageFilter.MedianFilter(3)); d = m.filter(ImageFilter.MaxFilter(25)); cev = ImageChops.subtract(d, m.filter(ImageFilter.MaxFilter(3))); e, o = ort(im.crop(b), m), ort(bos.crop(b), cev)
            D = [de76(lab(*p), o) for p, v in zip(im.crop(b).get_flattened_data(), m.get_flattened_data()) if v]   # iki tonlu düşmanda ortalama yanıltır: piksel piksel fark
            s.append(f"{k}: piksel {sum(D) / len(D):.0f}, 25 üstü %{100 * sum(v > 25 for v in D) // len(D)} / " + f"{k}: fark {de76(e, o):.0f} (L {e[0]:.0f}/{o[0]:.0f})")
        print("  ", r, " | ".join(s))
