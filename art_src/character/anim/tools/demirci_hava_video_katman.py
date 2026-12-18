"""Hava vuruşu videosunun seçilen karelerini 13 katmana ayırır; kurdeleyi çıkarır. Katmanlar üst üste gelince kare (kurdele dışında) birebir aynıdır; denetlenir. OYUNA PAKETLENMEZ.
Havadaki karelerin bütünü köke hizalanır (bel, zıplama kareleriyle aynı yerde; klip.json'da kayma): yükselişi ve düşüşü oyunun fiziği yapar.

Kurdele: yalnız kırmızı pikselleri ve başka hiçbir parçaya değmeyen koyu çizgisi silinir (zemin üstünde, saydam olur); gömleğin, saçın ve kolun kendi çizgisi kalır.
Etiketleme kombo betiğinindir (demirci_kombo_video_katman.etiket); sınırlar: demirci_hava_video_sinir.py
Çıktı: demirci_{air_attack,down_attack,down_land}_katman/, demirci_hava_video_etiket.png. Çalıştır (anim klasöründe):  python tools/demirci_hava_video_katman.py
"""
import json, math, os
from PIL import Image, ImageDraw
import demirci_ortak as O
from demirci_ortak import N8, sm
import demirci_kombo_video_katman as V
from demirci_kombo_video_katman import A, W, H, AYAK, SIRA, Z, poly
from demirci_hava_video_sinir import B, KOR
# klip: (video kareleri, süreler, isabet karesi)
KLIP = {"air_attack": ([10, 13, 20, 21, 22, 24], [40, 30, 70, 50, 50, 70], 2), "down_attack": ([38, 45, 57, 58], [40, 110, 40, 30], 3), "down_land": ([67, 70, 75, 80, 86, 96], [110, 60, 60, 60, 80, 120], 0)}


BEL = (18, -158)                                               # zıplama karelerinde kuşak bandının ortası, köke göre (elle okundu)
def yer(n, alt):
    """Havadaki karenin bütününün tuvaldeki kayması: bel zıplama karelerindeki yerine gelir; ayak kökün en çok 16 px altına iner."""
    x0, y0, x1, y1 = B[n]["bel"]; return round(AYAK[0] + BEL[0] - (x0 + x1) / 2), min(round(AYAK[1] + BEL[1] - (y0 + y1) / 2 - 8), AYAK[1] + 16 - alt)


def obek(S):
    """Komşu piksellerin kümeleri."""
    S = set(S); ob = []
    while S:
        g = [S.pop()]
        for x, y in g:
            for a, e in N8:
                if (x + a, y + e) in S: S.remove((x + a, y + e)); g.append((x + a, y + e))
        ob.append(g)
    return ob


def kurdele_sil(b, P):
    R = poly(b.get("kurdele"))
    if not R: return 0
    kal = poly(b["kol"]) | poly(b["uzak_kol"]); yuz = poly(b["yuz"]); R = {(x + a, y + e) for x, y in R for a in range(-3, 4) for e in range(-3, 4)} - kal - yuz; R = {n for n in R if n in P}; ilk = len(P)
    sil = {n for n in R if P[n][0] > 2 * P[n][1] and P[n][0] > 80}
    for _ in range(3):                                          # kırmızının kenar yumuşatması
        sil |= {n for n in R if n not in sil and P[n][0] > 1.65 * P[n][1] and sm(P[n]) > 90 and any((n[0] + a, n[1] + e) in sil for a, e in N8)}
    acik = {n for n in P if n not in sil and sm(P[n]) >= 150}
    for g in obek(acik):                                        # kurdelenin içinde kalan ara renkler
        if len(g) < 60 and all(n in R for n in g): sil |= set(g); acik -= set(g)
    sil |= {(x, y) for x, y in R if (x, y) not in sil and (x, y) not in acik and not any((x + a, y + e) in acik or (x + a, y + e) in kal for a in range(-2, 3) for e in range(-2, 3)) and not koyu_sac(P, b, x, y)}
    sil |= {n for n in poly(b.get("artik")) if n in P and n not in kal and not koyu_sac(P, b, *n)}
    for n in sil: del P[n]
    for _ in range(6):
        for n in [n for n in R if n in P and sum((n[0] + a, n[1] + e) in P for a, e in N8) <= 2]: del P[n]
    for g in sorted(obek(P), key=len)[:-1]:                     # kopuk kalan kırıntı
        if len(g) < 250 and any(n in R for n in g):
            for n in g: del P[n]
    return ilk - len(P)


