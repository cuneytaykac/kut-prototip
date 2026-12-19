"""v4: E'nin gövdesi aynen, baş sakin. Baş dönmez, gecikmez; düzgün eğri üstünde ikişer piksel (1 ekran pikseli) adımla gider. kare | gif"""
import json, math, os, sys
from multiprocessing import Pool
from PIL import Image, ImageChops, ImageDraw, ImageStat
import kormos_yurume_v3 as V
from kormos_yurume_v3 import AN, H, T, W, YER, Z, duz, say, yarim, font, ZEMIN, KOYU, YAZI
V4 = AN + 'yurume_kare_v4/'; G4 = AN + 'yurume_goz_isik_v4/'; KY, KX = .8, .8      # baş, gövdenin inip çıkmasının %80'i kadar oynar
def egri(v, ks, oran):
    """Ölçülen yolun yalnız ks dalgaları; ortalaması aynı."""
    o = sum(v.values()) / 24; a = {k: [2 / 24 * sum(v[n] * f(2 * math.pi * k * (n - 50) / 24) for n in T) for f in (math.cos, math.sin)] for k in ks}
    return {n: o + oran * sum(a[k][0] * math.cos(2 * math.pi * k * (n - 50) / 24) + a[k][1] * math.sin(2 * math.pi * k * (n - 50) / 24) for k in ks) for n in T}
cift = lambda v: 2 * round(v / 2)
def yollar():
    R, G = ({int(k): v for k, v in json.load(open(AN + 'robot_iz.json'))[a].items()} for a in ('bas', 'gogus'))
    X = duz({n: R[n][1] for n in T}); Y = duz({n: (R[n][2] + G[n][2]) / 2 for n in T}); ex, ey = egri(X, (1,), KX), egri(Y, (2,), KY)
    def en(e, v):
        """Yuvarlama payı: adımların en düzgün dağıldığı, gövdeden en çok 2 px ayrılan yol."""
        A = []
        for i in range(-12, 13):
            q = {n: cift(e[n] + i / 10) for n in T}; s = [q[say(n + 1)] - q[n] for n in T]; f = max(abs(q[n] - round(v[n])) for n in T)
            A.append((max(0, f - 2), sum(abs(s[j] - s[j - 1]) for j in range(24)), abs(i), q))
        return min(A, key=lambda a: a[:3])[3]
    hx, hy = en(ex, X), en(ey, Y); return {n: (round(X[n]), round(Y[n]), hx[n], hy[n]) for n in T}
def bir(a):
    n, dx, dy, hx, hy = a; k = Image.open(f'{AN}yurume_kare_keskin/{n:03d}.png').convert('RGBA'); y = Image.open(f'{AN}yurume_kare/{n:03d}.png').convert('RGBA')
    m = Image.blend(k.convert('RGB'), y.convert('RGB'), .5); m = Image.composite(m, k.convert('RGB'), Image.composite(y.getchannel('A'), Image.new('L', (W, H)), k.getchannel('A'))); m.putalpha(k.getchannel('A'))      # gövde: E ile aynı
    Z.BAS = V.baslik(V.BAS0, hx - dx, hy - dy, 0); o = Z.bas_koy(m, dx, dy); Z.zincir(o, n); o.save(f'{V4}{n:03d}.png'); g = Image.new('RGBA', (W, H)); g.paste(V.GOZ, (Z.KX + hx, Z.KY + hy)); g.save(f'{G4}{n:03d}.png')
def kare():
    [os.makedirs(d, exist_ok=True) for d in (V4, G4)]; P = yollar()
    with Pool(6) as po: po.map(bir, [(n, *P[n]) for n in T])
    J = [{'kare': n, 'bas': [Z.KX + P[n][2], Z.KY + P[n][3]], 'gozler': [[round(x + Z.KX + P[n][2], 1), round(y + Z.KY + P[n][3], 1)] for x, y in ((243.7, 93.0), (257.5, 91.5))]} for n in T]
    json.dump({'tuval': [W, H], 'zemin_y': YER, 'tur_birim': 30.5, 'sure_payi': 'esit', 'not': 'bas: v6 başının kayması, açı yok; gozler: uzak, yakın', 'kareler': J}, open(AN + 'yurume_v4.json', 'w'), indent=1)
