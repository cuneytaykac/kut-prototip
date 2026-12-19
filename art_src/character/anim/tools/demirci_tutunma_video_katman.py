"""Tutunup çıkma videosunun seçilen karelerini 13 katmana ayırır. Katmanlar üst üste gelince kare birebir aynıdır; denetlenir. Hiçbir piksel silinmedi ya da boyanmadı.

Kök bütün karelerde aynıdır: bitişte blok üstünde durulan nokta. Kare kaydırılmadı, blok klip boyunca yerinde durur (demirci_tutunma_kod_notu.md).
Çıktı: demirci_ledge_climb_katman_v1/ (eski klip; yenisi demirci_tutunma2_katman.py), demirci_tutunma_video_etiket.png. Çalıştır (anim klasöründe):  python tools/demirci_tutunma_video_katman.py
"""
import json, os
from multiprocessing import Pool
from PIL import Image, ImageDraw
import demirci_ortak as O
import demirci_kombo_video_katman as V
from demirci_ortak import sm, kr
from demirci_kombo_video_katman import A, SIRA, Z, poly
from demirci_tutunma_video_kare import W, H
from demirci_tutunma_video_sinir import B, KOR
O.W, O.H = W, H; D = f"{A}/demirci_ledge_climb_katman_v1"
KOSE = (217, 503)                                              # bloğun sol üst köşesi, tuvalde
KARE, MS = [16, 22, 26, 34, 42, 47, 51, 63, 67, 71], [40, 25, 45, 30, 35, 25, 30, 25, 25, 20]
SON = (296, 503)                                               # kök: bitişte (71) iki ayağın ortası, blok üstünde; bütün kareler buna göre


def kare(n):
    b = B[n]; p = Image.open(f"{A}/demirci_tutunma_video_kare/{n:03d}.png").convert("RGBA").load(); P = {(x, y): p[x, y][:3] for y in range(H) for x in range(W) if p[x, y][3]}
    L, yuz = V.etiket(b, P, KOR.get(n), False)
    for t in ("gomlek", "pantolon", "onluk"):
        for q in poly(b.get(t + "_")):
            if L.get(q) in ("gomlek", "pantolon", "onluk") and not (t == "onluk" and kr(P[q]) > .25 and sm(P[q]) > 170): L[q] = t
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
    return n, im | {"birlikte": top}, {t: len(K[t]) for t in SIRA}, L


if __name__ == "__main__":
    with Pool(6) as po: S = {r[0]: r for r in po.map(kare, KARE, chunksize=1)}
    for i, n in enumerate(KARE):
        print(n, "boş katman:", [t for t, v in S[n][2].items() if not v])
        for t, j in S[n][1].items(): os.makedirs(f"{D}/{t}", exist_ok=True); j.save(f"{D}/{t}/{i:02d}.png")
    json.dump({"sira": SIRA, "video": "demirci_tutunma_v1.mp4", "video_kareleri": KARE, "dizi": list(range(len(KARE))), "ms": MS, "ayak": SON, "blok_kosesi": KOSE}, open(f"{D}/klip.json", "w"), indent=1)
    R = {"uzak_kol": (90, 200, 255), "kin": (255, 140, 0), "cizme": (140, 90, 40), "pantolon": (100, 160, 60), "bas": (255, 220, 120), "gomlek": (200, 150, 255), "onluk": (110, 110, 110), "kilic": (255, 0, 255), "namlu": (255, 255, 255), "kusak": (220, 30, 30), "kor": (255, 255, 0), "kol": (0, 110, 255)}
    h = 425; p = Image.new("RGB", (10 * 345, 2 * h), (40, 60, 50)); d = ImageDraw.Draw(p)
    for i, n in enumerate(KARE):
        e = Image.new("RGBA", (W, H)); z = e.load()
        for q, t in S[n][3].items(): z[q] = R[t] + (255,)
        b = S[n][1]["birlikte"].getbbox()
        for k, j in enumerate((S[n][1]["birlikte"], e)): j = j.crop(b); p.paste(j, (i * 345 + 4, k * h + 8), j)
        d.text((i * 345 + 5, 2), str(n), fill="white")
    p.save(f"{A}/demirci_tutunma_video_etiket.png")
