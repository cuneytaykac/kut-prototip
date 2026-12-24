"""Yeni koşunun ilk karesi iki görünüşte yan yana: solda videoya verilecek resim (eski kahverengi), sağda aynı karenin oyundaki bugünkü hâli (al gömlek). Kredisiz.
python -B tools/demirci_kosu3_gorunus.py <ortak not klasörü>   → demirci_kosu3_gorunus.png
"""
import os, sys
sys.dont_write_bytecode = True
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); NOT = sys.argv[1]; sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), NOT + "/geri_bildirim"]
from PIL import Image, ImageChops, ImageDraw
import demirci_kosu3_kayma as K
from kontrast import yazi

N, KARE = 720, 61 - 42                                        # panel; run klibinin 0. karesi videonun 42. karesi
F, kok, taban, ms = K.oyun_kareleri(NOT); t = F[KARE]; t = t.crop(t.getbbox()); a = Image.open(f"{A}/demirci_kosu3_ilk_kare.png").convert("RGB"); s = N / a.width
r, g, b = a.crop((0, 0, 960, 846)).split(); k = ImageChops.subtract(g, ImageChops.lighter(r, b)).point(lambda v: 0 if v > 24 else 255).getbbox()
o = Image.new("RGB", (2 * N + 60, N + 100), (22, 21, 26)); d = ImageDraw.Draw(o); o.paste(a.resize((N, N), Image.LANCZOS), (20, 80))
p = Image.new("RGB", (N, N), (3, 132, 53)); t = t.resize((round((k[2] - k[0]) * s), round((k[3] - k[1]) * s)), Image.NEAREST); p.paste(t, (round(k[0] * s), round(k[1] * s)), t); o.paste(p, (N + 40, 80))
for x, y in ((20 + N // 2, "Videoya verilecek ilk kare (eski renk)"), (40 + N + N // 2, "Aynı kare, oyundaki bugünkü boyayla")): d.text((x, 40), y, font=yazi(26), fill=(255, 214, 150), anchor="mm")
o.save(f"{A}/demirci_kosu3_gorunus.png"); print(o.size)
