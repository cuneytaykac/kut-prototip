"""Demir yüzün katmanı (kredisiz): her klip karesi için
 domuz/klip_demir/<klip>/NN.png  yalnız demirin pikselleri (kızarma ve kırılma için)
 domuz/klip_ciplak/<klip>/NN.png aynı kare, demiri kırılmış: yerinde domuzun kendi gri derisi
Demir mavimsi gridir, deri nötr gri: renk farkından ve göz çukurunun yerinden bulunur."""
import json
import os
import sys
from PIL import Image, ImageDraw
from domuz_video_kare import K

KIR = (0, 9, -4, 12, 3, -7, 6, 14, -2, 8, 1, 11, -5, 7, 2)   # kırığın dişleri
SAP = (1.2, -.9, 1.5, -1.3, .8, 1.4, -1.1)
KIRISIK = ((-30, 6, -.35, 13), (-33, 14, -.3, 14), (-36, 22, -.25, 13), (-24, -22, .5, 11), (-17, -29, .55, 9), (10, 15, .35, 13))   # burun kökü, alın, göz altı


def deri():
    """Domuzun kendi sırt derisinden parça; ayna gibi tekrarlanır, bütün karelerde aynı yerdedir"""
    q = Image.open(K + 'klip/bosta/00.png').convert('RGBA').crop((380, 200, 416, 244)).convert('RGB')
    w, h = q.size
    p = q.load()
    ay = lambda i, m: i % (2 * m) if i % (2 * m) < m else 2 * m - 1 - i % (2 * m)
    return [[p[ay(x, w), ay(y, h)] for x in range(120)] for y in range(120)]


DERI = deri()
R = (44, 46)                                        # demir yüzün yarı eni ve boyu


