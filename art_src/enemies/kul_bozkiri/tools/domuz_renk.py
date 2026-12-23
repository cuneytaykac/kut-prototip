"""Kül Domuzu: renkleri oyunun soğuk gri ve kara demirine çeker (yalnız ton; çizgi ve biçim değişmez).
Kullanım: python domuz_renk.py v1 v1b     sonra: karşılaştırma sayfası domuz_sayfa.sayfa()"""
import colorsys
import sys
from PIL import Image
import domuz_sayfa as D


def ton(r, g, b):
    h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
    d = h * 360
    if 170 < d < 260 and s > .22:          # yüz demiri: Körmös'ün miğferindeki mavimsi kara demir
        s, v = s * .42, v * .74
        h = 215 / 360
    elif (d < 60 or d > 310) and s > .08:  # pembe yara, burun, kemik: soğuk soluk tene ve griye yakın kemiğe
        s *= .3 if d < 25 or d > 310 else .55
        if d < 25 or d > 310:
            v *= .9
    return tuple(round(c * 255) for c in colorsys.hsv_to_rgb(h, s, v))


if __name__ == '__main__':
    a, b = sys.argv[1:3]
    K = f'{D.KB}/domuz/domuz_'
    m = Image.open(f'{K}{a}.png').convert('RGBA')
    m.putdata([ton(*p[:3]) + (255,) if p[3] else (0, 0, 0, 0) for p in m.get_flattened_data()])
    m.save(f'{K}{b}.png')
    D.sayfa(m, f'{K}{b}_karsilastirma.png', 'Kül Domuzu: Körmös ve çırakla yan yana')
