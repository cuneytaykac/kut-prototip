"""Kül Domuzu: ham üretim -> yeşil kesme -> çizim boyu (384 px uzun), Körmös ve çırakla karşılaştırma sayfası.
Kullanım: python domuz_sayfa.py v1     (okur: ../domuz/domuz_v1_ham.png)
Parça boyanmaz; yalnız yeşil sızıntısı alınır. Oyunda çizimin yarı boyu görünür (Körmös ve çırakla aynı)."""
import os
import sys
from PIL import Image, ImageDraw, ImageFont

KB = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
UZUN = 384
ZEMIN, KOYU, YAZI = (205, 211, 210), (62, 65, 72), (28, 30, 34)


def yesil(r, g, b):
    return g > 90 and g - max(r, b) > 45


def kes(im):
    """Yeşil zemin saydam olur; en büyük bağlı parça kalır."""
    w, h = im.size
    p = im.load()
    dolu = bytearray(w * h)
    for y in range(h):
        for x in range(w):
            dolu[y * w + x] = not yesil(*p[x, y][:3])
    en, gor = [], bytearray(w * h)
    for s in range(0, w * h, 7):
        if not dolu[s] or gor[s]:
            continue
        yig, par = [s], []
        gor[s] = 1
        while yig:
            i = yig.pop()
            par.append(i)
            x = i % w
            for j in (i - 1 if x else -1, i + 1 if x < w - 1 else -1, i - w, i + w):
                if 0 <= j < w * h and dolu[j] and not gor[j]:
                    gor[j] = 1
                    yig.append(j)
        if len(par) > len(en):
            en = par
    o = Image.new('RGBA', im.size)
    q = o.load()
    for i in en:
        x, y = i % w, i // w
        q[x, y] = p[x, y][:3] + (255,)
    return o.crop(o.getbbox())


def kucult(o):
    """Her hücrenin ortası okunur: kenar yumuşaması karışmaz."""
    k = o.width / UZUN
    H = round(o.height / k)
    s = Image.new('RGBA', (UZUN, H))
    p, q = o.load(), s.load()
    for y in range(H):
        for x in range(UZUN):
            c = [p[X, Y] for X in range(int((x + .25) * k), min(o.width, int((x + .75) * k) + 1))
                 for Y in range(int((y + .25) * k), min(o.height, int((y + .75) * k) + 1))]
            d = [v for v in c if v[3]]
            if len(d) * 2 > len(c):
                r, g, b = (sorted(v[i] for v in d)[len(d) // 2] for i in range(3))
                q[x, y] = (r, min(g, max(r, b) + 3), b, 255)
    return s.crop(s.getbbox()), k


def yaz(d, xy, m, boy):
    d.text(xy, m, font=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf', boy), fill=YAZI)


def koy(s, im, x, taban):
    s.paste(im, (x, taban - im.height), im)


def sayfa(dz, yol, baslik):
    kr = Image.open(f'{KB}/kormos/kormos_v6_birlesik.png').convert('RGBA')
    cr = Image.open(f'{KB}/../../character/player_demirci/hedef_294.png').convert('RGBA')
    kr, cr = kr.crop(kr.getbbox()), cr.crop(cr.getbbox())
    F = [(dz, 'Kül Domuzu'), (kr, 'Körmös'), (cr, 'Çırak')]
    W = 80 + sum(i.width * 2 for i, _ in F) + 120
    s = Image.new('RGB', (W, 1560), (238, 240, 240))
    d = ImageDraw.Draw(s)
    yaz(d, (40, 14), baslik, 40)
    d.rectangle((0, 130, W, 850), fill=ZEMIN)
    d.rectangle((0, 850, W, 862), fill=KOYU)
    x = 40
    for im, t in F:
        yaz(d, (x, 80), t, 32)
        koy(s, im.resize((im.width * 2, im.height * 2), 0), x, 850)
        x += im.width * 2 + 60
    yaz(d, (40, 890), 'Oyundaki boy', 32)
    P = (W - 100) // 2
    for j, (gok, yer) in enumerate(((ZEMIN, KOYU), ((41, 46, 61), (107, 110, 115)))):
        x0 = 40 + j * (P + 20)
        d.rectangle((x0, 950, x0 + P, 1500), fill=gok)
        d.rectangle((x0, 1440, x0 + P, 1500), fill=yer)
        X = x0 + 60
        for im, _ in F:
            q = im.resize((im.width // 2, im.height // 2), Image.BOX)
            koy(s, q, X, 1440)
            X += q.width + 60
    s.save(yol)
    print(s.size)


if __name__ == '__main__':
    ad = sys.argv[1]
    K = f'{KB}/domuz/domuz_{ad}'
    ham = kes(Image.open(K + '_ham.png').convert('RGB'))
    dz, k = kucult(ham)
    dz.save(K + '.png')
    print('ham kutu', ham.size, 'hücre', round(k, 2), 'çizim', dz.size)
    sayfa(dz, K + '_karsilastirma.png', 'Kül Domuzu, ilk resim: Körmös ve çırakla yan yana')
