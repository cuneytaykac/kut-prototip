"""Domuz yürümesi: video döngünün 24/30'unu verdi (0-24; sonra çöküyor). Kalan parça kredisiz kapanır: onaylı duruşun katmanlarında
yakın bacaklar, 24. karedeki yerlerinden ilk karedeki yerlerine kayar; kuyruk 24. kareden gelir. Çıktı: domuz/yurume_kare/NN.png"""
import math
import os
from PIL import Image
import domuz_sayfa as D
from domuz_video_kare import C, H, K, W, YER

KATMAN = ('uzak_bacak', 'kuyruk', 'govde', 'yele', 'diken', 'tasma', 'bas', 'demir', 'dis')
ARA = 4                                       # eklenen kare
ON, ARKA = 34, 22                             # yakın ön ve arka ayağın 24. karede ne kadar önde olduğu (kaynak px)


def yumusak(a, b, v):
    t = min(1, max(0, (v - a) / (b - a)))
    return t * t * (3 - 2 * t)


def ara(pay, kuyruklu, ilk):
    """pay 1: 24. kare gibi, 0: ilk kare"""
    b = Image.new('RGBA', (W, H))
    for i, ad in enumerate(KATMAN):
        m = Image.open(f'{K}katman/{i:02d}_{ad}.png').convert('RGBA')
        if ad not in ('tasma', 'kuyruk'):          # renk videonun ilk karesinden: keskinlik komşu karelerle aynı olsun
            v = ilk.crop((YER[0], YER[1], YER[0] + m.width, YER[1] + m.height))
            d, u, gor = m.load(), v.load(), Image.open(f'{K}domuz_v2.png').convert('RGBA').load()
            for y in range(m.height):
                for x in range(m.width):
                    if d[x, y][3] and d[x, y] == gor[x, y] and u[x, y][3]:
                        d[x, y] = u[x, y]
        if ad == 'kuyruk':
            for x in range(W):                 # kuyruk: son video karesinin sağrıdan arkası
                for y in range(H):
                    c = kuyruklu.getpixel((x, y))
                    if c[3] and x > YER[0] + 338 and YER[1] + 80 < y < YER[1] + 175:
                        b.putpixel((x, y), c)
            continue
        if ad == 'govde':
            n, p, q = Image.new('RGBA', m.size), m.load(), None
            q = n.load()
            for y in range(m.height):
                t = yumusak(168, 262, y) * pay
                for x in range(m.width):
                    # bacağın üstünde kayma sıfır; ayağa indikçe artar, karna doğru söner
                    X = x + t * ON * (1 - yumusak(232, 262, x)) if x < 262 else x + t * ARKA * yumusak(262, 300, x)
                    X = round(X)
                    if 0 <= X < m.width and p[X, y][3]:
                        q[x, y] = p[X, y]
            m = n
        b.alpha_composite(m, YER)
    return b


if __name__ == '__main__':
    os.makedirs(K + 'yurume_kare', exist_ok=True)
    son = Image.open(f'{C}/024.png').convert('RGBA')
    F = [Image.open(f'{C}/{n:03d}.png').convert('RGBA') for n in range(2, 25, 2)]
    ilk = Image.open(f'{C}/000.png').convert('RGBA')
    F += [ara(1 - (i + 1) / (ARA + 1), son, ilk) for i in range(ARA)]
    s = Image.new('RGB', (4 * W, (len(F) + 3) // 4 * 300), D.ZEMIN)
    for i, f in enumerate(F):
        f.save(f'{K}yurume_kare/{i:02d}.png')
        s.paste(f, (i % 4 * W, i // 4 * 300 - 62), f)
    s.save(K + 'domuz_yurume_kareler.png')
    print(len(F), s.size)
