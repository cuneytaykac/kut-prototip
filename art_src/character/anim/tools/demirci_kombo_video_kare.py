"""Kombo videosunun karelerini oyun boyuna sadık indirir: yeşil silinir, hücrenin orta rengi, ortak palet, çelik basamakları (demirci_yesil_kare).

Ölçek tek ve sabittir: başlangıç resminin ölçeği (kılıç 144, baş 60 oyun pikseli). Kılıç boyu her karede ölçülür: çelik renkli piksellerin en uzak iki noktası.
Çıktı: demirci_kombo_video_kare/NNN.png (tuval 600x560; ayak yeri sabit), klip.json
Çalıştır (anim klasöründe):  python tools/demirci_kombo_video_kare.py
"""
import glob, json, math, os
from multiprocessing import Pool
from PIL import Image
from demirci_yesil_kare import A, maske, parcalar, indir, paletler, CELIK
V = f"{A}/demirci_kombo_v1_frames"; D = f"{A}/demirci_kombo_video_kare"; W, H = 600, 560; AX, AY = 230, 540      # ayakların tuvaldeki yeri
OLCEK = 7.833 * .573 / 2560; GX, GY = .156 + .573 * 1230 / 2560, .407 + .573 * 2404 / 2560                      # video genişliğinin payı olarak ölçek ve ayak yeri


def namlu(o):
    """Soğuk açık gri piksellerin en büyük kümesi (arası 4 pikselden az) ve boyu."""
    p = o.load(); c = set(CELIK[1:]); s = {(x, y) for y in range(o.height) for x in range(o.width) if p[x, y][3] and p[x, y][:3] in c}; ob = []
    while s:
        g = [s.pop()]
        for x, y in g:
            for a in range(-4, 5):
                for b in range(-4, 5):
                    if (x + a, y + b) in s: s.remove((x + a, y + b)); g.append((x + a, y + b))
        ob.append(g)
    ob.sort(key=len, reverse=True)
    def boy(g):
        a = max(g, key=lambda q: math.dist(q, g[0])); b = max(g, key=lambda q: math.dist(q, a)); return round(math.dist(a, b)), a, b
    return [(len(g),) + boy(g) for g in ob[:3] if len(g) > 25]


def is_(a):
    f, g, k = a; im = Image.open(f).convert("RGB"); w, h = im.size; S = OLCEK * w; m = maske(im); ob = parcalar(m, 12); t = bytearray(b"\xff" * (w * h))
    for q in ob:
        for n in q: t[n] = 0
    m = Image.frombytes("L", (w, h), bytes(t)); sol, ust = GX * w - AX * S, GY * h - AY * S; p = im.load()
    kor = [(x, y) for y in range(h) for x in range(w) if p[x, y][0] > 235 and p[x, y][1] > 172 and p[x, y][0] - p[x, y][2] > 135]
    if kor: c0 = max(kor, key=lambda a: sum(p[b][1] for b in kor if math.dist(a, b) < 5)); kor = [b for b in kor if math.dist(c0, b) < 5]      # en yoğun küme: ten parıltısı merkezi kaydırmasın
    kx, ky = (sum(x for x, _ in kor) / len(kor), sum(y for _, y in kor) / len(kor)) if kor else (-999, -999)
    o = indir(im, m, S, sol, ust, W, H, ((kx - sol) / S, (ky - ust) / S), g, k); n = os.path.basename(f)[:3]; o.save(f"{D}/{n}.png"); b = o.getbbox()
    return {"video": int(n), "kutu": b, "parca": [len(q) for q in ob[:4]], "namlu": namlu(o), "kor": len(kor), "zemin": im.getpixel((4, 4))}


if __name__ == "__main__":
    F = sorted(glob.glob(f"{V}/*.png")); os.makedirs(D, exist_ok=True); g, k = paletler(); print(len(F), Image.open(F[0]).size, "ölçek", round(OLCEK * Image.open(F[0]).width, 3))
    with Pool(6) as po: R = po.map(is_, [(f, g, k) for f in F], chunksize=2)
    json.dump(R, open(f"{D}/klip.json", "w"))
    for r in R: print(r["video"], "boy", r["kutu"][3] - r["kutu"][1], "x", r["kutu"][0], r["kutu"][2], "ayak", r["kutu"][3], "namlu", [(a, b) for a, b, *_ in r["namlu"]], "parça", r["parca"])
