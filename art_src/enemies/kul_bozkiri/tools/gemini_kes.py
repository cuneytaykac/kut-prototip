"""Kullanıcının Gemini duruşları: yeşil zemin temizliği ve saçak giderme. Figür yeniden çizilmez. Yalnız Pillow."""
import os, shutil
from PIL import Image, ImageChops
from kes import K
G = K + 'kormos/gemini/'
AD = {'01_bosta': 'Gemini_Generated_Image.jpeg', '04_hazirlik': 'Gemini_Generated_Image (6).jpeg', '05_isabet': 'Gemini_Generated_Image (5).jpeg',
      '06_toparlanma': 'Gemini_Generated_Image (4).jpeg', '07_darbe': 'Gemini_Generated_Image (3).jpeg', '08_sersem': 'Gemini_Generated_Image (2).jpeg',
      '09_cokus': 'Gemini_Generated_Image (1).jpeg', '10_yerde': 'kormos_10_yerde.png.jpeg'}
def kopyala():
    for a, f in AD.items():
        h = G + f'kormos_g_{a}.jpg'
        if not os.path.exists(h): shutil.copyfile(G + f, h)
def anahtar(ad):
    """Ön çarpımlı (RGBa) tam boy figür: yeşil payı saydamlığa çevrilir, kenardaki yeşil yansıma alınır."""
    r, g, b = Image.open(G + f'kormos_g_{ad}.jpg').convert('RGB').split()
    m = ImageChops.lighter(r, b); fark = ImageChops.subtract(g, m)
    a = fark.point(lambda v: 255 if v < 24 else (0 if v > 205 else int(255 * (205 - v) / 181)))
    g = ImageChops.darker(g, m); zem = a.point(lambda v: int((255 - v) * 16 / 255))
    return Image.merge('RGBa', [ImageChops.darker(ImageChops.subtract(c, zem), a) for c in (r, g, b)] + [a])
def lekeler(im, enaz):
    """Kopuk küçük lekeleri (toz, zemin çatlağı, JPEG izi) siler; alanı enaz pikselden büyük parçalar kalır."""
    w, h = im.size; A = im.getchannel('A'); a = bytearray(A.tobytes()); gor = bytearray(1 if v else 0 for v in a)
    for s in range(w * h):
        if not gor[s]: continue
        q = [s]; gor[s] = 0; k = 0
        while k < len(q):
            i = q[k]; k += 1; x = i % w
            for j in (i - 1 if x else -1, i + 1 if x < w - 1 else -1, i - w, i + w, i - w - 1 if x else -1, i - w + 1 if x < w - 1 else -1, i + w - 1 if x else -1, i + w + 1 if x < w - 1 else -1):
                if 0 <= j < w * h and gor[j]: gor[j] = 0; q.append(j)
        if len(q) < enaz:
            for i in q: a[i] = 0
    im = im.copy(); im.putalpha(Image.frombytes('L', (w, h), bytes(a))); return im
if __name__ == '__main__':
    import sys
    from PIL import ImageDraw
    kopyala(); S = sys.argv[1]
    T = {a: anahtar(a) for a in AD}; print({a: im.getchannel('a').point(lambda v: 255 if v > 127 else 0).getbbox() for a, im in T.items()})
    def izgara(kutular, ad, z):
        s = Image.new('RGB', (2400, 1240), (205, 210, 211)); d = ImageDraw.Draw(s)
        for i, (a, k) in enumerate(kutular.items()):
            q = T[a].crop(k).convert('RGBA'); q = q.resize((600, 600), Image.BOX); x, y = i % 4 * 600, i // 4 * 620; s.paste(q, (x, y + 20), q); e = (k[2] - k[0]) / 600
            d.text((x + 5, y + 2), a, fill=(0, 0, 0))
            for t in range(0, 600, 1):
                X, Y = k[0] + t * e, k[1] + t * e
                if int(X) // 100 != int(X - e) // 100: d.line((x + t, y + 20, x + t, y + 620), fill=(220, 120, 120)); d.text((x + t + 2, y + 22), str(int(X) // 100), fill=(180, 0, 0))
                if int(Y) // 100 != int(Y - e) // 100: d.line((x, y + 20 + t, x + 600, y + 20 + t), fill=(120, 120, 220)); d.text((x + 2, y + 21 + t), str(int(Y) // 100), fill=(0, 0, 180))
        s.save(f'{S}/{ad}.png')
    kare = lambda x, y, n: (x, y, x + n, y + n)
    izgara({'01_bosta': kare(740, 90, 700), '04_hazirlik': kare(760, 90, 700), '05_isabet': kare(720, 110, 700), '06_toparlanma': kare(720, 100, 700), '07_darbe': kare(330, 130, 700), '08_sersem': kare(660, 130, 700), '09_cokus': kare(530, 560, 700), '10_yerde': kare(60, 800, 700)}, 'bas', 1)
    izgara({'01_bosta': kare(100, 380, 900), '04_hazirlik': kare(1100, 50, 900), '05_isabet': kare(100, 1250, 800), '06_toparlanma': kare(120, 1350, 700), '07_darbe': kare(50, 1250, 700), '08_sersem': kare(150, 1350, 700), '09_cokus': kare(80, 1350, 700), '10_yerde': kare(1250, 1200, 800)}, 'balta', 1)
