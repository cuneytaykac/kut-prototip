"""Tek üretim resmini oyunun katmanlarına ayırır.  python araclar/katman_ayir.py <resim.png> <çıktı klasörü> [renk sayısı]

Çıkan katmanlar 2133x1200 (1080p pikseli), hepsinde ufuk 824, dağ 1280: gok, gunes, dag, yarik_isigi, uzak_ova. Doku: 2x2 piksellik kare (0,5 birim).
Dağın yeri ve ufuk referansla aynı sayılır; model kaydırdıysa DAG ve UF değiştirilir. Yalnız Pillow; numpy yok.
"""
import math, os, sys, random
from collections import deque
from PIL import Image

GW, GH, N = 1066, 600, 2                       # ızgara, 1 hücre = 2 ekran pikseli
UF, DAG, BOY = 412, 640, 106                   # ızgarada ufuk, dağın ekseni, dağın boyu
GUN = (DAG + 2, UF - 85, 28)                   # güneş: x, y, yarıçap


def izgara(yol, renk):
    """Ortalama almadan küçültür: her hücre, içinde en çok geçen rengi alır. Kenar bulanmaz."""
    im = Image.open(yol).convert('RGB'); w, h = im.size
    # gök, dağ ve ova ayrı ayrı renk payı alır: dağ küçük, göğün geçişi ince; tek palette ikisi de kaybolur
    kutu = [int(v) for v in ((DAG - 130) / GW * w, (UF - 125) / GH * h, (DAG + 130) / GW * w, UF / GH * h)]; uf = int((UF - 28) / GH * h)
    pal = []
    for parca, n in ((im.crop((0, 0, w, uf)), 90), (im.crop((0, uf, w, h)), renk), (im.crop(kutu), 24)):
        c = parca.quantize(n, method=Image.Quantize.MAXCOVERAGE, kmeans=4, dither=0).getpalette(); pal += [tuple(c[i * 3:i * 3 + 3]) for i in range(min(n, len(c) // 3))]
    P = Image.new('P', (1, 1)); P.putpalette([v for c in pal for v in c] + list(pal[-1]) * (256 - len(pal)))
    b = im.quantize(palette=P, dither=0).tobytes(); X = [round(i * w / GW) for i in range(GW + 1)]; Y = [round(i * h / GH) for i in range(GH + 1)]
    R = [None] * (GW * GH)
    for j in range(GH):
        sat = [b[y * w:(y + 1) * w] for y in range(Y[j], max(Y[j] + 1, Y[j + 1]))]
        for i in range(GW):
            q = b''.join(s[X[i]:X[i + 1]] for s in sat); c = max(set(q), key=q.count) if q.count(q[0]) * 2 <= len(q) else q[0]; R[j * GW + i] = pal[min(c, len(pal) - 1)]
    return R


fark = lambda a, b: math.sqrt(2 * (a[0] - b[0]) ** 2 + 4 * (a[1] - b[1]) ** 2 + 3 * (a[2] - b[2]) ** 2)


def yaz(yol, D):
    im = Image.new('RGBA', (GW, GH)); im.putdata([(0, 0, 0, 0) if not c else c if len(c) == 4 else (*c, 255) for c in D]); os.makedirs(os.path.dirname(yol), exist_ok=True)
    im.resize((GW * N, GH * N), 0).crop((0, 0, 2133 if GW * N >= 2133 else GW * N, GH * N)).resize((2133, 1200), 0).save(yol)


def main():
    R = izgara(sys.argv[1], int(sys.argv[3]) if len(sys.argv) > 3 else 40); cik = sys.argv[2]; al = lambda x, y: R[y * GW + x]
    x0, x1, y0 = DAG - 150, DAG + 150, UF - BOY - 26
    # 1) dağ: göğün o satırdaki iki yanından belirgin KOYU olan ve gövdeye bağlı hücreler
    L = lambda c: .3 * c[0] + .59 * c[1] + .11 * c[2]
    # yandaki alçak tepeler göğü koyu gösterir; o satırlarda gök tepelerin üstünden okunur
    koyu = lambda x, y, e=22: min(L(al(x0, min(y, UF - 28))), L(al(x1, min(y, UF - 28)))) - L(al(x, y)) > e
    dag, k = set(), deque((x, y) for y in range(UF - 40, UF - 8) for x in range(DAG - 60, DAG + 61) if koyu(x, y)); dag.update(k)
    while k:
        x, y = k.popleft()
        for a, b in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if x0 < a < x1 and y0 < b < UF - 2 and (a, b) not in dag and koyu(a, b): dag.add((a, b)); k.append((a, b))
    # etek pusa karışır: son satırlarda eşik düşer, ama gövdeden satır başına en çok 3 hücre yayılır (tepelere taşmasın)
    s0 = [x for x, y in dag if y == UF - 14]; dag = {(x, y) for x, y in dag if y <= UF - 14}
    for y in range(UF - 13, UF):
        n = 3 * (y - UF + 14)
        for a, b in ((min(s0) - n, DAG), (max(s0) + n, DAG)):
            for x in range(a, b, 1 if a < b else -1):
                if koyu(x, y, 10) and any((x + k, y - 1) in dag for k in range(-3, 4)): dag.add((x, y))
    # 2) ova: ufkun üstündeki alçak tepeler dahil. Sütunda, üstteki göğe göre ilk koyulaşan yer
    ust = []
    for x in range(GW):
        g = sorted(L(al(x, y)) for y in range(UF - 40, UF - 26))[7]
        ust.append(next((y for y in range(UF - 26, UF + 2) if g - L(al(x, y)) > 9 and g - L(al(x, y + 1)) > 9 and g - L(al(x, y + 2)) > 9), UF + 2))
    # dağın önündeki etek çizgisi iki yandan bağlanır
    sol, sag = min(x for x, y in dag if y > UF - 14) - 8, max(x for x, y in dag if y > UF - 14) + 8
    for x in range(sol, sag): ust[x] = round(ust[sol - 1] + (ust[sag] - ust[sol - 1]) * (x - sol) / (sag - sol)) + 1
    ust = [sorted(ust[max(0, x - 4):x + 5])[len(ust[max(0, x - 4):x + 5]) // 2] for x in range(GW)]
    ova = [al(x, y) if y >= ust[x] else None for y in range(GH) for x in range(GW)]
    # 3) gök: güneş, ışık ve dağın kapladığı elips aynı satırın iki yanından; ovanın altında kalan yer üstteki satırdan doldurulur
    rnd = random.Random(5); RX, RY = 190, 135; gx, gy, gr = GUN
    renk = list({R[y * GW + x] for y in range(0, UF - 28) for x in range(0, GW, 3) if math.hypot((x - gx) / RX, (y - gy) / RY) > 1})
    yakin = {}
    def bant(c):
        c = tuple(int(v) // 2 * 2 for v in c)
        if c not in yakin: yakin[c] = min(renk, key=lambda q: fark(q, c))
        return yakin[c]
    def ort(x, y): return [sum(al((x + k) % GW, y)[i] for k in range(-14, 15)) / 29 for i in range(3)]
    gok, kay = [], [0.0] * GW
    for y in range(GH):
        yy = min(y, UF - 28); q = 1 - ((yy - gy) / RY) ** 2; en = RX * math.sqrt(q) if q > 0 else 0
        a, b = int(gx - en), int(min(GW - 1, gx + en)); A, B = ort(a, yy), ort(b, yy); u = rnd.uniform(-5, 5)
        for x in range(GW):
            if y > UF - 28: gok.append(gok[(UF - 28) * GW + x]); continue
            if en and a < x < b:
                t = (x - a) / (b - a)
                if x % 9 == y % 9: u = .6 * u + rnd.uniform(-2.2, 2.2)
                gok.append(bant([A[i] + (B[i] - A[i]) * t + u for i in range(3)]))
            else: gok.append(al(x, yy))
    # 4) güneş ve çevresindeki ışık: dağla birlikte kayar ki hep yarığın içinde kalsın. Kenarı saydamlaşır
    gun, isik = [None] * (GW * GH), [None] * (GW * GH)
    for y in range(gy - RY + 1, UF):
        for x in range(gx - RX + 1, gx + RX):
            m = math.hypot((x - gx) / RX, (y - gy) / RY); i = y * GW + x
            if m < 1 and y < ust[x] and L(al(x, y)) > L(gok[i]) + 2 and (x, y) not in dag:
                p = min(1, (1 - m) * 2.2); p = int(p * 5 + ((x & 1) * 2 + (y & 1) * 3) / 6) / 5
                if p > 0: gun[i] = (*R[i], int(min(1, p) * 255))
    # dağın arkasında kalan güneş parçası tamamlanır
    dolu = [gun[y * GW + x][:3] for y in range(gy - gr, gy + gr) for x in range(gx - gr, gx + gr) if gun[y * GW + x] and math.hypot(x - gx, y - gy) < gr - 3]
    ana = max(set(dolu), key=dolu.count)
    for x, y in dag:
        if math.hypot(x - gx, y - gy) < gr: gun[y * GW + x] = ana
    # 5) yarığın ışığı: iki boynuzun arası. Ayrı parça; oyunda sönüp yanar, güneşe karışmaz
    for y in range(UF - 60, UF - 6):
        a = [x for x in range(DAG - 26, DAG + 27) if (x, y) in dag]; s, g = [x for x in a if x < DAG + 1], [x for x in a if x > DAG]
        if s and g:
            for x in range(max(s) + 1, min(g)):
                if y < ust[x]: isik[y * GW + x] = R[y * GW + x]
    dg = [None] * (GW * GH)
    for x, y in dag: dg[y * GW + x] = al(x, y)
    for x in range(x0, x1):                            # eteğin altı uzatılır: katmanlar ayrı kayınca boşluk açılmasın
        s = [y for y in range(UF - 20, UF) if dg[y * GW + x]]
        if s:
            for y in range(max(s) + 1, UF + 6): dg[y * GW + x] = dg[max(s) * GW + x]
    for ad, D in (('gok', gok), ('gunes', gun), ('dag', dg), ('yarik_isigi', isik), ('uzak_ova', ova)): yaz(os.path.join(cik, ad + '.png'), D)
    ys = [y for _, y in dag]; xs = [x for x, _ in dag]
    print(f'dağ {len(dag)} hücre, x {min(xs)}..{max(xs)}, y {min(ys)}..{max(ys)}; yarık ışığı {sum(c is not None for c in isik)}; güneş {sum(c is not None for c in gun)}; ova üstü {min(ust)}..{max(ust)}; renk {len(set(R))}')


main()