SAC = {}
def koyu_sac(P, b, x, y):
    """Saçın içi de koyudur: baş sınırının içindeki koyu piksel saçtır."""
    k = id(b)
    if k not in SAC: SAC[k] = poly(b["bas"])
    return (x, y) in SAC[k]


def kare(n):
    b = B[n]; T = Image.open(f"{A}/demirci_hava_video_kare/{n:03d}.png").convert("RGBA"); p = T.load(); P = {(x, y): p[x, y][:3] for y in range(H) for x in range(W) if p[x, y][3]}
    s = kurdele_sil(b, P); L, yuz = V.etiket(b, P, KOR.get(n), False)
    for q in poly(b.get("diz")):
        if L.get(q) == "gomlek": L[q] = "pantolon"
    for q in poly(b.get("onluk_")):
        if L.get(q) == "gomlek": L[q] = "onluk"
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
    return im | {"birlikte": top}, s, {t: len(K[t]) for t in SIRA}, L


if __name__ == "__main__":
    S = {n: kare(n) for v, *_ in KLIP.values() for n in v}
    for n, r in S.items(): print(n, "silinen", r[1], r[2])
    for ad, (v, ms, i0) in KLIP.items():
        assert len(v) == len(ms); D = f"{A}/demirci_{ad}_katman"; kay = []
        for i, n in enumerate(v):
            dx, dy = (0, 0) if ad == "down_land" else yer(n, S[n][0]["birlikte"].getbbox()[3]); kay.append([dx, dy])
            for t, j in S[n][0].items():
                q = Image.new("RGBA", (W, H)); k = j.getbbox()
                if k: assert 0 <= k[0] + dx and k[2] + dx <= W and 0 <= k[1] + dy and k[3] + dy <= H, (n, "tuvale sığmıyor"); q.paste(j.crop(k), (k[0] + dx, k[1] + dy))
                os.makedirs(f"{D}/{t}", exist_ok=True); q.save(f"{D}/{t}/{i:02d}.png")
        json.dump({"sira": SIRA, "video": "demirci_hava_v1.mp4", "video_kareleri": v, "dizi": list(range(len(v))), "ms": ms, "isabet_karesi": i0, "kayma": kay, "ayak": AYAK}, open(f"{D}/klip.json", "w"), indent=1)
    R = {"uzak_kol": (90, 200, 255), "kin": (255, 140, 0), "cizme": (140, 90, 40), "pantolon": (100, 160, 60), "bas": (255, 220, 120), "gomlek": (200, 150, 255), "onluk": (110, 110, 110), "kilic": (255, 0, 255), "namlu": (255, 255, 255), "kusak": (220, 30, 30), "kor": (255, 255, 0), "kol": (0, 110, 255)}
    p = Image.new("RGB", (8 * 370, 4 * 420), (40, 60, 50)); d = ImageDraw.Draw(p)
    for i, (n, r) in enumerate(S.items()):
        e = Image.new("RGBA", (W, H)); z = e.load()
        for q, t in r[3].items(): z[q] = R[t] + (255,)
        b = r[0]["birlikte"].getbbox(); X, Y = i % 8 * 370, i // 8 * 840
        for k, j in enumerate((r[0]["birlikte"], e)): j = j.crop(b); p.paste(j, (X + 4, Y + k * 420 + 414 - j.height), j)
        d.text((X + 5, Y + 5), str(n), fill="white")
    p.save(f"{A}/demirci_hava_video_etiket.png")
