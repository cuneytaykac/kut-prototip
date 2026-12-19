"""Kuşağı v6 lacivertine getirir (yürüyüş v4, geçiş v2, vuruş). Kuşağın yeri ham video karesindeki maviden bulunur; yalnız renk değişir, biçim ve ışık-gölge kalır.
Yürüyüş ve geçişte girdi yedek_duzeltme_oncesi/, çıktı asıl klasör. Vuruşta girdi ve çıktı vurus_kare/: önce kormos_vurus_v1.py çalışmalı. maske | yaz"""
import os, sys
from multiprocessing import Pool
from PIL import Image, ImageFilter
import kormos_yurume_kare as K
AN = 'kormos/anim/'; YE = AN + 'yedek_duzeltme_oncesi/'
VID = [5, 8, 11, 12, 18, 30, 45, 46, 48, 56, 72, 76, 80, 86]
ISLER = [('yurume_kare_v4', f'{n:03d}', n) for n in range(50, 74)] + [('gecis_kare_v2', f'{n:03d}', n) for n in range(74, 89, 2)] + [('vurus_kare', f'{i:02d}', n) for i, n in enumerate(VID)]
def kutu(d, i):
    """Kalça çevresi: mavi yalnız burada aranır."""
    if d == 'vurus_kare': return [(285, 425, 415, 530)] * 6 + [(290, 440, 425, 545)] * 5 + [(285, 440, 425, 545), (280, 425, 420, 530), (285, 420, 415, 520)]
    return None
def ham(d, n, w, h):
    v = d == 'vurus_kare'; im = Image.open(f"{AN}{'kormos_vurus_v1_frames' if v else 'kormos_yurume_v1_frames'}/{n:03d}.png").convert('RGB')
    if v: o = Image.new('RGB', (w, h)); o.paste(im, (1, 1)); return o
    S = im.width / 1152 * 2; return im.transform((w, h), Image.AFFINE, (S, 0, 18 * S, 0, S, 109 * S), Image.BICUBIC)
