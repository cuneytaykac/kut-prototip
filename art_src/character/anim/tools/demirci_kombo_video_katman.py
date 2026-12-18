"""Kombo videosunun seçilen karelerini katmanlara ayırır. Katmanlar üst üste gelince kare (silinen kalıntılar dışında) birebir aynıdır; denetlenir.

Kılıç videonun kendi pikselidir: "kilic" katmanı kabza (siper, topuz), "namlu" katmanı yalnız namlu (ısı rengi yalnız buna uygulanabilsin).
Beyaz savurma izli kareler (18, 19, 41-43, 93, 94) ve iz artığı olanlar (20, 44) kullanılmaz. Sınırlar: demirci_kombo_video_sinir.py
Süreler data/player_combo.tres'ten (ağır vuruş: scenes/trial/heat_trial_config.tres): attack_N hazırlık + isabet, attack_N_rec toparlanma.
Çalıştır (anim klasöründe):  python tools/demirci_kombo_video_katman.py
"""
import json, math, os
from multiprocessing import Pool
from PIL import Image
import demirci_ortak as O
from demirci_ortak import N4, N8, R2N, sm, kr
from demirci_kombo_video_sinir import B, ESIT, KOR
O.W, O.H = W, H = 600, 560; A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); AYAK = (232, 542)
SIRA = ["uzak_kol", "kin", "cizme", "pantolon", "bas", "yuz", "gomlek", "onluk", "kilic", "namlu", "kusak", "kor", "kol"]; Z = {t: i for i, t in enumerate(SIRA)}
# klip: (video kareleri, süreler, isabet karesi). İsabet: vuruş alanının açıldığı ilk kare
KLIP = {"attack_1": ([16, 17, 22, 24], [25, 25, 40, 40], 2), "attack_1_rec": ([26, 28], [70, 70], None),
        "attack_2": ([57, 112, 109, 110, 111], [10, 16, 24, 40, 40], 3), "attack_2_rec": ([113, 115, 33], [50, 50, 40], None),
        "attack_3": ([37, 40, 45, 46], [40, 50, 50, 50], 2), "attack_3_rec": ([48, 54, 56, 58], [70, 60, 60, 70], None),
        "heavy_windup": ([68, 70, 72, 78], [80, 70, 70, 130], None), "heavy": ([90, 92, 95, 97], [30, 30, 50, 50], 2), "heavy_rec": ([100, 108, 110, 113], [90, 70, 70, 70], None)}


def poly(v): return set().union(*map(O.poly, v)) if v else set()


