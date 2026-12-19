"""Körmös parçaları (C yolu): yeşil zemini ayırır, hizalar, çizim ölçeğine indirir. Parça yeniden çizilmez, boyanmaz. Yalnız Pillow."""
import math
from PIL import Image
from kes import K
KL = K + 'kormos/'
BOY = 1944                       # gövdenin 2560'lık resimdeki boyu; çizimde 312 px olur
OLCEK = 312 / BOY
def kes_yesil(ad, enaz=3000):
    """Yeşil olan her piksel zemindir (parçalarda yeşil yok); küçük kopuk lekeler atılır. Parçalar ayrı ayrı döner."""
    im = Image.open(KL + ad).convert('RGB'); w, h = im.size; d = im.tobytes()
    a = bytearray(0 if d[i + 1] - max(d[i], d[i + 2]) > 14 else 1 for i in range(0, len(d), 3)); gor = bytearray(a); parca = []
    for b in range(w * h):
        if not gor[b]: continue
        q = [b]; gor[b] = 0; k = 0
        while k < len(q):
            i = q[k]; k += 1; x = i % w
            for j in ((i - 1) if x else -1, (i + 1) if x < w - 1 else -1, i - w, i + w):
                if 0 <= j < w * h and gor[j]: gor[j] = 0; q.append(j)
        if len(q) >= enaz: parca.append(q)
    son = []
    for q in sorted(parca, key=len, reverse=True):
        m = bytearray(w * h)
        for i in q: m[i] = 255
        o = im.convert('RGBA'); o.putalpha(Image.frombytes('L', (w, h), bytes(m))); son.append(o)
    return son
def lum(c): return .3 * c[0] + .59 * c[1] + .11 * c[2]
def indir(o, k=OLCEK, gri=None):
    q = o.convert('RGBa').resize((round(o.width * k), round(o.height * k)), Image.BOX).convert('RGBA')
    q.putalpha(o.getchannel('A').resize(q.size, Image.BOX).point(lambda v: 255 if v > 127 else 0))
    if gri:                      # gri A: yalnız renk tonu, parlaklık aynı kalır
        p = q.load()
        for y in range(q.height):
            for x in range(q.width):
                c = p[x, y]
                if c[3]: p[x, y] = gri(c, x, y)
    return q
def bindir(hedef, parca, kaynak, yer, olcek=1.0, aci=0.0):
    """Parçayı tam çözünürlükte ölçekler, döndürür ve `kaynak` noktasını `yer` noktasına oturtur."""
    t = math.radians(aci); c, s = math.cos(t) / olcek, math.sin(t) / olcek
    X, Y = yer; a, b = kaynak    # çıktı -> kaynak
    return parca.convert('RGBa').transform(hedef, Image.AFFINE, (c, -s, a - c * X + s * Y, s, c, b - s * X - c * Y), Image.BICUBIC).convert('RGBA')
