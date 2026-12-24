# python gif.py <kare klasörü> <çıktı.gif> [genişlik]: ortak palet, sabit serpme (titremesin), sonsuz döngü
import glob, sys
from PIL import Image, ImageChops
F = sorted(glob.glob(sys.argv[1] + "/*.png")); w = int(sys.argv[3]) if len(sys.argv) > 3 else 960; ac = lambda f: (lambda q: q if q.width == w else q.resize((w, q.height * w // q.width), Image.BOX))(Image.open(f).convert("RGB"))
n = 6; o = Image.new("RGB", (w * 2, ac(F[0]).height * 3)); [o.paste(ac(F[i * len(F) // n]), ((i % 2) * w, (i // 2) * (o.height // 3))) for i in range(n)]; FG = sys.argv[4:]   # figür kutuları: paletten pay alsınlar diye büyütülüp eklenir (x0,y0,x1,y1)
o2 = Image.new("RGB", (o.width, o.height + 420 * len(FG))); o2.paste(o, (0, 0)); [o2.paste(ac(F[0]).crop(tuple(int(v) for v in k.split(","))).resize((o.width, 420), 0), (0, o.height + 420 * i)) for i, k in enumerate(FG)]; pal = o2.quantize(255, method=Image.MEDIANCUT, kmeans=2)
B = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]; t = Image.new("L", (4, 4)); t.putdata([round(v * .4) for v in B]); h = ac(F[0]).height; y = Image.new("L", (w, h)); [y.paste(t, (i, j)) for j in range(0, h, 4) for i in range(0, w, 4)]; y = Image.merge("RGB", (y, y, y))
import os; ESIK = int(os.environ.get("KUT_ESIK", "5"))   # bu kadar küçük renk farkı yeniden yazılmaz: dosya küçülür, göz görmez
Z = [ImageChops.subtract(ImageChops.add(ac(f), y), Image.new("RGB", (w, h), (3, 3, 3))).quantize(palette=pal, dither=Image.Dither.NONE) for f in F]
K = []; e = Z[0].copy(); g = e.convert("RGB")   # iki tur: ikincisi yazılır, böylece son kareden ilk kareye geçiş de öteki geçişler gibi olur
for tur in (0, 1):
    for i, r in enumerate(Z):
        n = r.convert("RGB"); a, b, c = ImageChops.difference(n, g).split(); m = ImageChops.lighter(ImageChops.lighter(a, b), c).point(lambda v: 255 if v > ESIK else 0); g.paste(n, (0, 0), m); e.paste(r, (0, 0), m)
        if tur:
            q = e.copy()
            if i: q = Image.new("P", (w, h), 255); q.putpalette(e.getpalette()); q.paste(r, (0, 0), m)
            K.append(q)
K[0].save(sys.argv[2], save_all=True, append_images=K[1:], duration=80, loop=0, optimize=False, disposal=1, transparency=255); print(sys.argv[2], len(K), "kare", round(os.path.getsize(sys.argv[2]) / 1e6, 1), "MB")
