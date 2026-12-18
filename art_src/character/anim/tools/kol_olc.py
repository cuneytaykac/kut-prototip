"""Demirci koşusunda kolların ölçüsü: 0 derece aşağı, artı öne. Önceki hâl ve eski çırak için elin yeri katmandan ölçülür."""
import sys, os, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image
D = "demirci_run_katman"
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "demirci_run_katman.py"), encoding="utf-8").read()
a = src.index("KOL_FAZ ="); b = src.index("# uzak_kol: duruşta"); import math; g = {"math": math}; exec(src[a:b], g)
import demirci_kol as K
for ad, uz in (("yakın", False), ("uzak", True)):
    R = []
    for i in range(12):
        u, o, _ = g["kol_acisi"](i, uz); _, e = K.eklem((0, 0), u, o); R.append((round(u), round(o), round(o - u), round(e[0]), round(e[1])))
    print(ad, "kare: üst kol, ön kol, dirsek bükülmesi, el x, el y (omuza göre)"); [print(" ", i, *r) for i, r in enumerate(R)]
    print("  el x", min(r[3] for r in R), max(r[3] for r in R), "dirsek", min(r[2] for r in R), max(r[2] for r in R), "ust", min(r[0] for r in R), max(r[0] for r in R))
renk = set(); yari = 0
for i in range(12):
    for t in json.load(open(D + "/klip.json"))["sira"]:
        for n, c in Image.open(f"{D}/{t}/{i:02d}.png").convert("RGBA").getcolors(99999):
            if c[3]: renk.add(c)
            if c[3] not in (0, 255): yari += n
print("renk", len(renk), "yari saydam", yari)
import glob
for i in range(12):                                              # delik: kol çıkınca giyside kalan kapalı boşluk
    b = Image.new("RGBA", (320, 330))
    for t in json.load(open(D + "/klip.json"))["sira"]:
        if "kol" not in t: b.alpha_composite(Image.open(f"{D}/{t}/{i:02d}.png").convert("RGBA"))
    p = b.load(); dis = {(0, 0)}; q = [(0, 0)]
    for x, y in q:
        for n in ((x+1, y), (x-1, y), (x, y+1), (x, y-1)):
            if n not in dis and 0 <= n[0] < 320 and 0 <= n[1] < 330 and not p[n][3]: dis.add(n); q.append(n)
    print(i, "kolsuz kapalı boşluk px (kemerden yukarı)", sum(1 for x in range(320) for y in range(90, 195) if not p[x, y][3] and (x, y) not in dis), end="; ")
