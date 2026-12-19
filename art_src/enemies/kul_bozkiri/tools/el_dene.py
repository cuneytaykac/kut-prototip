"""kormos/el_govde_vN_ham.png -> el_govde_vN.png (312 px, soğuk, ortak palet). Figür yeniden çizilmez.
Kullanım: python tools/el_dene.py N KUBBE_Y AYAK_Y   (ham resimde kubbe tepesi, sivri uç hariç, ve taban)"""
import sys
from gemini_kare import *
kirp = lambda o: o.crop(o.getbbox())
def ham(n):
    r, g, b = Image.open(K + f'kormos/el_govde_v{n}_ham.png').convert('RGB').split(); m = ImageChops.lighter(r, b); f = ImageChops.subtract(g, m); t = f.getpixel((20, 20))
    a = f.point(lambda v: 255 if v < 24 else (0 if v > t * .85 else int(255 * (t * .85 - v) / (t * .85 - 24)))); g = ImageChops.darker(g, m)
    return Image.merge('RGBa', [ImageChops.darker(c, a) for c in (r, g, b)] + [a])
def isle(n, ust, alt):
    T = ham(n); k = 312 / (alt - ust); q = T.resize((round(T.width * k), round(T.height * k)), Image.BOX)
    a = q.getchannel('a').point(lambda v: 255 if v > 127 else 0); q = q.convert('RGBA'); q.putalpha(a); q = kirp(lekeler(q, 40))
    G8 = [Image.open(K + f'kormos/gemini/kormos_g_{ad}.png').convert('RGBA') for ad in YER]
    o = paletle(kontrast(soguk(q)), palet(G8, 56)); o.save(K + f'kormos/el_govde_v{n}.png'); print(n, o.size, sayi(o), round(fark(o), 1)); return o
if __name__ == '__main__': isle(*map(int, sys.argv[1:4]))
