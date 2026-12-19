"""Balta vuruşu: 14 kare, v6 başı, göz ışığı, süreler. Önce kormos_vurus_kare.py kare ... çalışır.
Tuval 640x640; v6 duruşu (76, 246) kaymayla oturur, zemin 617, gövde ortası x=346. Bütün kareler tek sabit yerde. Çıktı: vurus_kare/NN.png, vurus_goz_isik/NN.png, vurus.json"""
import json, math, os, statistics
from PIL import Image, ImageDraw, ImageFilter
import kormos_yurume_kare as K
AN = 'kormos/anim/'; G = AN + 'vurus_kare_bassiz/'; D = AN + 'vurus_kare/'; E = AN + 'vurus_goz_isik/'; N = 640; OX, OY = 76, 246; ORTA, YER = 346, 617
BAS = Image.open('kormos/kormos_v6_bas.png').convert('RGBA'); GOZ = Image.open('kormos/kormos_v6_goz_isik.png').convert('RGBA')
# video karesi, süre ms, başın v6'ya göre kayması (ölçülen, çift piksele yuvarlı; dönme yok)
SEC = [(5, 90, (4, -2)), (8, 90, (10, -4)), (11, 90, (16, -4)), (12, 90, (20, -6)), (18, 90, (28, -8)), (30, 150, (32, -8)), (45, 50, (-78, 84)), (46, 50, (-78, 84)), (48, 100, (-78, 84)), (56, 350, (-78, 84)), (72, 150, (-74, 80)), (76, 67, (-54, 60)), (80, 67, (-30, 28)), (86, 66, (-8, 4))]
# başın önünden geçen kollar (video karesinde, tuval kayması öncesi): buraya baş çizilmez
ONDE = {12: [[(290, 334), (331, 336), (336, 347), (341, 350), (352, 351), (359, 357), (366, 353), (373, 352), (384, 355), (400, 356), (400, 385), (290, 385)]],
        18: [[(330, 260), (405, 260), (405, 365), (378, 365), (374, 345), (371, 318), (370, 297), (358, 295), (349, 303), (345, 306), (330, 300)]],
        30: [[(300, 260), (380, 260), (379, 291), (362, 292), (352, 300), (348, 305), (300, 305)], [(395, 296), (420, 296), (420, 366), (389, 366), (392, 318)]]}
KOY = (14, 16, 20, 255); GOLGE = (70, 76, 82, 255); KURK = [(262, 350), (380, 350), (380, 408), (330, 400), (312, 412), (296, 440), (262, 440)]
def kaydir(im, x, y): o = Image.new('RGBA', (N, N)); o.paste(im, (x, y)); return o
# inişte baltanın yolu (tuval koordinatı, videonun 30, 42, 43, 44. karelerinden gözle ölçüldü, ±5 px): agiz = kesen kenar, baslik = sapın bittiği yer
IZ = {'basla_ms': 570, 'bitis_ms': 600, 'agiz': [[555, 315], [458, 180], [292, 150], [200, 200], [86, 310], [40, 423], [40, 572], [76, 628]], 'baslik': [[519, 346], [470, 238], [342, 175], [76, 564]]}
AGIZ = {}; BM = (123, 492); KES = 521                                # 80. karenin baltası: dönme merkezi ve yarım ayın başladığı satır
def isi(im, kut): p = im.load(); return {(x, y): (sum(p[x, y][:3]) / 3 if p[x, y][3] else -60) for x in range(kut[0], kut[2]) for y in range(kut[1], kut[3])}
def agiz(n, o):
    """Toprağın yediği ağız: aynı videonun 80. karesindeki temiz yarım ay, baltanın gövdesine göre hizalanıp döndürülerek konur."""
    kay = kaydir(Image.open(G + '080.png').convert('RGBA'), 1, 1); A = isi(kay, (70, 486, 178, 534)); B = isi(o, (0, 480, 240, 640)); P = [(x, y, a) for (x, y), a in A.items() if (x + y) % 3 == 0 and (a > -60 or (x + y) % 2)]
    def puan(dx, dy, ac, P):
        c, s = math.cos(math.radians(ac)), math.sin(math.radians(ac)); d = sorted(abs(a - B.get((round((x - BM[0]) * c + (y - BM[1]) * s + BM[0] + dx), round(-(x - BM[0]) * s + (y - BM[1]) * c + BM[1] + dy)), -60)) for x, y, a in P); m = d[:int(len(d) * .8)]; return sum(m) / len(m)
    x0 = min(x for (x, y), a in B.items() if a > -60) - 71; en = min((puan(x0 + ex, ey, ac, P[::9]), x0 + ex, ey, ac) for ac in range(0, 19, 3) for ex in range(-8, 13, 2) for ey in range(50, 100, 2))
    en = min((puan(en[1] + ex, en[2] + ey, en[3] + ac, P[::2]), en[1] + ex, en[2] + ey, en[3] + ac) for ac in range(-6, 7) if 10 <= en[3] + ac <= 13 for ex in range(-2, 3) for ey in range(-2, 3)); _, dx, dy, ac = en; AGIZ[n] = (dx, dy, ac, round(en[0], 1))
    al = kay.copy(); q = al.load()
    for _ in range(5):                                            # ağzın altındaki koyu saçak soyulur, sonra tek piksel kontur çekilir
        for c in [(x, y) for x in range(60, 185) for y in range(KES - 8, 560) if q[x, y][3] and sum(q[x, y][:3]) < 390 and not (q[x, y + 1][3] and (q[x - 1, y][3] or x > 123) and (q[x + 1, y][3] or x < 123))]: q[c] = (0, 0, 0, 0)
    al.paste((0, 0, 0, 0), (0, 0, N, KES)); al.paste((0, 0, 0, 0), (185, 0, N, N)); d = al.convert('RGBa').rotate(ac, Image.BICUBIC, center=BM, translate=(dx, dy)).convert('RGBA'); d.putalpha(d.getchannel('A').point(lambda v: 255 if v > 127 else 0))
    bolge = Image.new('L', (N, N)); bolge.paste(255, (50, KES, 185, 580)); bolge = bolge.rotate(ac, Image.NEAREST, center=BM, translate=(dx, dy)); o.paste((0, 0, 0, 0), (0, 0), bolge); o.alpha_composite(d); p, b = o.load(), bolge.load()
    for x, y in [(x, y) for x in range(1, 200) for y in range(540, N - 1) if b[x, y] and not p[x, y][3] and any(p[x + i, y + j][3] and sum(p[x + i, y + j][:3]) > 60 for i, j in ((1, 0), (-1, 0), (0, -1)))]: p[x, y] = KOY
