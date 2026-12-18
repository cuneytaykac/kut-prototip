"""Üretilen duruş görselindeki figürleri oyun boyuna sadık indirir (demirci_video_kare.py'nin görsel karşılığı).

Arka plan silinir, hücrenin orta rengi alınır, renkler bekleme ve koşunun 108 tonluk paletine oturur. Başka düzeltme yok.
Çıktı: demirci_jump_resim_kare/NN.png (tuval 320x330), klip.json. Ayar: demirci_jump_resim.json (hangi figür, ölçek, yer)
Çalıştır (anim klasöründe):  python tools/demirci_resim_kare.py olc <görsel>     (yalnız figürleri bulur, yazmaz)
                             python tools/demirci_resim_kare.py
"""
import glob, json, math, os, sys
from collections import deque
from PIL import Image, ImageFilter
from demirci_video_kare import N4, W, H
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); D = f"{A}/demirci_jump_resim_kare"


def zemin(im, kapali=700):
    """Düz zemin: kenardan taşan ve figürün içinde kapalı kalan, zemin rengine yakın büyük alanlar."""
    w, h = im.size; p = im.load(); z = p[8, 8]; yakin = lambda c: max(abs(c[i] - z[i]) for i in range(3)) < 26
    m = bytearray(w * h); gor = bytearray(w * h)
    for y0 in range(h):
        for x0 in range(w):
            if gor[y0 * w + x0] or not yakin(p[x0, y0]): continue
            g = deque([(x0, y0)]); gor[y0 * w + x0] = 1; ob = []; kenar = False
            while g:
                x, y = g.popleft(); ob.append(y * w + x); kenar |= x in (0, w - 1) or y in (0, h - 1)
                for a, b in N4:
                    e, f = x + a, y + b
                    if 0 <= e < w and 0 <= f < h and not gor[f * w + e] and yakin(p[e, f]): gor[f * w + e] = 1; g.append((e, f))
            if kenar or len(ob) > kapali:
                for n in ob: m[n] = 255
    return Image.frombytes("L", (w, h), bytes(m)).filter(ImageFilter.MedianFilter(3))


def figurler(m):
    """Figürlerin kutuları, soldan sağa (boş sütunlardan ayrılır)."""
    w, h = m.size; s = m.load(); dolu = [sum(s[x, y] == 0 for y in range(0, h, 2)) > 3 for x in range(w)]; k = []; x = 0
    while x < w:
        if dolu[x]:
            a = x
            while x < w and dolu[x]: x += 1
            if x - a > 80:
                ys = [y for y in range(h) if any(s[e, y] == 0 for e in range(a, x, 2))]; k.append((a, ys[0], x, ys[-1] + 1))
        x += 1
    return k


def paletler():
    g = set(); k = set()
    for t in ("idle", "run"):
        for f in glob.glob(f"{A}/demirci_{t}_katman/birlikte/*.png"): g |= {c[:3] for _, c in Image.open(f).convert("RGBA").getcolors(99999) if c[3]}
        for f in glob.glob(f"{A}/demirci_{t}_katman/kor/*.png"): k |= {c[:3] for _, c in Image.open(f).convert("RGBA").getcolors(9999) if c[3] and c[0] > 130}
    return sorted(g), sorted(k)


def indir(im, m, S, x0, y0, kor, g, k):
    p = im.load(); z = m.load(); w, h = im.size; o = Image.new("RGBA", (W, H)); q = o.load(); bel = {}
    def en(c, pal, ad):
        if (c, ad) not in bel: bel[c, ad] = min(pal, key=lambda v: 2 * (v[0] - c[0]) ** 2 + 4 * (v[1] - c[1]) ** 2 + 3 * (v[2] - c[2]) ** 2 + 3 * (v[0] - v[2] - c[0] + c[2]) ** 2)
        return bel[c, ad]
    for y in range(H):
        for x in range(W):
            v = []; n = 0
            for j in range(int(y0 + y * S), math.ceil(y0 + (y + 1) * S)):
                for e in range(int(x0 + x * S), math.ceil(x0 + (x + 1) * S)):
                    if 0 <= e < w and 0 <= j < h:
                        n += 1
                        if not z[e, j]: v.append(p[e, j])
            if not n or len(v) < .5 * n: continue
            dk = [c for c in v if sum(c) < 130]; u = dk if len(dk) >= .5 * len(v) else [c for c in v if sum(c) >= 130] or v
            q[x, y] = tuple(sorted(c[t] for c in u)[len(u) // 2] for t in range(3)) + (255,)
    while True:                                          # figürle zemin arasında kalan açık gri geçiş pikselleri: boşluktan içeri doğru silinir
        sil = [(x, y) for y in range(1, H - 1) for x in range(1, W - 1) if q[x, y][3] and sum(q[x, y]) > 515 and q[x, y][2] > .74 * q[x, y][0] and any(not q[x + a, y + b][3] for a, b in N4)]
        if not sil: break
        for n in sil: q[n] = (0, 0, 0, 0)
    for y in range(H):
        for x in range(W):
            c = q[x, y][:3]; korda = math.hypot(x - kor[0], y - kor[1]) < 9 and c[0] > 190 and c[0] - c[2] > 80
            if q[x, y][3]: q[x, y] = en(c, k if korda else g, korda) + (255,)
    return o


if __name__ == "__main__":
    def oku(ad):
        im = Image.open(f"{A}/{ad}").convert("RGB"); m = zemin(im); kutu = figurler(m); print(ad, im.size, "zemin", im.getpixel((8, 8)), *kutu, sep="\n "); return im, m, kutu
    if sys.argv[1:2] == ["olc"]: oku(sys.argv[2])
    else:
        g, k = paletler(); ayar = json.load(open(f"{A}/demirci_jump_resim.json")); os.makedirs(D, exist_ok=True); bilgi = []; G = {ad: oku(ad) for ad in {a["gorsel"] for a in ayar}}
        for n, a in enumerate(ayar):
            im, m, kutu = G[a["gorsel"]]; x0, y0, x1, y1 = kutu[a["figur"]]
            S = a["olcek"]; sol = a["kaynak"][0] - a["tuval"][0] * S; ust = a["kaynak"][1] - a["tuval"][1] * S; tek = m.copy()      # öteki figürler dışarıda
            tek.paste(255, (0, 0, x0, im.height)); tek.paste(255, (x1, 0, im.width, im.height)); kor = [(a["kor"][0] - sol) / S, (a["kor"][1] - ust) / S]
            if "bosluk" in a:                                # uzuvların arasında kapalı kalan küçük zemin parçası: yalnız gri pikseller
                p = im.load(); x2, y2, x3, y3 = a["bosluk"]
                for y in range(y2, y3):
                    for x in range(x2, x3):
                        if min(p[x, y]) > 80 and max(p[x, y]) - min(p[x, y]) < 26: tek.putpixel((x, y), 255)
            o = indir(im, tek, S, sol, ust, kor, g, k); o.save(f"{D}/{n:02d}.png"); bilgi.append({"ad": a["ad"], "kor": [round(v, 1) for v in kor], "kutu": o.getbbox()}); print(bilgi[-1])
        json.dump(bilgi, open(f"{D}/klip.json", "w"))
