# PNG kareleri -> telefonda açılacak küçük GIF (960x540, 10,8 sn). python gif_yap.py <kare klasörü> <cikti.gif> [renk=200] [esik=8] [kayarken adım=2]
# Değişmeyen piksel saydam yazılır; Pillow bunu yapmadığı için dosya burada elle birleştirilir (kareyi yine Pillow sıkıştırır).
import sys, io, os, struct
from concurrent.futures import ProcessPoolExecutor
from PIL import Image, ImageChops
N, KAY, DASH, W, H = 324, (166, 316), (88, 104), 960, 540  # KAY: kameranın kaydığı kareler; DASH: çok kısa sürdüğü için her karesi alınır
def ac(a): return Image.open(f'{a[0]}/k_{a[1]:04d}.png').convert('RGB').resize((W, H), Image.BOX)
def fark(a, b): r, g, c = ImageChops.difference(a, b).split(); return ImageChops.lighter(ImageChops.lighter(r, g), c)
def veri(q):  # tek karelik GIF'ten yalnız sıkışmış görüntü verisi
    o = io.BytesIO(); q.save(o, 'GIF', optimize=False, interlace=0); b = o.getvalue(); i = 13 + (3 << (b[10] & 7) + 1 if b[10] & 128 else 0)
    while b[i] == 0x21:
        i += 2
        while b[i]: i += b[i] + 1
        i += 1
    f = b[i + 9]; assert b[i] == 0x2C and not f & 64; i += 10 + (3 << (f & 7) + 1 if f & 128 else 0); return b[i:-1]
if __name__ == '__main__':
    K, C = sys.argv[1:3]; R, ES, AD = [int(v) for v in sys.argv[3:]] + [200, 8, 2][len(sys.argv) - 3:]
    L, i = [], 0
    while i < N: L.append(i); i += AD if KAY[0] <= i < KAY[1] else 1 if DASH[0] <= i < DASH[1] else 2
    with ProcessPoolExecutor(5) as p: G = dict(zip(L, p.map(ac, [(K, i) for i in L], chunksize=8)))
    # ortak palet: döngüye yayılmış karelerden R renk; çırağa 30, Körmös'ün gözüne 12 renk ayrılır (kuşağın kırmızısı ve turkuaz kaybolmasın)
    s = Image.new('RGB', (W, H * 4))
    for j in range(4): s.paste(G[L[len(L) * j // 4]], (0, j * H))
    PB = b''
    for im, n, y in ((s, R, Image.Quantize.MEDIANCUT), (G[20].crop((278, 356, 314, 436)), 30, Image.Quantize.MAXCOVERAGE), (G[20].crop((438, 358, 460, 370)), 12, Image.Quantize.MAXCOVERAGE)): PB += bytes(im.quantize(n, method=y, dither=0).getpalette()[:n * 3]).ljust(n * 3, b'\0')
    R = len(PB) // 3; PB = PB.ljust(768, b'\0'); pal = Image.new('P', (1, 1)); pal.putpalette(PB[:R * 3])
    T = [round(i * 10 / 3) for i in L + [N]]  # süre 10 ms basamaklı; toplamdan yuvarlanır, döngü 10,8 sn'de kalır
    o = [b'GIF89a' + struct.pack('<HHBBB', W, H, 0xF7, 0, 0) + PB + b'\x21\xFF\x0BNETSCAPE2.0\x03\x01\0\0\0']; once = None
    for k, i in enumerate(L):
        a = G[i]; q = a.quantize(palette=pal, dither=0); kutu = (0, 0, W, H)
        if once is not None:
            m = fark(a, once).point(lambda v: 255 if v > ES else 0); kutu = m.getbbox() or (0, 0, 1, 1)
            z = Image.new('P', (W, H), R); z.paste(q, (0, 0), m); q = z; a = Image.composite(a, once, m)
        once = a; q = q.crop(kutu); q.putpalette(PB)
        o.append(b'\x21\xF9\x04' + struct.pack('<BHB', 5, T[k + 1] - T[k], R) + b'\0\x2C' + struct.pack('<HHHHB', kutu[0], kutu[1], q.width, q.height, 0) + veri(q))
    open(C, 'wb').write(b''.join(o) + b';'); print(C, len(L), 'kare', T[-1] * 10, 'ms', round(os.path.getsize(C) / 1e6, 1), 'MB')