def yap(i):
    n, ms, (ex, ey) = SEC[i]; o = kaydir(Image.open(f'{G}{n:03d}.png').convert('RGBA'), 1, 1)
    if n == 45:                                                   # dik kalkan kürk: bir sonraki karenin kürkü ve sırtı
        y46 = kaydir(Image.open(f'{G}046.png').convert('RGBA'), 1, 1); m = Image.new('L', (N, N)); ImageDraw.Draw(m).polygon(KURK, fill=255); o.paste(y46, (0, 0), m)
    on = Image.new('L', (N, N))
    for q in ONDE.get(n, []): ImageDraw.Draw(on).polygon([(x + 1, y + 1) for x, y in q], fill=255)
    b = kaydir(BAS, OX + ex, OY + ey); g = kaydir(GOZ, OX + ex, OY + ey); a = b.getchannel('A'); gen = a.filter(ImageFilter.MaxFilter(13 if 45 <= n < 80 else 7)); p = o.load(); bp, gp, op = a.load(), gen.load(), on.load()
    bos = {(x, y) for x in range(N) for y in range(N) if gp[x, y] and not bp[x, y] and not op[x, y]}; ic = {(x, y) for x in range(N) for y in range(N) if bp[x, y] and not op[x, y]}; kal = set(bos)
    while kal:                                                    # videonun başından taşan ince şerit: dışındaki en yakın pikselle (ya da boşlukla) dolar
        ad = []
        for x, y in kal:
            c = [p[x + i_, y + j] for i_ in (-1, 0, 1) for j in (-1, 0, 1) if (x + i_, y + j) not in kal and (x + i_, y + j) not in ic]
            if not c: continue
            d = sorted((q for q in c if q[3]), key=sum); ad.append(((x, y), (0, 0, 0, 0) if len(d) * 2 <= len(c) else d[len(d) // 2]))
        if not ad: break
        for q, c in ad: p[q] = c; kal.discard(q)
    b.putalpha(Image.composite(Image.new('L', (N, N)), a, on)); g.putalpha(Image.composite(Image.new('L', (N, N)), g.getchannel('A'), on)); o.alpha_composite(b); p = o.load()
    for x, y in bos:                                              # açılan dış kenara ince koyu kontur
        if p[x, y][3] and sum(p[x, y][:3]) > 150 and any(not p[x + i_, y + j][3] for i_, j in ((1, 0), (-1, 0), (0, -1))): p[x, y] = KOY
    if 45 <= n < 80:
        kop = {q: p[q] for q in bos}                              # boyun: dolgudaki çapraz izler gider
        for x, y in bos:
            c = kop[x, y]
            if not c[3]: continue
            Y = y - OY - ey; X = x - OX - ex
            if Y >= 108 and X >= 252 and sum(c[:3]) > 165: p[x, y] = GOLGE
            elif sum(c[:3]) > 60:
                k = [kop[q] for q in ((x + a_, y + b_) for a_ in range(-3, 4) for b_ in range(-3, 4)) if q in kop and kop[q][3]]; p[x, y] = tuple(int(statistics.median(v[z] for v in k)) for z in range(3)) + (255,)
        agiz(n, o); p = o.load()
    for s in K.parcalar(bytearray(1 if t[3] else 0 for t in o.get_flattened_data()), N, N)[1:]:
        for q in s: p[q % N, q // N] = (0, 0, 0, 0)
    o.save(f'{D}{i:02d}.png'); g.save(f'{E}{i:02d}.png'); bb = o.getbbox(); ka = [x for x in range(N) for y in (0,) if o.crop((x, 0, x + 1, N)).getbbox()]
    print(i, n, bb, 'erişim %.1f birim' % ((ORTA - bb[0]) / 8)); return {'kare': i, 'video': n, 'sure_ms': ms, 'bas_kayma': [ex, ey], 'gozler': [[x + OX + ex, y + OY + ey] for x, y in ((243.7, 93.0), (257.5, 91.5))], 'goz_isigi': i <= 7, 'erisim_birim': round((ORTA - bb[0]) / 8, 1)}
if __name__ == '__main__':
    [os.makedirs(d, exist_ok=True) for d in (D, E)]; J = [yap(i) for i in range(14)]
    json.dump({'tuval': [N, N], 'v6_kayma': [OX, OY], 'zemin_y': YER, 'govde_orta_x': ORTA, 'isabet_karesi': 6, 'balta_izi': IZ, 'kareler': J}, open(AN + 'vurus.json', 'w', encoding='utf-8'), indent=1, ensure_ascii=False); print(AGIZ)
