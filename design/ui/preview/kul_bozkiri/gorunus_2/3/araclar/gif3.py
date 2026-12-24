# Döngü karelerinden GIF: python gif3.py <kare klasörü> <çıktı.gif> [süre sn=7] [renk=148] [eşik=4]. Değişmeyen piksel saydam yazılır (küçük dosya).
import io, os, struct, sys, glob
from PIL import Image, ImageChops
K, C = sys.argv[1:3]; SN, R, ES = [float(v) for v in sys.argv[3:]] + [7, 148, 4][len(sys.argv) - 3:]; R = int(R)
F = sorted(glob.glob(K + "/k_*.png")); G = [Image.open(f).convert("RGB") for f in F]; W, H = G[0].size; N = len(G)
def fark(a, b): r, g, c = ImageChops.difference(a, b).split(); return ImageChops.lighter(ImageChops.lighter(r, g), c)
def veri(q):
    o = io.BytesIO(); q.save(o, "GIF", optimize=False, interlace=0); b = o.getvalue(); i = 13 + (3 << (b[10] & 7) + 1 if b[10] & 128 else 0)
    while b[i] == 0x21:
        i += 2
        while b[i]: i += b[i] + 1
        i += 1
    f = b[i + 9]; i += 10 + (3 << (f & 7) + 1 if f & 128 else 0); return b[i:-1]
s = Image.new("RGB", (W, H * 4)); [s.paste(G[N * j // 4], (0, j * H)) for j in range(4)]
# az yer kaplayan ama rengi önemli olanlara ayrı renk: al bez ve kuşak, mürdüm ten, turkuaz uyarı, ocak ve can kutuları
P_ = list(s.resize((W // 2, H * 2), 0).get_flattened_data()); PB = bytes(s.quantize(R, method=Image.Quantize.MEDIANCUT, dither=0).getpalette()[:R * 3]).ljust(R * 3, b"\0")
for n, sec in ((22, lambda r, g, b: r > 120 and r > g * 1.9 and r > b * 1.9), (24, lambda r, g, b: r < 150 and b > g + 5 and r > g - 2), (14, lambda r, g, b: 34 < r < 120 and g + 3 < r and g - 5 < b <= g + 5), (12, lambda r, g, b: 80 < r < 185 and .5 * r < g < .72 * r and b < .62 * g), (16, lambda r, g, b: r > 84 and .72 * r <= g < .93 * r and b < .60 * r), (8, lambda r, g, b: g > 120 and g > r * 1.35 and b > r * 1.25), (10, lambda r, g, b: r > 170 and .35 * r < g < .74 * r and b < .5 * r)):
    q = [p for p in P_ if sec(*p)] or [(200, 40, 30)]; k = Image.new("RGB", (len(q), 1)); k.putdata(q); PB += bytes(k.quantize(n, method=Image.Quantize.MEDIANCUT, dither=0).getpalette()[:n * 3]).ljust(n * 3, b"\0")
R = len(PB) // 3; PB = PB.ljust(768, b"\0"); pal = Image.new("P", (1, 1)); pal.putpalette(PB[:R * 3]); T = [round(i * SN * 100 / N) for i in range(N + 1)]
o = [b"GIF89a" + struct.pack("<HHBBB", W, H, 0xF7, 0, 0) + PB + b"\x21\xFF\x0BNETSCAPE2.0\x03\x01\0\0\0"]; once = None
for i, a in enumerate(G):
    q = a.quantize(palette=pal, dither=0); kutu = (0, 0, W, H)
    if once is not None:
        m = fark(a, once).point(lambda v: 255 if v > ES else 0); kutu = m.getbbox() or (0, 0, 1, 1); z = Image.new("P", (W, H), R); z.paste(q, (0, 0), m); q = z; a = Image.composite(a, once, m)
    once = a; q = q.crop(kutu); q.putpalette(PB); o.append(b"\x21\xF9\x04" + struct.pack("<BHB", 5, T[i + 1] - T[i], R) + b"\0\x2C" + struct.pack("<HHHHB", kutu[0], kutu[1], q.width, q.height, 0) + veri(q))
open(C, "wb").write(b"".join(o) + b";"); print(C, N, "kare", round(os.path.getsize(C) / 1e6, 1), "MB")
