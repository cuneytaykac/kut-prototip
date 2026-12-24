"""Koşunun karelerinde basan ayağın yerini ölçer ve FootPlant kaynağını yazar (Ayak yere bassın). Kredisiz; yalnız Pillow ister.

Çizme katmanının yere değen parçası, sonraki karede döndürülüp kaydırılarak aranır: ayak burnunun üstünde yuvarlanırsa bu kayma sayılmaz.
Yeni koşu paketlenince yeniden çalıştırmak yeter:
  python -B tools/measure_foot_plant.py [--yaz data/trial/run_foot_plant.tres] [--karsilastir tablo.json]
"""
import argparse, json, os, re
from PIL import Image, ImageChops, ImageDraw, ImageStat

KOK = "assets/character/player_demirci"
BIRIM = 8.0                          # kaynak pikseli / dünya birimi
DEGER = 3                            # taban, yerin bu kadar üstündeyse de basıyor sayılır (kaynak pikseli)
YER = 40                             # resimde ayak hizasının altında bırakılan pay
KENAR = 60


def sayilar(metin, ad):
    return [int(v) for v in re.search(ad + r" = PackedInt32Array\(([^)]*)\)", metin).group(1).split(",")]


def oku(klip):
    m = open(f"{KOK}/clips/{klip}.tres", encoding="utf8").read(); s = open(f"{KOK}/base/boots.tres", encoding="utf8").read()
    ms = sayilar(m, "frame_ms"); hucre = sayilar(m, "frame_cells") if "frame_cells" in m else list(range(len(ms)))
    ref = float(re.search(r"reference_speed = ([\d.]+)", m).group(1))
    parca = s[s.index(f'[sub_resource type="Resource" id="s_{klip}"]'):]; parca = parca[:parca.index("\n[", 5)] if "\n[" in parca[5:] else parca
    sut = re.search(r"columns = (\d+)", parca); sut = int(sut.group(1)) if sut else 1
    x, y, w, h = [int(v) for v in re.search(r"cell = Rect2i\(([^)]*)\)", parca).group(1).split(",")]
    sayfa = Image.open(f"{KOK}/base/boots/{klip}.png").convert("RGBA"); F = []
    for n in hucre:
        u, v = n % sut * w, n // sut * h
        f = Image.new("RGBA", (w + 2 * KENAR, h + 2 * YER)); f.paste(sayfa.crop((u, v, u + w, v + h)), (KENAR, YER)); F.append(f)
    return F, ms, ref, KENAR - x, YER - y      # kareler, kökün x'i, yerin satırı (altındaki ilk boş satır)


def cizmeler(f):
    """Bitişik parçalar: (maske, kutu); küçük kırıntılar sayılmaz"""
    m = f.getchannel("A").point(lambda v: 255 if v > 127 else 0); r = []
    while True:
        k = m.getbbox()
        if k is None: return r
        x = next(x for x in range(k[0], k[2]) if m.getpixel((x, k[1])))
        d = m.copy(); ImageDraw.floodfill(d, (x, k[1]), 128); p = d.point(lambda v: 255 if v == 128 else 0); m = ImageChops.subtract(m, p)
        if ImageStat.Stat(p).sum[0] / 255 > 60: r.append((p, p.getbbox()))


def arkadaki(m):
    """Çizmeler bitişikse yalnız yere değen, arkadaki tabanın üstünde kalan parça"""
    k = m.getbbox(); dip = [x for x in range(k[0], k[2]) if any(m.getpixel((x, k[3] - q)) for q in (1, 2, 3))]; son = dip[0]
    for x in dip:
        if x - son > 3: break
        son = x
    r = Image.new("L", m.size, 0); kutu = (0, k[3] - 22, son + 3, k[3]); r.paste(m.crop(kutu), kutu[:2]); return r


def izle(f, maske, g, yer, bek):
    """f'deki ayak g'de nerede: yere değdiği noktanın kayması (kaynak pikseli), dönüşü ve kalan fark"""
    k = maske.getbbox(); alt = k[3]; dip = [x for x in range(k[0], k[2]) if maske.getpixel((x, alt - 1)) or maske.getpixel((x, alt - 2))]; c = (dip[0] + dip[-1]) // 2
    G, Y = 44, 34; kutu = (c - G, alt - Y, c + G, alt + 6); a = f.convert("RGB").crop(kutu); m = maske.crop(kutu)
    fon = Image.new("RGBA", g.size, (255, 0, 255, 255)); fon.alpha_composite(g); fon = fon.convert("RGB"); en = (1e9, 0, 0)

    def dene(kat, acilar, dxler, dyler):
        nonlocal en
        A = a.resize((a.width * kat, a.height * kat), Image.NEAREST); M = m.resize(A.size, Image.NEAREST); B = fon.resize((fon.width * kat, fon.height * kat), Image.NEAREST) if kat > 1 else fon
        for t in acilar:
            R = A.rotate(-t, Image.NEAREST, center=(G * kat, (Y - 1) * kat)); N = M.rotate(-t, Image.NEAREST, center=(G * kat, (Y - 1) * kat))
            for dy in dyler:
                for dx in dxler:
                    X, Z = round((kutu[0] + dx) * kat), round((kutu[1] + dy) * kat)
                    e = sum(ImageStat.Stat(ImageChops.difference(R, B.crop((X, Z, X + R.width, Z + R.height))), N).mean) / 3 + abs(t) * .05
                    if e < en[0]: en = (e, dx, t, dy)
    dene(1, range(-4, 33, 4), range(-round(bek) - 20, -round(bek) + 21), (-2, 0, 2)); _, dx, t, dy = en
    dene(2, range(t - 3, t + 4), [dx + q / 2 for q in range(-3, 4)], [dy + q / 2 for q in range(-2, 3)]); return en[1], en[2], en[0]


