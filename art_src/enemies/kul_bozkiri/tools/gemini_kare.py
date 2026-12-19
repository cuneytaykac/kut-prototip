"""Gemini duruşları -> ortak ölçek ve ayak çizgisi, pikselleştirme yöntemleri, soğuk renk, miğfer denemesi. Figür yeniden çizilmez."""
from concurrent.futures import ProcessPoolExecutor
from PIL import Image, ImageChops, ImageDraw
from gemini_kes import *
from kormos_parca import lum
OLC = 312 / 1661                              # boştada kubbe tepesinden ayağa 1661 px -> çizimde 312 px
TUVAL, AYAK, ARKA = (520, 440), 356, 330      # çizim px; ayak çizgisi y, arka ayağın x'i
# ad: (kaynakta çapa x, kaynakta zemin y, çapanın tuvalde x'i, ek ölçek)
YER = {'01_bosta': (1446, 1949, 330, 1), '04_hazirlik': (1446, 1949, 330, 1), '05_isabet': (1762, 1949, 330, 1), '06_toparlanma': (1562, 1949, 330, 1),
       '07_darbe': (1128, 1944, 330, 1), '08_sersem': (1457, 1949, 330, 1), '09_cokus': (1230, 1870, 270, 1), '10_yerde': (1100, 1330, 270, 1.10)}
def kucult(T, ad, yontem):
    X, Y, hx, ek = YER[ad]; k = OLC * ek
    geri = (1 / k, 0, X - hx / k, 0, 1 / k, Y - AYAK / k)
    if yontem == 'yakin': q = T.transform(TUVAL, Image.AFFINE, geri, Image.NEAREST)
    else: 
        q = T.transform((TUVAL[0] * 4, TUVAL[1] * 4), Image.AFFINE, (geri[0] / 4, 0, geri[2], 0, geri[4] / 4, geri[5]), Image.BILINEAR).resize(TUVAL, Image.BOX)
    a = q.getchannel('a').point(lambda v: 255 if v > 127 else 0); q = q.convert('RGBA'); q.putalpha(a)
    return lekeler(q, 40)
def turkuaz(c): return c[2] - c[0] > 45 and c[1] - c[0] > 40
def soguk(im):
    """Kahve -> soğuk gri (renk payının beşte biri kalır), ten ve boynuz -> kül. Turkuaz göz ve parlaklık aynı."""
    im = im.copy(); p = im.load()
    for y in range(im.height):
        for x in range(im.width):
            c = p[x, y]
            if not c[3] or turkuaz(c): continue
            L = lum(c); s = c[0] - c[2]
            if s > 2: h = (.985, 1, .99) if L > 105 else (.95, 1, 1.07); n = [L * h[i] * .82 + c[i] * .18 for i in range(3)]
            else: n = c[:3]
            p[x, y] = tuple(int(min(255, max(0, v))) for v in n) + (c[3],)
    return im
def kontrast(im, g=1.18, o=58):
    r, gg, b, a = im.split(); f = lambda v: int(max(0, min(255, (v - o) * g + o))); return Image.merge('RGBA', [c.point(f) for c in (r, gg, b)] + [a])
