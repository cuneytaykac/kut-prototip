# Yakın ovanın ince dokusu (4 piksel çevre ortalamasından sapma) ve düşman–duvar farkı: python olc4.py <kare klasörü> renk ...
import sys, json
from PIL import Image, ImageFilter, ImageChops, ImageStat
from renk import lab, de76
import subprocess
G = sys.argv[1]; K = "../katman/"; A = json.load(open(K + "kr.json"))
for s, kutu in (("b", (700, 760, 860, 930)), ("b", (1110, 700, 1180, 930)), ("b", (560, 860, 700, 950))):
    subprocess.run(["node", "-e", f"const{{ciz}}=require('./kur.js');ciz('{s}','kul',{{dusmansiz:1}}).yaz('{G}/bos_{s}.png')"], check=True) if kutu[0] == 700 else None
    q = Image.open(f"{G}/bos_{s}.png").convert("L").crop(kutu); print("ince doku", s, kutu, round(ImageStat.Stat(ImageChops.difference(q, q.filter(ImageFilter.BoxBlur(4)))).mean[0], 1))
subprocess.run(["node", "-e", f"const{{ciz}}=require('./kur.js');ciz('a','kul',{{dusmansiz:1}}).yaz('{G}/bos_a.png')"], check=True)
a = Image.open(f"{G}/bos_a.png").convert("RGB"); o = lambda P: tuple(sum(p[i] for p in P) / len(P) for i in range(3)); d = {n: o([lab(*p) for p in a.crop(k).resize((40, 40), 1).get_flattened_data()]) for n, k in (("sağ duvar", (1655, 540, 1745, 730)), ("alt duvar üst", (300, 790, 1500, 860)), ("sütun", (680, 380, 830, 620)))}
print({n: tuple(round(v) for v in q) for n, q in d.items()})
for r in sys.argv[2:]:
    b = Image.open(f"{G}/o_a_{r}.png").convert("RGB").load(); m = Image.open(f"{K}kr_{r}_attack.png").convert("RGBA"); k = A[f"kr_{r}_attack"]; M = m.load(); e = o([lab(*b[round(1560 - k[0]) + u, round(742 - k[1]) + v]) for v in range(m.height) for u in range(m.width) if M[u, v][3] > 200]); print(r, {n: round(de76(e, q)) for n, q in d.items()})
