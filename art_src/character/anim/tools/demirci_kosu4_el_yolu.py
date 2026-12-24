"""Elin ve omzun bir turdaki yolu: bugünkü hedef ve yeni hedef (kol + omuz) yan yana. Her nokta ekranın bir karesi (1/60 sn), ölçü oyunun uzaklığı (çırak 147 piksel).

python -B tools/demirci_kosu4_el_yolu.py <ortak not klasörü>   → demirci_kosu4_el_yolu.png
"""
import os, sys
sys.dont_write_bytecode = True
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); sys.path[:0] = [sys.argv[1] + "/geri_bildirim", os.path.dirname(os.path.abspath(__file__))]
from PIL import Image, ImageDraw
from kontrast import yazi
import demirci_kosu4_manken as Y
M = Y.M; W, H, B = 620, 560, 62; KAH, TUR_, GRI = (60, 34, 20), (206, 92, 24), (150, 128, 100)
o = Image.new("RGB", (2 * W, H), (244, 232, 206)); d = ImageDraw.Draw(o)
for s, (ad, k, i) in enumerate((("Bugünkü koşu: el aynı ince çizgide gidip geliyor", Y.ESKI, 14), ("Yeni hedef: el geniş bir halka çiziyor, omuz da dönüyor", Y.kosu_omuz, 14))):
    q = Y.olc(k, "y"); e = q["el"]; X = s * W; b = 4.1; f = lambda c: (X + 250 + c[0] * b, 700 - c[1] * b)
    J = M.eklem(k(i / 38))["y"]; P = [f((J[t][0] * 147, J[t][1] * 147)) for t in ("omuz", "dirsek", "el")]
    d.line(P, fill=(222, 204, 170), width=46, joint="curve"); [d.ellipse((x - 23, y - 23, x + 23, y + 23), fill=(222, 204, 170)) for x, y in P]      # kolun kendisi, soluk
    d.line([f(c) for c in e + e[:1]], fill=GRI, width=3)
    for c in e: x, y = f(c); d.ellipse((x - 6, y - 6, x + 6, y + 6), fill=TUR_)
    O = [(J["y"]["omuz"][0] * 147 - J["omuz"][0] * 147 + 0, J["y"]["omuz"][1] * 147 - J["omuz"][1] * 147) for J in (M.eklem(k(n / 38)) for n in range(38))]; J0 = M.eklem(k(i / 38)); g = lambda c: f((c[0] + J0["omuz"][0] * 147, c[1] + J0["omuz"][1] * 147))
    d.line([g(c) for c in O + O[:1]], fill=(70, 96, 128), width=4); [d.ellipse((x - 5, y - 5, x + 5, y + 5), fill=(70, 96, 128)) for x, y in map(g, O)]
    d.text((X + 18, 12), ad, font=yazi(22), fill=KAH)
    d.text((X + 18, 44), f"El bir turda {q['yol']:.0f} piksel yol alıyor. Omuz {max(a for a, _ in O) - min(a for a, _ in O):.0f} piksel gidip geliyor.", font=yazi(19), fill=KAH)
    x, y = g(O[0]); d.text((x - 24, y - 62), "omuz", font=yazi(18), fill=(70, 96, 128))
d.line((W, 0, W, H), fill=GRI, width=2); d.text((18, H - 34), "Çırak sağa koşuyor. Her nokta ekranın bir karesi.", font=yazi(18), fill=GRI); d.text((W + 18, H - 34), "Ölçü oyundaki boy: çırak 147 piksel.", font=yazi(18), fill=GRI)
y = f"{A}/demirci_kosu4_el_yolu.png"; o.save(y); print(y, o.size)
