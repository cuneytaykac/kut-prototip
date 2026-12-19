"""Figürleri çizim ölçeğine indirir; v1/v2 için temel yerel renk düzeltmesi. Parça taşınmaz, çizilmez."""
from PIL import Image, ImageFont
from kes import kes, FIG, K
BOY = {'v1': 1085, 'v2': 1001}   # resimdeki çırağın boyu; çizimde 294 px olur

def hazir(ad):
    r, kutu = FIG[ad][:2]; o = kes(ad); p = o.load()
    for y in range(o.height):
        for x in range(o.width):
            R, G, B, a = p[x, y]
            if not a: continue
            if r == 'v1' and ad != 'cirak_v1' and min(R, G, B) > 195 and B >= R: p[x, y] = (0, 0, 0, 0)       # kaburga arasından görünen gök
            if ad == 'kormos_v2' and x + kutu[0] > 1188 and 945 < y + kutu[1] < 1015: p[x, y] = (0, 0, 0, 0)  # arkadaki ocak
    k = 294 / BOY[r]
    a = o.getchannel('A'); rgb = o.convert('RGBa').resize((round(o.width * k), round(o.height * k)), Image.BOX).convert('RGBA')
    a = a.resize(rgb.size, Image.BOX).point(lambda v: 255 if v > 127 else 0); rgb.putalpha(a)
    return rgb

def lum(c): return .3 * c[0] + .59 * c[1] + .11 * c[2]
def gri(c, kaz=1.0, ek=0):
    L = max(0, min(255, lum(c) * kaz + ek)); return (int(L * .985), int(L), int(min(255, L * 1.03)))
def rampa(c, a, b):
    t = min(1, lum(c) / 215); return tuple(int(a[i] * (1 - t) + b[i] * t) for i in range(3))
def yer(ad, X, Y):
    """Tam resimdeki noktayı çizim ölçeğine çevirir."""
    r, kutu = FIG[ad][:2]; k = 294 / BOY[r]; return (X - kutu[0]) * k, (Y - kutu[1]) * k

def duzelt(ad, im):
    im = im.copy(); p = im.load(); r = ad[-2:]; k = 294 / BOY[r]
    def icinde(x, y, kt):
        a, b = yer(ad, kt[0], kt[1]); c, d = yer(ad, kt[2], kt[3]); return a <= x <= c and b <= y <= d
    for y in range(im.height):
        for x in range(im.width):
            R, G, B, a = p[x, y]
            if not a: continue
            c = (R, G, B); sicak = R - B
            if ad == 'kormos_v2':
                gx, gy = yer(ad, 1039, 585); u = ((x - gx) ** 2 + (y - gy) ** 2) ** .5 / k
                if u < 125 and B - R > 8 and lum(c) > 120 or u < 60:
                    if u < 11: n = (159, 180, 184)
                    elif u < 22: n = (104, 120, 126)
                    elif u < 34: n = (62, 69, 76)
                    elif u < 62: n = (42, 45, 52)
                    else: n = gri(c, .0, 108 + (lum(c) - 150) * .22)
                elif B > 60 and B - R > 6: n = gri(c, 1.12, 8)
                else: n = gri(c)
            elif ad == 'domuz_v2':
                dis = icinde(x, y, (1375, 1105, 1520, 1245)) or icinde(x, y, (1508, 1170, 1650, 1300))
                goz = icinde(x, y, (1630, 1085, 1690, 1145))
                if goz and lum(c) > 60: n = (96, 104, 108) if lum(c) > 150 else gri(c)
                elif dis and sicak > 6: n = rampa(c, (12, 13, 17), (84, 90, 100))
                elif sicak > 6 and lum(c) > 70: n = rampa(c, (60, 58, 54), (214, 209, 196))
                elif B > 60 and B - R > 6: n = gri(c, 1.12, 8)
                else: n = gri(c)
            elif ad == 'kormos_v1':
                n = gri(c, 1.04)
            else:   # domuz_v1
                dis = icinde(x, y, (1400, 720, 1680, 890)) and sicak > 14 and lum(c) > 60
                goz = icinde(x, y, (1500, 860, 1640, 930))
                if goz and lum(c) > 45 and B >= R: n = (96, 104, 108) if lum(c) > 130 else gri(c, .6)
                elif dis: n = rampa(c, (12, 13, 17), (84, 90, 100))
                elif B - R > 8 and lum(c) < 110: n = gri(c, .72)
                else: n = gri(c, 1.04)
            p[x, y] = n + (a,)
    return im

def font(b, kalin=False): return ImageFont.truetype('C:/Windows/Fonts/' + ('segoeuib.ttf' if kalin else 'segoeui.ttf'), b)
ZEMIN, KOYU, YAZI = (205, 210, 211), (63, 65, 72), (30, 32, 36)
def ayak(im):   # en alttaki dolu satır
    return im.getchannel('A').getbbox()[3]
def koy(s, im, x, taban): s.paste(im, (x, taban - ayak(im)), im)
