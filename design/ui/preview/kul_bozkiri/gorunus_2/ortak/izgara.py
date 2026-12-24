# Duruşları büyütüp ızgarayla gösterir (geliştirme aracı): python izgara.py <çıktı.png> <duruş:kare> ...
import sys, os
cik, ds = sys.argv[1], sys.argv[2:]; sys.argv = ["x", "3"]; os.environ["KUT_NO"] = "3"
import kur
from PIL import Image, ImageDraw
Z = 6; L = []
for d in ds:
    h, i = d.split(":"); im = (kur.domuz(int(i))[0] if h == "domuz" else kur.dusman(h, int(i), False)[0]); im = im.crop(im.getbbox()); q = Image.new("RGB", (im.width * Z, im.height * Z), (60, 84, 96)); b = im.resize(q.size, 0); q.paste(b, (0, 0), b); D = ImageDraw.Draw(q)
    for x in range(0, im.width, 10): D.line((x * Z, 0, x * Z, q.height), fill=(255, 60, 200) if x % 50 == 0 else (120, 60, 110)); D.text((x * Z + 1, 0), str(x), fill=(255, 255, 0))
    for y in range(0, im.height, 10): D.line((0, y * Z, q.width, y * Z), fill=(255, 60, 200) if y % 50 == 0 else (120, 60, 110)); D.text((1, y * Z), str(y), fill=(255, 255, 0))
    print(d, im.size); L.append(q)
o = Image.new("RGB", (sum(q.width + 10 for q in L), max(q.height for q in L))); x = 0
for q in L: o.paste(q, (x, 0)); x += q.width + 10
o.save(cik)