def temizle(b, P):
    """Beldeki ikinci kabza: zeminin üstündeyse saydam, gövdenin üstündeyse komşu renk."""
    say = 0
    sil = poly(b.get("sil")); cevre = {(x + i, y + j) for x, y in sil for i in range(-4, 5) for j in range(-4, 5)}
    for n in sil:
        if P.pop(n, None): say += 1
    for _ in range(8):                                         # silinen kabzadan kalan tek piksellik uçlar ve kopuk noktalar
        uc = [n for n in cevre if n in P and sum((n[0] + i, n[1] + j) in P for i, j in N8) <= 2]
        for n in uc: del P[n]
        say += len(uc)
    leke = {n for n in poly(b.get("boya")) if n in P and kr(P[n]) < .3 and sm(P[n]) > 110}; say += len(leke)
    while leke:
        yeni = {}
        for x, y in leke:
            v = [P[(x + a, y + e)] for a, e in N8 if (x + a, y + e) in P and (x + a, y + e) not in leke]
            if v: yeni[(x, y)] = sorted(v, key=sm)[(len(v) - 1) // 2]
        if not yeni: break
        P.update(yeni); leke -= set(yeni)
    return say


def etiket(b, P, kor, benzer):
    R = {t: poly(b.get(t)) for t in ("kol", "uzak_kol", "bas", "yuz", "kilic", "kin", "cizme", "kusak", "namlu", "kabza")}; L = {}; koyu = []
    x0, y0, x1, y1 = b["bel"]; bel = lambda x: y0 + (y1 - y0) * max(0, min(1, (x - x0) / (x1 - x0)))
    for n, c in P.items():
        x, y = n; l = sm(c); kirmizi = c[0] > 1.6 * c[1] and c[0] > 60
        if n in R["kabza"] and (n not in R["kol"] or kr(c) < .3 or l < 90): L[n] = "kilic"
        elif n in R["namlu"]: L[n] = "namlu"
        elif kor and n not in R["kol"] and (math.dist(n, kor) < 5 or math.dist(n, kor) < 9 and c[0] > 130 and c[0] > 1.5 * c[1]): L[n] = "kor"
        elif n in R["kol"]: L[n] = "kol"
        elif n in R["uzak_kol"]: L[n] = "uzak_kol"
        elif n in R["bas"]: L[n] = "bas"
        elif n in R["cizme"]: L[n] = "cizme"
        elif n in R["kusak"] and (c[0] > 2.1 * c[1] and c[0] > 60 if benzer else kirmizi or l < 100): L[n] = "kusak"
        elif n in R["kin"]: L[n] = "kin"
        elif l < 76: koyu.append(n)
        elif kirmizi and c[0] > 100 and bel(x) - 4 < y < bel(x) + 85 and abs(x - (x0 + x1) / 2) < 60: L[n] = "kusak"
        elif kr(c) <= .25: L[n] = "onluk"
        else: L[n] = "gomlek" if y <= bel(x) else "pantolon"
    sabit = {"kol", "uzak_kol", "bas", "kor", "kilic", "namlu", "kin"}
    for _ in range(4):
        for (x, y), t in list(L.items()):
            if t in sabit: continue
            v = [L.get((x + a, y + e)) for a, e in R2N]; v = [q for q in v if q and q not in sabit]
            if v:
                m = max(sorted(set(v)), key=v.count)
                if m != t and v.count(m) >= 2 * v.count(t) + 3: L[(x, y)] = m
    while koyu:                                                # koyu çizgi: yanındaki en öndeki giysinin (kılıca ve Kor'a geçmez)
        yeni = {}
        for x, y in koyu:
            v = [L[(x + a, y + e)] for a, e in R2N if L.get((x + a, y + e), "kor") not in ("kor", "kilic", "namlu")]
            if v: yeni[(x, y)] = max(v, key=Z.get)
        if not yeni: L.update({n: "pantolon" for n in koyu}); break
        L.update(yeni); koyu = [n for n in koyu if n not in yeni]
    for t, kal, en in (("pantolon", 2, 260), ("onluk", 4, 60), ("cizme", 2, 400), ("gomlek", 3, 60), ("kusak", 2, 60), ("kin", 1, 60), ("uzak_kol", 2, 40), ("kol", 1, 60), ("bas", 2, 30), ("kilic", 2, 12), ("namlu", 1, 200)):      # ada gibi kalan yama komşusuna geçer
        kalan = {n for n, q in L.items() if q == t}; ob = []
        while kalan:
            g = [kalan.pop()]
            for x, y in g:
                for a, e in N8:
                    if (x + a, y + e) in kalan: kalan.remove((x + a, y + e)); g.append((x + a, y + e))
            ob.append(g)
        for g in sorted(ob, key=len, reverse=True)[kal:]:
            v = [L.get((x + a, y + e)) for x, y in g for a, e in N4]; v = [q for q in v if q and q != t]
            if len(g) < en and v: m = max(sorted(set(v)), key=v.count); L.update({n: m for n in g})
    return L, R["yuz"]


def kare(n):
    b = B[ESIT.get(n, n)]; T = Image.open(f"{A}/demirci_kombo_video_kare/{n:03d}.png").convert("RGBA"); p = T.load(); P = {(x, y): p[x, y][:3] for y in range(H) for x in range(W) if p[x, y][3]}
    leke = temizle(b, P); L, yuz = etiket(b, P, KOR.get(n), n in ESIT); K = {t: {} for t in SIRA}
    for q, t in L.items(): K[t][q] = P[q]
    K["yuz"] = {q: c for q, c in K["bas"].items() if q in yuz}
    for t in ("gomlek", "onluk", "pantolon"):                  # üst katmanın örttüğü yer: katmanın kendi orta rengi; tam giyimde görünmez
        c = sorted((c for c in K[t].values() if sm(c) > 76), key=sm); ust = {q for q, e in L.items() if Z[e] > Z[t]}
        if c: K[t].update({q: c[len(c) // 2] for q in O.arada(K[t], ust)})
    t_ = Image.new("RGBA", (W, H)); asil = Image.new("RGBA", (W, H)); z = asil.load(); im = {}
    for q, c in P.items(): z[q] = c + (255,)
    for t in SIRA:
        j = Image.new("RGBA", (W, H)); z = j.load()
        for q, c in K[t].items(): z[q] = c + (255,)
        im[t] = j; t_.alpha_composite(j)
    assert t_.tobytes() == asil.tobytes(), (n, "katmanlar kareyle aynı değil")
    return n, im | {"birlikte": t_}, leke, {t: len(K[t]) for t in SIRA}, L


if __name__ == "__main__":
    N = sorted({n for v, *_ in KLIP.values() for n in v})
    with Pool(8) as po: S = {r[0]: r for r in po.map(kare, N, chunksize=1)}
    for n in N: print(n, "silinen", S[n][2], S[n][3])
    for ad, (v, ms, isabet) in KLIP.items():
        assert len(v) == len(ms); D = f"{A}/demirci_{ad}_katman"
        for i, n in enumerate(v):
            for t, j in S[n][1].items(): os.makedirs(f"{D}/{t}", exist_ok=True); j.save(f"{D}/{t}/{i:02d}.png")
        json.dump({"sira": SIRA, "video": "demirci_kombo_v1.mp4", "video_kareleri": v, "dizi": list(range(len(v))), "ms": ms, "isabet_karesi": isabet, "ayak": AYAK}, open(f"{D}/klip.json", "w"), indent=1)
    from PIL import ImageDraw                                  # etiket denetimi: her katman bir renk
    R = {"uzak_kol": (90, 200, 255), "kin": (255, 140, 0), "cizme": (140, 90, 40), "pantolon": (100, 160, 60), "bas": (255, 220, 120), "gomlek": (200, 150, 255), "onluk": (110, 110, 110), "kilic": (255, 0, 255), "namlu": (255, 255, 255), "kusak": (220, 30, 30), "kor": (255, 255, 0), "kol": (0, 110, 255)}
    for s in range(-(-len(N) // 10)):
        M = N[s * 10:s * 10 + 10]; p = Image.new("RGB", (5 * 400, 2 * 800), (40, 60, 50)); d = ImageDraw.Draw(p)
        for i, n in enumerate(M):
            im, L = S[n][1]["birlikte"], S[n][4]; e = Image.new("RGB", (W, H), (40, 60, 50)); z = e.load()
            for q, t in L.items(): z[q] = R[t]
            b = im.getbbox(); k = (max(0, b[0] - 10), b[3] - 385, max(0, b[0] - 10) + 400, b[3] + 5); X, Y = i % 5 * 400, i // 5 * 800; p.paste(im.crop(k), (X, Y), im.crop(k)); p.paste(e.crop(k), (X, Y + 400)); d.text((X + 5, Y + 5), str(n), fill="white")
        p.save(f"{A}/demirci_kombo_video_etiket_{s}.png")
