"""Basan ayağın yerdeki kaymasını ölçer (yeni koşunun kabul aracı). Kredisiz.

Her karede yere değen ayağı bulur, bir sonraki karede aynı tabanı arar: ayağın x'i kareden kareye böyle izlenir (resimden, tahminsiz).
Sonra oyunu oynatır: gövde 130 birim/sn ile saniyede 60 kez ilerler (fizik), ekran 180 Hz çizer; basan ayağın DÜNYADAKİ yerini her ekran karesinde yazar.
Ölçü: 294 kaynak piksel = çırağın boyu; 8 kaynak piksel = 1 birim = 4 ekran pikseli (1080p).
python -B tools/demirci_kosu3_kayma.py <ortak not klasörü> [manken kare klasörü] [yeni: oyun boyuna çevrilmiş yeni koşu, demirci_kosu3_al; ayak tablosunu not klasörüne yazar]
"""
import glob, os, sys
from PIL import Image, ImageChops, ImageStat

HIZ, BIRIM, EKRAN = 130.0, 8.0, 4.0                 # birim/sn; kaynak piksel/birim; ekran pikseli/birim
SERIT, DEGER, PENCERE = 16, 2, 18                   # taban şeridi, "yere değiyor" payı, aramanın yarı genişliği (kaynak piksel)


def oyun_kareleri(NOT, ad="run"):
    """Oyunun bugünkü kareleri: (resim, kök x, taban y), süreler, reference_speed 68"""
    sys.path[:0] = [NOT + "/geri_bildirim"]
    from cirak import klip, katman, res
    k = klip(ad); x, y, w, h = k["sinir"]; F = []
    for i in range(len(k["ms"])):
        t = Image.new("RGBA", (w, h)); n = k["hucre"][i]
        for kat in k["sira"][k["kare_sira"][i]]:
            q = katman(kat, ad)
            if q is None: continue
            yol, sut, (cx, cy, cw, ch) = q; r = res(yol); u, v = n % sut * cw, n // sut * ch; t.alpha_composite(r.crop((u, v, u + cw, v + ch)), (cx - x, cy - y))
        F.append(t)
    return F, -x, -y, k["ms"]


def video_kareleri(klasor, boy, yer, kok, kareler):
    """Yeşil zeminli video ya da manken kareleri → 294 boyda RGBA. Yeşili baskın her piksel zemindir (iki yeşil ton da gider). boy, yer, kok: videodaki piksel ölçüleri"""
    F = []; s = 294 / boy
    for i in kareler:
        ad = f"{klasor}/{i:02d}.png"; im = Image.open(ad if os.path.exists(ad) else f"{klasor}/{i:03d}.png").convert("RGB"); r, g, b = im.split(); m = ImageChops.subtract(g, ImageChops.lighter(r, b)).point(lambda v: 0 if v > 24 else 255)
        im = im.convert("RGBA"); im.putalpha(m); F.append(im.resize((round(im.width * s), round(im.height * s)), Image.BOX))
    return F, round(kok * s), round(yer * s)


def tabanlar(f, taban):
    """Şeritteki ayaklar: (sol, sağ, en alt satır; 0 = yer, eksi = havada)"""
    a = f.getchannel("A").crop((0, taban - SERIT, f.width, taban + 4)).point(lambda v: 255 if v > 127 else 0); p = a.load(); k = []; x = 0
    alt = [max((y for y in range(a.height) if p[x, y]), default=-1) for x in range(a.width)]
    while x < a.width:
        if alt[x] >= 0:
            x0 = x
            while x < a.width and any(alt[q] >= 0 for q in range(x, min(a.width, x + 5))): x += 1
            if x - x0 > 8: k.append((x0, x, max(alt[x0:x]) - SERIT + 1))
        x += 1
    return k