def palet(ims, n):
    """Bütün kareler için TEK palet; kareler arasında renk titremesin."""
    v = [c[:3] for im in ims for c in im.get_flattened_data() if c[3] and not turkuaz(c)]
    w = 1024; s = Image.new('RGB', (w, len(v) // w)); s.putdata(v[:w * (len(v) // w)]); return s.quantize(n, Image.MEDIANCUT, kmeans=3)
def paletle(im, P):
    q = im.convert('RGB').quantize(palette=P, dither=Image.NONE).convert('RGBA'); q.putalpha(im.getchannel('A')); p, o = q.load(), im.load()
    for y in range(im.height):
        for x in range(im.width):
            c = o[x, y]
            if c[3] and turkuaz(c): p[x, y] = tuple(min(255, v // 32 * 32 + 16) for v in c[:3]) + (255,)
    return q
def sayi(im): return len({c[:3] for c in im.get_flattened_data() if c[3]})
def fark(im):
    """Yan yana dolu piksellerin ortalama parlaklık farkı: ayrıntı sıklığı."""
    p = im.load(); t = n = 0
    for y in range(im.height):
        for x in range(1, im.width):
            if p[x, y][3] and p[x - 1, y][3]: t += abs(lum(p[x, y]) - lum(p[x - 1, y])); n += 1
    return t / n
def migfer(T):
    """YALNIZ boşta: boynuz ve tuğ silinir; sağ boynuzun dibi kubbenin kendi tonlarıyla kapatılır."""
    V = lambda l: [(740 + x * 7 / 6, 90 + (y - 20) * 7 / 6) for x, y in l]; w, h = T.size; im = T.convert('RGBA'); 
    def m(l): q = Image.new('L', (w, h)); ImageDraw.Draw(q).polygon(V(l), fill=255); return q
    kub = m([(213, 188), (262, 188), (300, 218), (322, 247), (336, 280), (342, 302), (128, 302), (131, 280), (142, 250), (165, 218), (200, 193)])
    tas = m([(227, 141), (246, 141), (248, 165), (264, 190), (208, 190), (224, 165)])
    ust = m([(0, 0), (600, 0), (600, 345), (352, 345), (350, 297), (124, 297), (60, 297), (0, 297)])
    sil = ImageChops.subtract(ust, ImageChops.lighter(kub, tas)); a = im.getchannel('A'); a.paste(0, (0, 0), sil); 
    yama = [m([(264, 224), (300, 222), (300, 214), (345, 250), (345, 290), (300, 292), (272, 284), (262, 262)]), m([(125, 230), (147, 230), (150, 240), (141, 270), (136, 290), (125, 290)])]
    r = Image.new('RGBA', (w, h), (58, 66, 74, 255)); R = ImageDraw.Draw(r)
    R.polygon(V([(296, 200), (360, 200), (360, 310), (306, 310)]), fill=(47, 54, 61, 255)); R.polygon(V([(318, 200), (360, 200), (360, 310), (326, 310)]), fill=(36, 42, 48, 255))
    for y in yama: im.paste(r, (0, 0), ImageChops.multiply(y, kub))
    cz = Image.new('L', (w, h)); d = ImageDraw.Draw(cz)
    d.line(V([(262, 190), (300, 219), (321, 248), (335, 280), (340, 300)]), fill=255, width=11); d.line(V([(166, 220), (143, 251), (132, 281), (130, 298)]), fill=255, width=11)
    im.paste((14, 16, 20, 255), (0, 0), cz); a.paste(255, (0, 0), cz); im.putalpha(a); return im.convert('RGBa')
def is_(ad):
    T = anahtar(ad)
    if ad == '07_darbe': T = T.transpose(Image.FLIP_LEFT_RIGHT)      # bu duruş öteki yöne bakıyor: aynalandı
    o = {'yakin': kucult(T, ad, 'yakin'), 'alan': kucult(T, ad, 'alan')}
    if ad == '01_bosta': o['migfer'] = kucult(migfer(T), ad, 'alan')
    return o
def hepsi():
    with ProcessPoolExecutor(4) as e: H = dict(zip(YER, e.map(is_, YER)))
    S = {a: kontrast(soguk(H[a]['alan'])) for a in H}; P = palet(S.values(), 56)
    return H, S, {a: paletle(S[a], P) for a in S}, paletle(kontrast(soguk(H['01_bosta']['migfer'])), P)
if __name__ == '__main__':
    import sys
    H, S, C, M = hepsi(); cir = Image.open(K + '../../character/player_demirci/hedef_294.png').convert('RGBA')
    for a, im in C.items(): im.save(G + f'kormos_g_{a}.png')
    print('cirak', sayi(cir), round(fark(cir), 1))
    for ad, im in (('yakin', H['01_bosta']['yakin']), ('alan', H['01_bosta']['alan']), ('alan+soguk', S['01_bosta']), ('palet40', C['01_bosta'])): print(ad, sayi(im), round(fark(im), 1))
    print({a: im.getbbox() for a, im in C.items()})
    s = Image.new('RGB', (520 * 4, 400 * 3 + 10), (205, 210, 211)); d = ImageDraw.Draw(s)
    for i, (a, im) in enumerate(C.items()): s.paste(im, (i % 4 * 520, i // 4 * 400), im); d.line((i % 4 * 520, i // 4 * 400 + AYAK, i % 4 * 520 + 460, i // 4 * 400 + AYAK), fill=(170, 60, 60))
    s.paste(M, (0, 800), M); s.paste(H['01_bosta']['yakin'], (520, 800), H['01_bosta']['yakin']); s.paste(H['01_bosta']['alan'], (940, 800), H['01_bosta']['alan']); s.paste(cir, (1500, 800), cir); s.save(sys.argv[1] + '/kare.png')