def olc():
    P = yollar(); E = {q['kare']: (*q['bas'], q['aci']) for q in json.load(open(AN + 'yurume_v3.json'))['kareler']}; F = {n: (Z.KX + P[n][2], Z.KY + P[n][3], 0) for n in T}
    for ad, Q, kl in (('E ', E, V.V3), ('v4', F, V4)):
        d = [(Q[say(n + 1)][0] - Q[n][0], Q[say(n + 1)][1] - Q[n][1], Q[say(n + 1)][2] - Q[n][2]) for n in T]; iv = [(d[i][0] - d[i - 1][0], d[i][1] - d[i - 1][1]) for i in range(24)]
        kut = (238, 44, 290, 117); c = lambda n: Image.open(f'{kl}{n:03d}.png').convert('RGB').crop((kut[0] + Q[n][0], kut[1] + Q[n][1], kut[2] + Q[n][0], kut[3] + Q[n][1])); m = Z.BAS0 if 0 else V.BAS0.crop(kut).getchannel('A')
        fr = sum(sum(ImageStat.Stat(ImageChops.difference(c(n), c(say(n + 1))), m).mean) / 3 for n in T) / 24
        print(ad, 'yatay', [q[0] for q in d], '\n   dikey', [q[1] for q in d], '\n   ort. yer değişimi %.2f px, en çok %.1f, adım değişmesi ort. %.2f, dönme %.1f..%.1f°, baş içi fark %.2f' % (sum(math.hypot(a, b) for a, b, _ in d) / 24, max(math.hypot(a, b) for a, b, _ in d), sum(math.hypot(*q) for q in iv) / 24, min(q[2] for q in Q.values()), max(q[2] for q in Q.values()), fr))
    fk = 0
    for n in T:
        a, b = (Image.open(f'{k}{n:03d}.png').convert('RGBA') for k in (V.V3, V4)); bb = ImageChops.difference(a, b).getbbox(); fk = max(fk, bb[3] if bb else 0)
    print('E ile v4 farkının en alt satırı', fk, '| baş-gövde ayrışması', [(P[n][2] - P[n][0], P[n][3] - P[n][1]) for n in T])
def gif():
    L = [('E (önceki)', V.yukle('yurume_kare_v3', T), V.V3), ('v4 (baş sakin)', V.yukle('yurume_kare_v4', T), V4)]; cir = [yarim(Image.open(f'{V.Rb.CD}{n:02d}.png').convert('RGBA')) for n in range(52)]; tb = max(r.getbbox()[3] for r in cir)
    w, h, yk = 1240, 222, 360; F = []
    for k in range(136):
        t = k / 50; s = Image.new('RGB', (w, h * 3), ZEMIN); d = ImageDraw.Draw(s); i = int(t * 45 / 30.5 * 24) % 24
        for j, (ad, K, _) in enumerate(L):
            g = h * j + 206; d.rectangle((0, g, 820, h * j + h), fill=KOYU); [d.line((x, g, x, g + 6), fill=(150, 155, 160), width=2) for x in range(0, 820, 64)]
            s.paste(K[i], (round(585 - t * 180), g - YER // 2), K[i]); d.text((10, h * j + 6), ad, font=font(22, True), fill=YAZI)
            X = 828 + j * 206; q = K[i].crop((92, 16, 160, 86)).resize((204, 210), 0); d.rectangle((X, 40, X + 204, 250), fill=(186, 194, 194)); s.paste(q, (X, 40), q); d.text((X + 4, 8), ('E: baş', 'v4: baş')[j], font=font(22, True), fill=YAZI)
        g = h * 2 + 206; d.rectangle((0, g, 820, h * 3), fill=KOYU); q = int(t * 1000 / (48 * 68 / 130)) % 52; s.paste(cir[q], (round(t * 520 % 980) - 160, g - tb), cir[q]); d.text((10, h * 2 + 6), 'Çırak', font=font(22, True), fill=YAZI); d.rectangle((820, 250, w, h * 3), fill=ZEMIN)
        F.append(s)
    P = F[60].quantize(160, method=0, dither=0); F = [x.quantize(palette=P, dither=0) for x in F]; F[0].save(AN + 'kormos_yurume_v4.gif', save_all=True, append_images=F[1:], duration=20, loop=0, disposal=1)
if __name__ == '__main__': [f() for a, f in (('kare', kare), ('olc', olc), ('gif', gif)) if a in sys.argv]