def goz(p, w, h, onceki):
    """Göz çukuru: yüz bölgesindeki kapalı koyu leke; öncekine en yakın olan"""
    gor, L = set(), []
    for y in range(80, h - 20):
        for x in range(60, 250):
            if (x, y) in gor or p[x, y][3] < 255 or sum(p[x, y][:3]) >= 40:
                continue
            k, S = [], [(x, y)]
            gor.add((x, y))
            while S:
                a, b = S.pop()
                k.append((a, b))
                for c in ((a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)):
                    if c not in gor and 0 <= c[0] < w and 0 <= c[1] < h and p[c][3] == 255 and sum(p[c][:3]) < 40:
                        gor.add(c)
                        S.append(c)
            en, boy = max(a for a, _ in k) - min(a for a, _ in k), max(b for _, b in k) - min(b for _, b in k)
            if len(k) < 100 or en > 45 or boy > 40:
                continue
            m = (sum(a for a, _ in k) // len(k), sum(b for _, b in k) // len(k))
            mavi = sum(1 for yy in range(max(0, m[1] - 40), min(h, m[1] + 24)) for xx in range(m[0] - 34, m[0] + 24) if p[xx, yy][3] and p[xx, yy][2] - p[xx, yy][0] >= 7)
            L.append((mavi, m))
    return max(L)[1] if L else onceki


def ayir(im):
    im = im.convert('RGBA')
    p = im.load()
    gx, gy = goz(p, im.width, im.height, None)
    d = Image.new('RGBA', im.size, (0, 0, 0, 0))
    q, n = d.load(), im.copy()
    r = n.load()
    ic = lambda x, y: ((x - gx + 10) / R[0]) ** 2 + ((y - gy + 8) / R[1]) ** 2
    M = set()
    for y in range(max(0, gy - 60), min(im.height, gy + 50)):
        for x in range(max(0, gx - 60), min(im.width, gx + 44)):
            c = p[x, y]
            if c[3] and c[2] - c[0] >= 7 and sum(c[:3]) > 60 and ic(x, y) < 1:
                q[x, y] = c
                M.add((x, y))
    # kapama: perçin ve ek yerleri de demirdir; göz çukuru ve dişler değildir
    kom = [(a, b) for a in range(-2, 3) for b in range(-2, 3)]
    G = {(x + a, y + b) for x, y in M for a, b in kom}
    D = {(x, y) for x, y in G if all((x + a, y + b) in G for a, b in kom)}
    D = {(x, y) for x, y in D if 0 <= x < im.width and 0 <= y < im.height and p[x, y][3] and sum(p[x, y][:3]) < 560 and abs(x - gx) + abs(y - gy) > 13}
    kirik = lambda x, y: (y - gy) - (-30 + (x - gx) * .35 + KIR[(x - gx + 60) // 7 % len(KIR)] + ((x - gx) % 7 - 3) * SAP[(x - gx + 60) // 7 % len(SAP)])
    arka = {(x, y) for x in range(im.width) for y in range(max(0, gy - 70), min(im.height, gy + 60)) if p[x, y][3] == 0}
    for x, y in D:
        k = kirik(x, y)
        if k < 0:
            continue
        u, v = x - gx, y - gy
        if k < 2 or any((x + a, y + b) in arka for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            r[x, y] = (18, 18, 21, 255)               # kırığın kenarı ve başın dış çizgisi
            continue
        t = DERI[(v + 60) % len(DERI)][(u + 60) % len(DERI[0])]
        g = .92 - .0022 * (v + 40)                    # alın aydınlık, yanağa doğru koyulaşır
        if k < 6:
            g *= .72                                  # demirin gölgesi
        e = ((u / 1.35) ** 2 + (v * (1.25 if v < 0 else .9)) ** 2) ** .5 + ((u // 3 * 5 + v // 2 * 7) % 9 - 4) * .75   # düzensiz kenar
        if e < 17:
            g *= .62 if e < 11 else .8 if e < 14 else .92             # göz çukurunun kenarı
        if u > 20:
            g *= .88
        if any((x + a, y + b) in arka for a in range(-3, 4) for b in range(-3, 4)):
            g *= .74                                  # dış çizgiye yakın yuvarlanma
        for bx, by, e1, boy in KIRISIK:
            w = u - bx
            if 0 <= w < boy and abs(v - (by + w * e1 + (w % 7 < 2))) < 1:
                g *= .55
        r[x, y] = tuple(int(max(20, min(200, (c * .5 + sum(t) / 6) * g)) // 6 * 6) for c in t) + (255,)
    for x, y in M - D:                                # göz çukurunun kıyısında kalan demir
        if kirik(x, y) >= 0:
            r[x, y] = (50, 50, 52, 255) if (x // 2 + y // 2) % 3 else (66, 66, 67, 255)
    return d, n, (gx, gy)


if __name__ == '__main__':
    B = json.load(open(K + 'klip.json', encoding='utf-8'))['klip'] if os.path.exists(K + 'klip.json') else None
    B = B or json.load(open(K + 'klip/klip.json', encoding='utf-8'))['klip']
    say, G = {}, []
    for ad, b in B.items():
        for i in range(b['kare']):
            im = Image.open(f'{K}klip/{ad}/{i:02d}.png').convert('RGBA')
            d, n, g = ayir(im)
            for kl, r in (('klip_demir', d), ('klip_ciplak', n)):
                os.makedirs(f'{K}{kl}/{ad}', exist_ok=True)
                r.save(f'{K}{kl}/{ad}/{i:02d}.png')
            say[f'{ad}{i}'] = (sum(1 for v in d.getchannel('A').tobytes() if v), g)
            G.append((f'{ad} {i}', d, n, g))
    print(say)
    C, W = 12, 200
    s = Image.new('RGB', (C * W, -(-len(G) // C) * 220), (60, 66, 84))
    dr = ImageDraw.Draw(s)
    for n, (ad, d, c, g) in enumerate(G):
        kut = (g[0] - 80, g[1] - 80, g[0] + 60, g[1] + 60)
        x, y = n % C * W, n // C * 220
        a, b = c.crop(kut), Image.new('RGBA', (140, 140), (255, 60, 20, 255))
        s.paste(a, (x, y + 14), a)
        s.paste(b, (x + 62, y + 80), d.crop(kut).getchannel('A'))
        dr.text((x + 2, y + 2), ad, fill=(255, 255, 0))
    s.save(sys.argv[1])