def maske(a):
    d, ad, n = a; o = Image.open(f'{YE}{d}/{ad}.png').convert('RGBA'); w, h = o.size; r = ham(d, n, w, h).filter(ImageFilter.GaussianBlur(.8)); p, q = o.load(), r.load()
    k = kutu(d, 0)[int(ad)] if d == 'vurus_kare' else (170, 165, 345, 290); m = bytearray(w * h)
    for y in range(k[1], k[3]):
        for x in range(k[0], k[2]):
            R, G, B = q[x, y]; s = sum(p[x, y][:3])
            if p[x, y][3] and s < 330 and B - R >= ESIK[d][0] and B - G >= ESIK[d][1]: m[x + y * w] = 1
    M = Image.frombytes('L', (w, h), bytes(255 * v for v in m)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3))
    ob = [g for g in K.parcalar(bytearray(1 if v else 0 for v in M.get_flattened_data()), w, h) if len(g) >= 40]; t = bytearray(w * h)
    if ob and ad != '11':                                         # kelepçe, uyluk ve omuzdaki küçük mavi lekeler kuşak değil
        X = [c % w for c in ob[0]]; Y = [c // w for c in ob[0]]; x0, x1, y0, y1 = min(X), max(X), min(Y), max(Y)
        ob = [g for g in ob if len(g) >= 200 or x0 <= sum(c % w for c in g) / len(g) <= x1 + 4 and y0 - 22 <= sum(c // w for c in g) / len(g) <= y0 + .4 * (y1 - y0)]
    for g in ob:
        for c in g: t[c] = 255
    if d == 'vurus_kare' and ad in UST:                           # kuşağın üst bandı videoda soluk mavi: eşik yalnız orada düşük
        (ax, ay), (bx, by), kal, e = UST[ad]
        for x in range(ax, bx + 1):
            y0 = round(ay + (by - ay) * (x - ax) / (bx - ax))
            for y in range(y0, y0 + kal):
                if p[x, y][3] and sum(p[x, y][:3]) < 246 and q[x, y][2] - q[x, y][0] >= e: t[x + y * w] = 255
    return Image.frombytes('L', (w, h), bytes(t)), [len(g) for g in ob]
UST = {'00': ((316, 438), (383, 438), 16, 0), '02': ((318, 434), (388, 433), 15, -99), '03': ((318, 434), (389, 432), 15, -99), '04': ((319, 431), (387, 431), 15, -99), '05': ((319, 431), (388, 430), 15, -99), '12': ((312, 452), (364, 450), 13, 0), '13': ((326, 444), (383, 441), 13, 0)}     # sol uç, sağ uç, kalınlık, en az mavi
ESIK = {'vurus_kare': (10, 6), 'yurume_kare_v4': (10, 6), 'gecis_kare_v2': (10, 6)}
def rampa():
    v = Image.open('kormos/kormos_v6_birlesik.png').convert('RGBA'); B = {}; L = []
    for x in range(225, 325):
        for y in range(175, 255):
            c = v.getpixel((x, y))
            if c[3] and c[2] - c[0] >= 14 and sum(c[:3]) < 400: B.setdefault(sum(c[:3]) // 30, []).append(c[:3]); L.append(sum(c[:3]) / 3)
    R = [(0, (0, 0, 0)), (14, (12, 14, 18))] + [(sum(map(sum, q)) / len(q) / 3, tuple(sum(c[i] for c in q) / len(q) for i in range(3))) for k, q in sorted(B.items()) if len(q) > 15]
    return R, sorted(L)
def renk(R, l):
    for (a, p), (b, q) in zip(R, R[1:]):
        if l <= b: f = (l - a) / (b - a); return tuple(round(u + (v - u) * f) for u, v in zip(p, q)) + (255,)
    return tuple(round(v * l / R[-1][0]) for v in R[-1][1]) + (255,)
def girdi(d, ad): return Image.open(f"{AN if d == 'vurus_kare' else YE}{d}/{ad}.png").convert('RGBA')
ACIK = 82                                                       # bundan açık piksel kuşak değil: aradan görünen ten ya da parıltı
def yaz(a):
    (d, ad, n), kaz, R = a; o = girdi(d, ad); M = maske((d, ad, n))[0].load(); p = o.load(); s = 0
    for y in range(o.height):
        for x in range(o.width):
            if M[x, y] and p[x, y][3] and sum(p[x, y][:3]) <= 3 * ACIK: p[x, y] = renk(R, sum(p[x, y][:3]) / 3 * kaz); s += 1
    o.save(f'{AN}{d}/{ad}.png'); return d, ad, s
def isik(a):
    d, ad, n = a; o = girdi(d, ad).load(); M = maske(a)[0]; w = M.width; return [sum(o[i % w, i // w][:3]) / 3 for i, v in enumerate(M.get_flattened_data()) if v and o[i % w, i // w][3]]
if __name__ == '__main__' and 'yaz' in sys.argv:
    R, L = rampa(); ort = lambda l: sum(l) / len(l)
    with Pool(6) as po:
                KZ = {'yurume_kare_v4': 1.12, 'gecis_kare_v2': 1.12, 'vurus_kare': 1.36}; print('v6 ışığı %.1f' % ort(L), {k: round(v, 2) for k, v in KZ.items()}); [print(*r, end=' | ') for r in po.map(yaz, [(q, KZ[q[0]], R) for q in ISLER])]
if __name__ == '__main__' and 'maske' in sys.argv:
    from PIL import ImageDraw
    L = [ISLER[i] for i in (0, 5, 10, 16, 22, 25, 28, 31)] + ISLER[32:]; s = Image.new('RGB', (8 * 300, 3 * 2 * 240), (200, 210, 208))
    with Pool(6) as po: R = po.map(maske, L)
    for i, ((d, ad, n), (M, b)) in enumerate(zip(L, R)):
        o = Image.open(f'{YE}{d}/{ad}.png').convert('RGBA'); k = kutu(d, 0)[int(ad)] if d == 'vurus_kare' else (185, 165, 335, 285); print(d, ad, b); x, y = i % 8 * 300, i // 8 * 480
        z = Image.new('RGB', o.size, (200, 210, 208)); z.paste(o, (0, 0), o); z.paste((255, 0, 200), (0, 0), M.point(lambda v: v // 2)); s.paste(ham(d, n, *o.size).crop(k).resize((300, 240)), (x, y)); s.paste(z.crop(k).resize((300, 240)), (x, y + 240))
    s.save('C:/Users/User/AppData/Local/Temp/claude/s/970872726185/scratchpad/mk.png')
