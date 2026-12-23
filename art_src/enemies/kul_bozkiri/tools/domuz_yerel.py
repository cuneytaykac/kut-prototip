"""Kül Domuzu: kredisiz hareketler (boşta, soluklanma, darbe, sersemleme). Onaylı duruş TEK PARÇA eğilir: bütün katmanlar aynı
yumuşak kaymayı alır; ayaklar yerinden oynamaz (uzak bacaklar başın payını almaz, yoksa ayak sürüklenir). Çıktı: domuz/<ad>_katman/<katman>/NN.png, klip.json, GIF."""
import glob
import json
import math
import os
from PIL import Image, ImageDraw
import domuz_sayfa as D

K = f'{D.KB}/domuz/'
PAY = (24, 40)                                             # tuvalde sol ve üst boşluk
TUV = (432, 312)
KOK = (PAY[0] + 190, PAY[1] + 271)                         # ayak tabanı


def yumusak(a, b, v):
    t = min(1, max(0, (v - a) / (b - a)))
    return t * t * (3 - 2 * t)


def kay(x, y, d, bacak=False):
    """Duruşun (x, y) noktasının kayması. d: cok (gövde iner), one (öne artı), bas (baş iner), don (baş döner, burnu aşağı artı)"""
    ust = 1 - yumusak(150, 262, y)                         # ayakta 0, gövdede 1
    b = 0 if bacak else 1 - yumusak(95, 165, x)                            # başta 1, omuzda 0
    ust = ust + (1 - ust) * b * (1 - yumusak(116, 150, x))  # baş ve zincir yere yakın da olsa bütün gider
    a = d.get('don', 0) * b
    dx, dy = x - 128, y - 150
    rx, ry = dx * math.cos(a) + dy * math.sin(a), -dx * math.sin(a) + dy * math.cos(a)
    sis = d.get('sis', 0) * math.sin(math.pi * yumusak(120, 340, x)) * (1 - yumusak(40, 205, y))   # nefes: sırt kabarır
    return -d.get('one', 0) * ust + rx - dx, d.get('cok', 0) * ust + d.get('bas', 0) * b + ry - dy - sis


def eg(katlar, d):
    """Ters çevirme: her hedef piksel için kaynağı iki adımda bulur; en yakın piksel okunur, renk karışmaz."""
    son = {ad: Image.new('RGBA', TUV) for ad in katlar}
    px = {ad: im.load() for ad, im in katlar.items()}
    py = {ad: im.load() for ad, im in son.items()}
    for bacak in (True, False):
        grup = [ad for ad in katlar if (ad == 'uzak_bacak') == bacak]
        for Y in range(TUV[1]):
            for X in range(TUV[0]):
                hx, hy = X - PAY[0], Y - PAY[1]
                x, y = hx, hy
                for _ in range(6):
                    a, b = kay(x, y, d, bacak)
                    x, y = hx - a, hy - b
                x, y = round(x), round(y)
                if 0 <= x < 384 and 0 <= y < 271:
                    for ad in grup:
                        c = px[ad][x, y]
                        if c[3]:
                            py[ad][X, Y] = c
    return son


s = lambda i, n, f=0: math.sin(math.tau * (i / n - f))
KLIP = {
    # nefes: gövde iner, baş bir kare geriden gelir
    'bosta': ([dict(cok=2 * (.5 - .5 * math.cos(math.tau * i / 8)), bas=2 * (.5 - .5 * math.cos(math.tau * (i - 1) / 8)), sis=2 * (.5 + .5 * math.cos(math.tau * i / 8))) for i in range(8)], [225] * 8, True),
    # soluklanma: baş düşük, sırt derin kalkar; oyundaki nefes 480 ms
    'soluk': ([dict(cok=7 - 2 * s(i, 6), bas=7 + 3 * s(i, 6, .12), don=.05 + .03 * s(i, 6, .12), sis=5 + 5 * s(i, 6)) for i in range(6)], [80] * 6, True),
    'darbe': ([dict(one=-9, cok=2, bas=-6, don=-.12), dict(one=-12, cok=5, bas=-3, don=-.08), dict(one=-7, cok=4, bas=2, don=0), dict(one=-2, cok=2, bas=1)], [60, 80, 80, 80], False),
    # parry sonrası: çökmüş, kafa sallanır
    'sersem': ([dict(cok=11 + 2 * s(i, 8, .1), one=6 * s(i, 8), bas=1 + 3 * s(i, 8, .25), don=.02 + .09 * s(i, 8, .15), sis=2 * s(i, 8, .5)) for i in range(8)], [87] * 8, True),
}

def gif(klip, yol):
    """Dört hareket oyun hızında yan yana; darbeden sonra boşta durur."""
    AD = {'bosta': 'Boşta', 'soluk': 'Soluklanma', 'darbe': 'Darbe', 'sersem': 'Sersemleme (parry sonrası)'}
    W, H = TUV[0] + 10, TUV[1] + 50
    film = []
    for t in range(0, 3600, 40):
        f = Image.new('RGB', (W * 2, H * 2), (238, 240, 240))
        d = ImageDraw.Draw(f)
        for n, (ad, yazi) in enumerate(AD.items()):
            x, y = n % 2 * W, n // 2 * H
            kare, sure = klip[ad]
            u = t % (1200 if ad == 'darbe' else sum(sure))
            im = klip['bosta'][0][0]
            for k, ms in zip(kare, sure):
                if 0 <= u < ms:
                    im = k
                u -= ms
            D.yaz(d, (x + 12, y + 4), yazi, 24)
            d.rectangle((x, y + 40, x + TUV[0], y + 40 + KOK[1]), fill=D.ZEMIN)
            d.rectangle((x, y + 40 + KOK[1] - 4, x + TUV[0], y + H - 8), fill=D.KOYU)
            f.paste(im, (x, y + 40), im)
        film.append(f)
    pal = film[10].quantize(128, dither=0)
    film = [f.quantize(palette=pal, dither=0) for f in film]
    film[0].save(yol, save_all=True, append_images=film[1:], duration=40, loop=0)


if __name__ == '__main__':
    katlar = {os.path.basename(f)[3:-4]: Image.open(f).convert('RGBA') for f in sorted(glob.glob(K + 'katman/*.png'))}
    hepsi = {}
    for ad, (dur, sure, dongu) in KLIP.items():
        kare = []
        for i, d in enumerate(dur):
            son = eg(katlar, d)
            b = Image.new('RGBA', TUV)
            for k, im in son.items():
                yol = f'{K}{ad}_katman/{k}'
                os.makedirs(yol, exist_ok=True)
                im.save(f'{yol}/{i:02d}.png')
                b.alpha_composite(im)
            kare.append(b)
            assert son['bas'].getbbox()[3] < KOK[1], (ad, i, 'burun yere batıyor')
        json.dump({'ad': ad, 'kare': len(kare), 'sure_ms': sure, 'dongu': dongu, 'kok': KOK, 'katman': list(katlar)}, open(f'{K}{ad}_katman/klip.json', 'w'), indent=1)
        sayfa = Image.new('RGB', (TUV[0] * 4, TUV[1] * ((len(kare) + 3) // 4)), D.ZEMIN)
        for i, b in enumerate(kare):
            sayfa.paste(b, (i % 4 * TUV[0], i // 4 * TUV[1]), b)
        sayfa.save(f'{K}domuz_{ad}_kareler.png')
        hepsi[ad] = (kare, sure)
        print(ad, len(kare), sum(sure), 'ms', 'ayak tabanı', {b.getbbox()[3] for b in kare})
    gif(hepsi, K + 'domuz_yerel.gif')