def olc(klip):
    F, ms, ref, kok, yer = oku(klip); n = len(F); C = [cizmeler(f) for f in F]
    dip = sorted(max(k[3] for _, k in c) for c in C if c); yer = dip[int(len(dip) * .7)]          # taban satırı, karelerin kendisinden
    bas = [max((q for q in c if q[1][3] >= yer - DEGER), key=lambda q: q[1][2], default=None) for c in C]
    return F, ms, ref, kok, yer, bas


def basislar(klip):
    F, ms, ref, kok, yer, bas = olc(klip); n = len(F); G = []; once = None
    for j in range(2 * n):
        i = j % n; q = bas[i]
        if q is None: once = None; continue
        orta = lambda b: (lambda d: (d[0] + d[-1]) / 2)([x for x in range(b[1][0], b[1][2]) if b[0].getpixel((x, b[1][3] - 1)) or b[0].getpixel((x, b[1][3] - 2))])
        if once is not None and q[1][2] - once[1][2] < 12:                                          # ayağın ucu öne atlamadı: aynı ayak
            dx, t, e = izle(F[(i - 1) % n], once[0], F[i], yer, ms[i] / 1000 * ref * BIRIM); G[-1].append((j, G[-1][-1][1] + dx, t, e))
        else: G.append([(j, orta(q) - kok, 0, 0.0)])
        once = q
    al = {}
    for g in G:
        if n <= g[-1][0] and g[0][0] > 0: al.setdefault(g[0][0] % n, [(j % n, x, t, e) for j, x, t, e in g])
    return [al[k] for k in sorted(al)], ms, ref


if __name__ == "__main__":
    p = argparse.ArgumentParser(); p.add_argument("--klip", default="run"); p.add_argument("--yaz"); p.add_argument("--giris", default="run_start"); p.add_argument("--giris-kare", type=int, default=8); p.add_argument("--karsilastir"); a = p.parse_args()
    B, ms, ref = basislar(a.klip); adim = ms[0] / 1000 * ref; print(f"{a.klip}: {len(ms)} kare, kaymayan ayak kare başına {-adim:.2f} birim gider")
    for b in B: print("  kare", [q[0] for q in b], "x", ["%.2f" % (q[1] / BIRIM) for q in b], "adım", ["%.2f" % ((c[1] - q[1]) / BIRIM) for q, c in zip(b, b[1:])], "dönüş", [q[2] for q in b[1:]], "fark", ["%.0f" % q[3] for q in b[1:]])
    if a.yaz:
        F, _, _, kok, yer, bas = olc(a.klip); L, _, _, lkok, lyer, lbas = olc(a.giris); son = Image.new("RGBA", (L[0].width + 200, L[0].height)); son.paste(F[a.giris_kare], (lkok - kok, lyer - yer))     # aynı köke getirilir
        g = next(b for b in B if a.giris_kare in [q[0] for q in b]); x = next(q[1] for q in g if q[0] == a.giris_kare); G = []
        for f, m, h in reversed(list(zip(L, lbas, L[1:] + [son]))):       # kalkışın karelerinde aynı ayak, sondan başa
            d = izle(f, arkadaki(m[0]), h, lyer, 3 * BIRIM); x -= d[0]; G.insert(0, x); print('kalkış adımı %.2f dönüş %d fark %.0f' % (d[0] / BIRIM, d[1], d[2]))
        basis = [-1] * len(ms); yerler = [0.0] * len(ms)
        for no, b in enumerate(B):
            for q in b: basis[q[0]] = no; yerler[q[0]] = q[1] / BIRIM
        yeni = {"clip": f'&"{a.klip}"', "frame_way": "PackedFloat32Array(%s)" % ", ".join("%.4f" % (v / 1000 * ref) for v in ms), "contact": "PackedInt32Array(%s)" % ", ".join(map(str, basis)),
                "foot_x": "PackedFloat32Array(%s)" % ", ".join("%.3f" % v for v in yerler), "lead_clip": f'&"{a.giris}"', "lead_x": "PackedFloat32Array(%s)" % ", ".join("%.3f" % (v / BIRIM) for v in G), "lead_frame": str(a.giris_kare)}
        s = open(a.yaz, encoding="utf8").read() if os.path.exists(a.yaz) else '[gd_resource type="Resource" script_class="FootPlant" format=3]\n\n[ext_resource type="Script" path="res://scripts/data/foot_plant.gd" id="1"]\n\n[resource]\nscript = ExtResource("1")\n'
        for k, v in yeni.items(): s = re.sub(rf"(?m)^{k} = .*$", lambda _: f"{k} = {v}", s) if re.search(rf"(?m)^{k} = ", s) else s + f"{k} = {v}\n"      # elle ayarlanan öteki sayılar kalır
        open(a.yaz, "w", encoding="utf8", newline="\n").write(s); print("yazıldı", a.yaz, "kalkış", ["%.2f" % (v / BIRIM) for v in G])
    if a.karsilastir:
        for e in json.load(open(a.karsilastir, encoding="utf8"))["basislar"]: print("  öteki", e["kareler"], "adım", ["%.2f" % (d - c) for c, d in zip(e["ayak_x_birim"], e["ayak_x_birim"][1:])])