def kay(f, g, taban, k, bek):
    """Aynı ayağın iki karedeki yeri. f'deki ayağı yere değdiği nokta çevresinde döndürüp g'ye oturtur; döner: o noktanın yatay kayması (kaynak piksel, yarım adım) ve kalan fark.
    Dönme ayrı arandığı için burnun üstünde yuvarlanan ayak kayma sayılmaz. bek: tam yerde duran ayağın kayması; arama onun iki yanında PENCERE kadar"""
    p = f.load(); alt = max(y for x in range(k[0], k[1]) for y in range(taban - SERIT, min(f.height, taban + 5)) if p[x, y][3] > 127); X = [x for x in range(k[0], k[1]) if any(p[x, y][3] > 127 for y in range(alt - 1, alt + 1))]; c = (X[0] + X[-1]) // 2
    Y, G = 24, 46                                   # ayağın boyu ve yarı eni: baldır karışmasın
    al = lambda im, x, y, kat: im.crop((x - G, y - Y, x + G, y + 6)).resize((2 * G * kat, (Y + 6) * kat), Image.BILINEAR if kat > 1 else Image.BOX)
    fon = Image.new("RGBA", g.size, (255, 0, 255, 255)); fon.alpha_composite(g); fon = fon.convert("RGB")
    a = f.copy(); m = a.getchannel("A").point(lambda v: 255 if v > 127 else 0); q = m.load()
    for x in list(range(0, k[0] - 2)) + list(range(k[1] + 2, f.width)):       # öteki ayak karışmasın
        for y in range(max(0, taban - 40), f.height): q[x, y] = 0
    en = (1e9, 0, 0, 0)

    def dene(kat, A, D, Z):
        nonlocal en
        P, N = al(a.convert("RGB"), c, alt, kat), al(m, c, alt, kat); say = max(1, ImageStat.Stat(N).sum[0] / 255)
        for t in A:
            R, S = P.rotate(-t, Image.BILINEAR, center=(G * kat, Y * kat)), N.rotate(-t, Image.NEAREST, center=(G * kat, Y * kat))
            for z in Z:
                for d in D:
                    B = fon.crop((c - G + int(d // 1) - 1, alt - Y + z - 1, c + G + int(d // 1) + 2, alt + 6 + z + 2))
                    if kat > 1: B = B.resize((B.width * kat, B.height * kat), Image.BILINEAR)
                    o = round((1 + d - d // 1) * kat); B = B.crop((o, kat, o + 2 * G * kat, kat + (Y + 6) * kat)); e = sum(ImageStat.Stat(ImageChops.difference(R, B), S).mean) / 3 + abs(t) * .02
                    if e < en[0]: en = (e, d, t, z)
    dene(1, range(-3, 25, 4), range(-round(bek) - PENCERE, -round(bek) + PENCERE + 1), (-2, 0, 2)); _, d, t, z = en; en = (1e9, 0, 0, 0)
    dene(2, range(t - 3, t + 4), [d + q / 2 for q in range(-4, 5)], range(z - 1, z + 2)); return en[1], en[0]


def basislar(F, taban, bek, dongu=True):
    """Basışlar: [[(kare, ayağın x'i), ...], ...]; x ilk karedeki taban ortasından başlar, sonra izlenir. bek: bir karede gövdenin aldığı yol (kaynak piksel)"""
    n = len(F); T = [tabanlar(f, taban) for f in F]; alt = sorted(max(q[2] for q in t) for t in T if t); kur = alt[int(len(alt) * .7)]; taban += kur; T = [[(a, b, c - kur) for a, b, c in t] for t in T]; yer = [max((q for q in t if q[2] >= -DEGER), key=lambda q: q[1], default=None) for t in T]
    # aynı anda iki ayak değiyorsa öndeki yeni basıştır
    G = []; once = None
    for j in range(n * (2 if dongu else 1)):
        i = j % n; k = yer[i]
        if k is None: once = None; continue
        if once is not None:
            d, hata = kay(F[(i - 1) % n], F[i], taban, once, bek)
            if k[1] - once[1] < 12:                 # ayağın ucu öne atlamadıysa aynı ayaktır
                G[-1].append((j, G[-1][-1][1] + d, hata)); once = k; continue
        G.append([(j, (k[0] + k[1]) / 2, 0.0)]); once = k
    if dongu:                                       # ikinci turdan, her basış bir kez
        G = [g for g in G if n <= g[-1][0] and g[0][0] > 0]; al = {}
        for g in G: al.setdefault(g[0][0] % n, [(j % n, x, h) for j, x, h in g])
        G = [al[k] for k in sorted(al)]
    return G


def sapma(b, ms):
    """Bir basışta ayağın kare kare x'i en iyi düz doğrudan ne kadar ayrılıyor (kaynak piksel) ve doğrunun hızı (birim/sn, klibin kendi hızında)"""
    if len(b) < 3: return 0.0, 0.0, []
    t = [0.0]
    for q in b[:-1]: t.append(t[-1] + ms[q[0]])
    x = [q[1] for q in b]; mt, mx = sum(t) / len(t), sum(x) / len(x); e = sum((a - mt) * (c - mx) for a, c in zip(t, x)) / sum((a - mt) ** 2 for a in t); art = [c - mx - e * (a - mt) for a, c in zip(t, x)]
    return max(art) - min(art), e * 1000 / BIRIM, art


def oyna(B, ms, ref, yola=False, kilit=False, faz=3.0, sure=6.0, ekran=180):
    """Oyun: gövde saniyede 60 kez ilerler (fizik), ekran 180 Hz çizer. Basan ayağın dünyadaki yeri, basış basış (ekran pikseli).
    yola=False: kare süreyle değişir (bugünkü kural); True: kare gidilen yola bağlı. kilit: ayak yerde kalsın diye bütün kare kayar; ikinci dönen değer bu kaymanın en büyüğü"""
    yer = {}                                        # kare → (basış no, ayağın köke göre x'i, birim)
    for no, b in enumerate(B):
        for i, x, _ in b: yer[i] = (no, x / BIRIM)
    n = len(ms); son_t = [sum(ms[:i + 1]) for i in range(n)]; tur = son_t[-1]; S = []; G = [0.0]; son = None; kay_ = 0.0
    for z in range(round(sure * ekran)):
        X = HIZ / 60 * int(z * 60 / ekran + 1e-6); t = (X / ref * 1000 + .5 if yola else (z / ekran * 1000 + faz) * HIZ / ref) % tur; kare = next(i for i, v in enumerate(son_t) if t < v); q = yer.get(kare)
        if q is None: son = None; continue
        d = X + q[1]
        if son is None or son[0] != q[0]: S.append([]); son = (q[0], d)
        elif kilit: G.append((son[1] - d) * EKRAN); d = son[1]
        S[-1].append(d * EKRAN)
    return S[1:-1], max(map(abs, G))


def ozet(ad, B, ms, ref):
    tur = sum(ms) * ref / HIZ; yol_ = sum(ms) / 1000 * ref; print(f"\n== {ad}: {len(ms)} kare, oyunda tur {tur:.0f} ms, bir turda gövdenin yolu {yol_:.1f} birim = {yol_ * EKRAN:.0f} ekran pikseli, kare başına {ms[0] / 1000 * ref * EKRAN:.2f}")
    for b in B:
        s, v, art = sapma(b, ms); print("  kare %2d-%2d | ayağın adımları (ekran pikseli) %s | hız %.0f birim/sn | düz doğrudan sapma %.1f ekran pikseli" % (b[0][0], b[-1][0], " ".join("%.1f" % ((c[1] - a[1]) / BIRIM * EKRAN) for a, c in zip(b, b[1:])), v * HIZ / ref, s / BIRIM * EKRAN))
    for yazi, yola, kilit, ekran in (("kare süreyle, 60 Hz ekran", False, False, 60), ("kare süreyle, 180 Hz ekran", False, False, 180), ("kare yola bağlı", True, False, 180), ("yola bağlı + ayak kilidi", True, True, 180)):
        en = []                                     # süreyle oynarken karenin değişimi gövdenin adımına rastgele denk gelir: altı ayrı başlangıç
        for faz in ((.5, 3, 6, 9, 12, 15) if not yola else (0,)): S, g = oyna(B, ms, ref, yola, kilit, faz, ekran=ekran); en += [max(s) - min(s) for s in S if len(s) > 1]
        print("  oyunda, %-27s basan ayak dünyada ortalama %.1f, en çok %.1f ekran pikseli oynuyor%s" % (yazi + ":", sum(en) / len(en), max(en), "; gövde bunun için en çok %.1f piksel kayıyor" % g if kilit else ""))


def tablo(B, kok, yol, aciklama):
    """Kodlama için: her basışın kareleri ve ayağın köke göre x'i (birim)"""
    import json
    json.dump({"aciklama": aciklama, "basislar": [{"kareler": [i for i, _, _ in b], "ayak_x_birim": [round((x - kok) / BIRIM, 2) for _, x, _ in b]} for b in B]}, open(yol, "w", encoding="utf-8"), ensure_ascii=False, indent=1)


if __name__ == "__main__":
    F, kok, taban, ms = oyun_kareleri(sys.argv[1]); B = basislar(F, taban, 48 / 1000 * 68 * BIRIM); ozet("bugünkü koşu", B, ms, 68.0); ek = sys.argv[2:]
    if ek and ek[0] != "yeni":
        import demirci_kosu3_manken as M
        F, kok, taban = video_kareleri(ek[0], M.BOY, M.YER, M.ORTA, range(16, 16 + M.TUR)); B = basislar(F, taban, HIZ * M.TC / M.TUR * BIRIM); ozet("yeni koşunun mankeni", B, [M.TC * 1000 / M.TUR] * M.TUR, HIZ)
    if "yeni" in ek:
        A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); F = [Image.open(f).convert("RGBA") for f in sorted(glob.glob(f"{A}/demirci_kosu3_al/birlikte/*.png"))]; n = len(F); B = basislar(F, 320, HIZ / 60 * BIRIM); ozet("yeni koşu", B, [1000 / 60] * n, HIZ)
        tablo(B, 158, sys.argv[1] + "/kosu3/ayak_tablosu_yeni.json", f"Yeni koşu ({n} kare; gövde 2,1667 birim = 1/60 sn ilerleyince bir kare). Her basış: ayağın yerde olduğu kareler ve o karede ayağın köke göre x'i (birim, sağa bakarken artı; aynı basışta aynı nokta izlenir). Kayma yoksa kare başına -2,167 olur. Listede olmayan karelerde iki ayak da havada. Ölçen: art_src/character/anim/tools/demirci_kosu3_kayma.py")
