"""Darbe ve ölüm videosunun seçilen karelerini 13 katmana ayırır. Katmanlar üst üste gelince kare (temizlik dışında) birebir aynıdır; denetlenir.

Temizlik: korun zemine taşan kahverengi halesi silinir; 6. karede namlunun üstündeki kuşak rengi lekeler yanındaki çelik rengini alır. Yere düşen kılıç kilic ve namlu katmanlarındadır.
Etiketleme kombo betiğinindir (demirci_kombo_video_katman.etiket); sınırlar: demirci_darbe_video_sinir.py. Duruşa dönüş kareleri (24-32) ayrılmadı, demirci_darbe_video_kare/ içinde duruyor.
Çıktı: demirci_{hurt,death}_katman/, demirci_darbe_video_etiket.png. Çalıştır (anim klasöründe):  python tools/demirci_darbe_video_katman.py
"""
import json, math, os
from multiprocessing import Pool
from PIL import Image, ImageDraw
import demirci_ortak as O
import demirci_kombo_video_katman as V
from demirci_ortak import N8, sm
from demirci_kombo_video_katman import A, SIRA, Z, poly
from demirci_darbe_video_sinir import B, KOR
O.W, O.H = W, H = 680, 600; AYAK = (312, 542)
KLIP = {"hurt": ([6, 7, 9, 10, 12], [30, 70, 50, 50, 50]), "death": ([43, 46, 48, 50, 51, 56, 64, 66, 68, 70, 96], [90, 50, 50, 50, 60, 150, 50, 50, 50, 60, 640])}


def temizle(n, b, P):
    s = {q for q in poly(b.get("hale")) if q in P and not (math.dist(q, KOR[n]) < 7 and P[q][0] > 200)}
    for q in s: del P[q]
    for _ in range(4):
        for q in [q for q in P if math.dist(q, KOR[n]) < 26 and sum((q[0] + a, q[1] + e) in P for a, e in N8) <= 2]: del P[q]; s.add(q)
    leke = {q for q in poly(b.get("boya")) if q in P and P[q][0] - P[q][2] > 22 and sm(P[q]) > 250}; say = len(leke)
    while leke:
        yeni = {}
        for x, y in leke:
            v = [P[(x + a, y + e)] for a, e in N8 if (x + a, y + e) in P and (x + a, y + e) not in leke and P[(x + a, y + e)][0] - P[(x + a, y + e)][2] <= 22 and sm(P[(x + a, y + e)]) > 250]
            if v: yeni[(x, y)] = sorted(v, key=sm)[len(v) // 2]
        if not yeni: break
        P.update(yeni); leke -= set(yeni)
    return len(s), say


def kare(n):
    b = B[n]; p = Image.open(f"{A}/demirci_darbe_video_kare/{n:03d}.png").convert("RGBA").load(); P = {(x, y): p[x, y][:3] for y in range(H) for x in range(W) if p[x, y][3]}
    s = temizle(n, b, P); L, yuz = V.etiket(b, P, KOR[n], False)
    for q in poly(b.get("pantolon_")):
        if L.get(q) == "onluk": L[q] = "pantolon"
    K = {t: {} for t in SIRA}
    for q, t in L.items(): K[t][q] = P[q]
    K["yuz"] = {q: c for q, c in K["bas"].items() if q in yuz}
    for t in ("gomlek", "onluk", "pantolon"):                   # üst katmanın örttüğü yer: katmanın kendi orta rengi; tam giyimde görünmez
        c = sorted((c for c in K[t].values() if sm(c) > 76), key=sm); u = {q for q, e in L.items() if Z[e] > Z[t]}
        if c: K[t].update({q: c[len(c) // 2] for q in O.arada(K[t], u)})
    top = Image.new("RGBA", (W, H)); asil = Image.new("RGBA", (W, H)); z = asil.load(); im = {}
    for q, c in P.items(): z[q] = c + (255,)
    for t in SIRA:
        j = Image.new("RGBA", (W, H)); z = j.load()
        for q, c in K[t].items(): z[q] = c + (255,)
        im[t] = j; top.alpha_composite(j)
    assert top.tobytes() == asil.tobytes(), (n, "katmanlar kareyle aynı değil")
    return n, im | {"birlikte": top}, s, {t: len(K[t]) for t in SIRA}, L


if __name__ == "__main__":
    N = [n for v, _ in KLIP.values() for n in v]
    with Pool(6) as po: S = {r[0]: r for r in po.map(kare, N, chunksize=1)}
    for n in N: print(n, "hale, leke", S[n][2], {t: v for t, v in S[n][3].items() if not v} or "13 katman dolu")
    for ad, (v, ms) in KLIP.items():
        assert len(v) == len(ms); D = f"{A}/demirci_{ad}_katman"
        for i, n in enumerate(v):
            for t, j in S[n][1].items(): os.makedirs(f"{D}/{t}", exist_ok=True); j.save(f"{D}/{t}/{i:02d}.png")
        json.dump({"sira": SIRA, "video": "demirci_darbe_olum_v1.mp4", "video_kareleri": v, "dizi": list(range(len(v))), "ms": ms, "ayak": AYAK}, open(f"{D}/klip.json", "w"), indent=1)
    R = {"uzak_kol": (90, 200, 255), "kin": (255, 140, 0), "cizme": (140, 90, 40), "pantolon": (100, 160, 60), "bas": (255, 220, 120), "gomlek": (200, 150, 255), "onluk": (110, 110, 110), "kilic": (255, 0, 255), "namlu": (255, 255, 255), "kusak": (220, 30, 30), "kor": (255, 255, 0), "kol": (0, 110, 255)}
    h = 300; p = Image.new("RGB", (6 * 410, 6 * h), (40, 60, 50)); d = ImageDraw.Draw(p)
    for i, n in enumerate(N):
        e = Image.new("RGBA", (W, H)); z = e.load()
        for q, t in S[n][4].items(): z[q] = R[t] + (255,)
        b = S[n][1]["birlikte"].getbbox(); X, Y = i % 6 * 410, i // 6 * 2 * h
        for k, j in enumerate((S[n][1]["birlikte"], e)): j = j.crop(b); p.paste(j, (X + 4, Y + k * h + h - 4 - j.height), j)
        d.text((X + 5, Y + 5), str(n), fill="white")
    p.save(f"{A}/demirci_darbe_video_etiket.png")
