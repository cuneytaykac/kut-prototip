"""Sıçrayışın iki klibini (ağaç, yay; 34'er kare) 13 katmana ayırır. Katmanlar üst üste gelince kare birebir aynıdır; denetlenir. Kareye hiçbir şey eklenmez, silinmez.

Kurallar koşununkiyle aynı (demirci_kosu3_katman): video mankeni izlediği için eklemler bilinir; eklemden ve renkten tohum atılır, tohum aynı renkli komşuya yayılır, koyu çizgide durur. Farkı: gövde yatık olduğu için
gövdeye bağlı yerler eğimle döner; dirsek ve el videodaki tenden, kının ucu ve topuz videodaki demirden bulunur.
Çıktı: demirci_sicrayis_{agac,yay}_katman/<katman>/NN.png, birlikte/, klip.json, demirci_sicrayis_{ad}_etiket.png (denetim resmi). Tek işlemle çalışır.
Çalıştır (anim klasöründe):  python -B tools/demirci_sicrayis_katman.py agac|yay [etiket: yalnız denetim resmi] [kare numaraları] [xN: büyütme] [çıktı.png]
"""
import json, math, os, sys
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image, ImageDraw
import demirci_ortak as O
import demirci_kosu3_katman as K
import demirci_sicrayis_manken as Y
import demirci_sicrayis_kare as C
from demirci_ortak import N4, N8, R2N, sm, kr
A, W, H, KOK, SEC = C.A, C.W, C.H, C.KOK, C.SEC; O.W, O.H = W, H; SIRA, Z = K.SIRA, K.Z; BIR = C.BOY / C.S      # BIR: çırağın boyu, oyun pikseli
al, gri, ten, parca = K.al, K.gri, K.ten, K.parca; VID = Y.video("yay"); KLIP = {}
UCLAR, UC_ELLE, TOPUZ_ELLE = {}, {"agac": {}, "yay": {}}, {"agac": {15: None}, "yay": {}}     # kının ucu ve topuz, gözle bulunan (kalçaya göre); topuz None: görünmüyor
UZAK_YOK = {"agac": {0, 13, 14}, "yay": set()}                                      # uzak kolun gövdenin ardında kaldığı kareler
YER = {"agac": {12: [([(166, 214), (196, 214), (196, 233), (189, 236), (187, 246), (176, 249), (166, 240)], ("gomlek",), "uzak_kol", "hepsi"), ([(158, 247), (176, 250), (188, 246), (193, 250), (190, 258), (176, 268), (158, 272)], ("uzak_kol",), "gomlek", "hepsi"),
                     ([(180, 248), (215, 246), (215, 285), (170, 285), (170, 262)], ("uzak_kol",), "kusak", "kirmizi"), ([(180, 248), (215, 246), (215, 285), (170, 285), (170, 262)], ("uzak_kol",), "pantolon", "hepsi")],
                16: [([(262, 212), (310, 212), (310, 254), (262, 254)], ("onluk", "kusak", "pantolon", "gomlek"), "uzak_kol", "hepsi"), ([(228, 213), (268, 216), (268, 232), (246, 230), (232, 220)], ("kilic", "onluk"), "uzak_kol", "kahve")]},
       "yay": {10: [([(262, 243), (262, 263), (242, 263), (242, 257), (250, 252), (256, 247)], ("onluk",), "uzak_kol", "kahve"), ([(228, 260), (242, 260), (242, 266), (228, 266)], ("pantolon",), "uzak_kol", "hepsi"), ([(238, 268), (254, 268), (254, 277), (246, 277), (244, 281), (244, 289), (238, 289)], ("kilic",), "uzak_kol", "hepsi"), ([(244, 261), (257, 261), (257, 272), (244, 272)], ("pantolon",), "uzak_kol", "hepsi"), ([(222, 273), (229, 273), (229, 291), (222, 291)], ("pantolon",), "kilic", "hepsi")],
               22: [([(275, 208), (302, 208), (302, 217), (275, 217)], ("onluk",), "uzak_kol", "hepsi")],
               12: [([(312, 240), (344, 240), (344, 269), (318, 269), (312, 254)], ("onluk", "pantolon"), "uzak_kol", "hepsi"), ([(276, 222), (285, 225), (300, 238), (316, 245), (316, 251), (280, 251)], ("onluk",), "uzak_kol", "hepsi"), ([(238, 307), (262, 296), (270, 292), (285, 292), (285, 312), (238, 312)], ("onluk",), "pantolon", "hepsi")],
               13: [([(256, 291), (262, 281), (283, 264), (290, 264), (290, 296), (256, 296)], ("onluk",), "pantolon", "hepsi")], 14: [([(261, 282), (284, 258), (290, 258), (290, 286), (261, 286)], ("onluk",), "pantolon", "hepsi")]}}      # gözle bulunan yerler (tuvalde): {kare: [(çokgen, hangi etiketlerden, hangi etikete, renk)]}
oran = lambda c: c[0] / max(1, c[1])
RENKLER = {"hepsi": lambda c: True, "kirmizi": lambda c: c[0] >= 58 and oran(c) >= 2.2, "gri": lambda c: kr(c) < .2, "koyu": lambda c: c[0] < 62, "kahve": lambda c: kr(c) >= .2, "acik": lambda c: c[0] > 120, "yaka": lambda c: 62 <= c[0] < 175}


def manken(ad, v):
    """Video karesinin duruşu mankenin hangi karesinde (ölçüldü: ağaçta aynı; yayda video bir iki kare önde, sonda duruş 114'te kalır)"""
    return min(v, 59) if v < 62 else 114 if v >= 113 else v + (2 if v in (99, 100, 101, 102, 109, 110) else 1)


def bilgi(ad):
    if ad not in KLIP: KLIP[ad] = json.load(open(f"{A}/demirci_sicrayis_{ad}_kare/klip.json"))["kareler"]
    return KLIP[ad]


def pikseller(ad, n):
    q = Image.open(f"{A}/demirci_sicrayis_{ad}_kare/{n:02d}.png").convert("RGBA").load(); return {(x, y): q[x, y][:3] for y in range(H) for x in range(W) if q[x, y][3]}


def obek(S, N=N8):
    S = set(S); o = []
    while S:
        g = [S.pop()]
        for x, y in g:
            for a, e in N:
                if (x + a, y + e) in S: S.remove((x + a, y + e)); g.append((x + a, y + e))
        o.append(g)
    return sorted(o, key=len, reverse=True)


ort = lambda g: (sum(x for x, _ in g) / len(g), sum(y for _, y in g) / len(g))


def eklem(ad, n, P):
    """Mankenin eklemleri tuvalde; dirsek ve el, görünüyorsa videodaki tenin ortasına oturur"""
    v = SEC[ad][n]; z = VID[manken(ad, v)][2]; J = Y.M.eklem(z); hx, hy = bilgi(ad)[n]["kalca"]; T = lambda c: (hx + c[0] * BIR, hy - (c[1] - Y.KALCA) * BIR)
    o = {a: {b: T(q) for b, q in J[a].items() if b != "g"} for a in "yu"} | {b: T(J[b]) for b in ("omuz", "kalca", "bas")} | {"egim": z["egim"]}; Tn = [q for q, c in P.items() if ten(c) and math.dist(q, o["bas"]) > 36]
    G = [g for g in obek(Tn) if len(g) >= 10]
    for a in "yu":
        d = min((g for g in G if math.dist(ort(g), o[a]["dirsek"]) < (24 if a == "y" else 17)), key=lambda g: math.dist(ort(g), o[a]["dirsek"]), default=None); e = [g for g in G if g is not d and math.dist(ort(g), o[a]["el"]) < 24]
        o[a]["gor"] = bool(d or e)
        if d: o[a]["dirsek"] = ort(d)
        if e: g = [q for h in e for q in h]; m = ort(g); L = math.dist(m, o[a]["dirsek"]) or 1; o[a]["el"] = (m[0] - 3 * (m[0] - o[a]["dirsek"][0]) / L, m[1] - 3 * (m[1] - o[a]["dirsek"][1]) / L)
    return o


def demir(P, J):
    """Kının ucu (kalçanın arkasındaki en uzak demir) ve topuz (kalçanın önündeki en parlak demir)"""
    h = J["kalca"]; G = [g for g in obek([q for q, c in P.items() if kr(c) < .17 and sm(c) > 285 and math.dist(q, h) < 150]) if len(g) >= 5]
    ar = [g for g in G if ort(g)[0] < h[0] - 58 and math.dist(ort(g), J["y"]["el"]) > 16 and math.dist(ort(g), J["u"]["el"]) > 14 and min(math.dist(ort(g), J[a][t]) for a in "yu" for t in ("bilek", "topuk", "burun")) > 20]
    on = [g for g in obek([q for q, c in P.items() if kr(c) < .2 and max(c) > 165 and 12 < q[0] - h[0] and math.dist(q, h) < 62 and min(math.dist(q, J[a]["el"]) for a in "yu") > 12]) if len(g) >= 2]
    uc = ort(min(ar, key=lambda g: ort(g)[0])) if ar else None; return (ort(max(on, key=lambda g: math.dist(ort(g), uc or (h[0] - 80, h[1] + 40)))) if on else None), uc


def bul_kor(P, J, kolg):
    o = don((22, 17), J["omuz"], J["egim"] - 15); k = [q for q, c in P.items() if math.dist(q, o) < 20 and c[0] > 225 and c[1] > 110 and c[0] - c[2] > 100 and q not in kolg]; return ort(k) if len(k) > 2 else None


def uclar(ad):
    """Kının ucu ve topuz her karede, kalçaya göre: (uç, topuz, topuz görünüyor mu); seçilemeyen karede komşularından"""
    if ad not in UCLAR:
        B = [[], []]
        for i in range(Y.KARE):
            P = pikseller(ad, i); J = eklem(ad, i, P); t, u = demir(P, J); g = lambda q: q and (q[0] - J["kalca"][0], q[1] - J["kalca"][1]); B[0].append(UC_ELLE[ad].get(i, g(u))); B[1].append(TOPUZ_ELLE[ad].get(i, g(t)))
        def ara(T):
            var = [i for i, t in enumerate(T) if t]; f = lambda i, a, b: tuple(p + (q - p) * ((i - a) / (b - a) if b > a else 0) for p, q in zip(T[a], T[b])); return [T[i] or f(i, max((v for v in var if v < i), default=var[0]), min((v for v in var if v > i), default=var[-1])) for i in range(len(T))]
        UCLAR[ad] = list(zip(ara(B[0]), ara(B[1]), [bool(t) for t in B[1]])); print(ad, "kının ucu, topuz (kalçaya göre; * komşudan)", " ".join(f"{i}:{u[0]:.0f},{u[1]:.0f}{'' if B[0][i] else '*'}|{t[0]:.0f},{t[1]:.0f}{'' if g else '*'}" for i, (u, t, g) in enumerate(UCLAR[ad])))
    return UCLAR[ad]


def kol_alani(j, r):
    q = set(); X = [j[t][0] for t in ("omuz", "dirsek", "el")]; Y_ = [j[t][1] for t in ("omuz", "dirsek", "el")]
    for x in range(int(min(X)) - 24, int(max(X)) + 25):
        for y in range(int(min(Y_)) - 24, int(max(Y_)) + 25):
            if parca((x, y), j["omuz"], j["dirsek"])[0] < r[0] or parca((x, y), j["dirsek"], j["el"])[0] < r[1] or math.dist((x, y), j["el"]) < r[2]: q.add((x, y))
    return q


def don(p, m, d): a = math.radians(d); c, s = math.cos(a), math.sin(a); return (m[0] + p[0] * c - p[1] * s, m[1] + p[0] * s + p[1] * c)


def tohum(ad, i, P, J, kor, topuz, uc, tg):
    h, o, b = J["kalca"], J["omuz"], J["bas"]; d = J["egim"] - 15; L = {}; koyu = set(); Q = lambda q, m: [don(p, m, d) for p in q]
    kol = kol_alani(J["y"], (10, 9, 10)); kolg = kol_alani(J["y"], (17, 14, 16)); uzak = kol_alani(J["u"], (13, 10, 12)); uzakg = kol_alani(J["u"], (17, 14, 16))
    govde = O.poly(Q([(-17, -14), (14, -14), (25, 4), (25, 22)], o) + Q([(22, -18), (20, 0), (-17, -2), (-22, -20)], h) + Q([(-25, 24)], o)); etek = O.poly(Q([(-24, -8), (-8, 0), (-10, 30), (-40, 34), (-42, 14)], h))
    e_ = lambda q: (topuz[0] + (uc[0] - topuz[0]) * q, topuz[1] + (uc[1] - topuz[1]) * q); balcak = e_(.17); uzakta = i not in UZAK_YOK[ad]; ky = don((22, 17), o, d)
    for n, c in P.items():
        x, y = n; l = sm(c); k = kr(c); dx, dy = x - b[0], y - b[1]
        if kor and n not in kolg and (math.dist(n, kor) < 5 or math.dist(n, kor) < 9.5 and c[0] > 130 and c[0] > 1.5 * c[1]): L[n] = "kor"; continue
        if n in kolg and n not in kol and not ten(c) and abs(dx) < 40 and dy < 27 and dx > 8:      # yüzün önünden geçen kolun kenarı: yayılma karar verir
            if l < 76: koyu.add(n)
            continue
        if abs(dx) < 40 and dy < 27 and not (dy > 14 and dx < 12 and k > .28 and l > 120 and not ten(c)) and n not in kol:                 # saç, yüz, alın bağı
            if dy < 14 or ten(c) or l < 110 and k < .4 and dy < 22: L[n] = "bas"
            elif l < 76: koyu.add(n)
            continue
        if ten(c) and -16 < dx < 16 and 14 < dy < 40 and n not in kolg: L[n] = "bas"; continue             # boyun
        if tg and math.dist(n, topuz) < 6 and gri(c) and n not in kol: L[n] = "kilic"; continue
        if n not in kolg and n not in uzak and x > h[0] + 12 and tg and (parca(n, topuz, balcak)[0] < 4.5 and l < 125 or gri(c) and l > 290 and math.dist(n, balcak) < 9): L[n] = "kilic"; continue
        if n not in kolg and (gri(c) and l > 180 and math.dist(n, uc) < 11 or al(c) and math.dist(n, uc) < 16): L[n] = "kin"; continue
        if n in kol: L[n] = "kol"; continue
        if uzakta and n in uzak and n not in govde and n not in kolg and not al(c) and not (gri(c) and l > 96): L[n] = "uzak_kol"; continue
        if l < 76: koyu.add(n); continue
        if n in kolg: continue                                  # kolun kenarı: yayılma karar verir
        if al(c) and math.dist(n, kor or ky) < 16: L[n] = "kor"; continue                        # kolun ardında kalan korun ışığı
        if al(c) and math.dist(n, h) < 92 and min(math.dist(n, J[a]["el"]) for a in ("yu" if uzakta else "y")) > 13: L[n] = "kusak"; continue
        if n in etek and l > 215 and k > .28: L[n] = "gomlek"; continue
        if x < h[0] - 14 and parca(n, topuz, uc)[0] < 6.5 and k > .1 and l < 230 and oran(c) < 1.75: L[n] = "kin"; continue
        if gri(c) and l > 96 and (n in govde or x > h[0] - 18 and y > h[1] - 26): L[n] = "onluk"; continue
        if k > .22 and (y > h[1] - 6 or x < h[0] - 20 and y > h[1] - 20):
            for a in "yu":                                      # öndeki (yakın) bacak önce; dizin üstü pantolon, altı çizme
                j = J[a]; e1, t = parca(n, j["diz"], j["bilek"]); e2, u = parca(n, j["kalca"], j["diz"])
                if e1 < 15 and t > .46 or parca(n, j["topuk"], j["burun"])[0] < 14:
                    if oran(c) > 1.5: L[n] = "cizme"
                    break
                if e2 < 17 and u > .2 or e1 < 20 and t < .36:
                    if oran(c) < 1.62 or l < 110: L[n] = "pantolon"
                    break
        if n in L: continue
        if n in govde and k > .27 and l > 150: L[n] = "gomlek"
    return L, koyu, kolg


def siper(P, L, topuz, uc):
    """Siperin alt yarısı önlükle aynı gride: parlak üst ucundan aşağı izlenir, dış çizgisiyle birlikte kılıca geçer (öteki kliplerde de siperin tamamı kılıçta)"""
    b = math.dist(topuz, uc); e = ((topuz[0] - uc[0]) / b, (topuz[1] - uc[1]) / b); g = lambda n: (n[0] - topuz[0]) * e[0] + (n[1] - topuz[1]) * e[1]; t = lambda n: -(n[0] - topuz[0]) * e[1] + (n[1] - topuz[1]) * e[0]
    ilk = [n for n, k in L.items() if k == "kilic" and gri(P[n]) and max(P[n]) >= 113 and -36 < g(n) < -15]
    if len(ilk) < 4: return
    go, to = sum(map(g, ilk)) / len(ilk), sum(map(t, ilk)) / len(ilk); alan = lambda n, p=0: abs(g(n) - go) < 5.5 + p and -9 - p < t(n) - to < 23 + p; S = set(ilk); yeni = list(ilk)
    while yeni:
        x, y = yeni.pop()
        for a, c in ((a, c) for a in range(-2, 3) for c in range(-2, 3)):
            n = (x + a, y + c)
            if n in P and n not in S and L[n] in ("onluk", "pantolon", "kilic") and max(P[n]) >= 82 and kr(P[n]) < .2 and alan(n): S.add(n); yeni.append(n)
    for n in S: L[n] = "kilic"
    for x, y in list(S):
        for a, c in N8:
            n = (x + a, y + c)
            if n in P and L[n] in ("onluk", "pantolon") and max(P[n]) <= 50 and alan(n, 2): L[n] = "kilic"
    for q in obek([n for n, k in L.items() if k == "onluk" and alan(n, 4)]):      # siperle zemin arasında kalan kırıntı
        if len(q) < 14 and not any(L.get((x + a, y + c)) == "onluk" and (x + a, y + c) not in q for x, y in q for a, c in N8): L.update(dict.fromkeys(q, "kilic"))


def aski(P, L, J):
    """Önlüğün omuz askısı kahve kumaşın üstünde renksiz gri bir şerittir. Kolda ve gömlekte kalan parçası önlüğe geçer; kalırsa boyada kareden kareye kırmızı lacivert değişir (koşuda kesintisiz lacivert)"""
    o = J["omuz"]; KUM = ("gomlek", "kol", "uzak_kol"); el = lambda n: any(parca(n, J[a]["dirsek"], J[a]["el"])[0] < 16 or (lambda p, t: p < 15 and t > .55)(*parca(n, J[a]["omuz"], J[a]["dirsek"])) for a in "yu")
    S = {n for n, t in L.items() if t in KUM and math.dist(n, o) < 48 and kr(P[n]) < .2 and 44 < max(P[n]) < 100 and not el(n)}; Y = set()
    for g in obek(S):
        if len(g) >= 8 or sum(L.get((x + a, y + e)) == "onluk" for x, y in g for a, e in N8) >= 2: Y.update(g)
    for _ in range(2): Y |= {n for n, t in L.items() if t in KUM and n not in Y and max(P[n]) < 80 and math.dist(n, o) < 50 and sum((n[0] + a, n[1] + e) in Y for a, e in N8) >= 3}
    for x, y in list(Y):
        for a, e in N4:
            n = (x + a, y + e)
            if n in P and L[n] in KUM and max(P[n]) <= 57: Y.add(n)
    L.update(dict.fromkeys(Y, "onluk"))


def etek(P, L, J):
    """Eteğin sol kenarı pantolon sanılmış: önlükten başlar, renksiz gride yürür (pantolonun en renksiz tonu .23)"""
    q = [n for n, t in L.items() if t == "onluk" and n[1] > J["kalca"][1]]
    for x, y in q:
        for a, e in N8:
            n = (x + a, y + e)
            if n in P and L[n] == "pantolon" and kr(P[n]) < .2 and max(P[n]) >= 26: L[n] = "onluk"; q.append(n)


def kin_ucu(P, L, J, topuz, uc):
    """Kının ucundaki demirin alt kenarı altındaki bacağa yazılmış; kınla zemin arasında kalan koyu çizgi de kınındır"""
    def arada(n):
        x, y = n; a = next((k for k in range(1, 9) if L.get((x, y - k)) not in ("pantolon", "cizme")), 0); b = next((k for k in range(1, 6) if L.get((x, y + k)) not in ("pantolon", "cizme")), 0); return a and b and L.get((x, y - a)) == "kin" and (x, y + b) not in P
    L.update(dict.fromkeys([n for n, t in L.items() if t in ("pantolon", "cizme") and n[0] < J["kalca"][0] - 22 and parca(n, topuz, uc)[0] < 14 and arada(n)], "kin"))
    q = [n for n, t in L.items() if t in ("pantolon", "cizme") and kr(P[n]) < .2 and max(P[n]) >= 52 and math.dist(n, uc) < 44 and parca(n, topuz, uc)[0] < 12 and any(L.get((n[0] + a, n[1] + e)) == "kin" for a, e in R2N)]
    L.update(dict.fromkeys(q, "kin"))
    for x, y in q:
        for a, e in N4:
            n = (x + a, y + e)
            if n in P and L[n] in ("pantolon", "cizme") and max(P[n]) <= 45: L[n] = "kin"


def hale(P, L, kor, r=10.4):
    """Korun katmanı koşudaki kadar olsun: ışıklı kumaşa taşan yeri kumaşa döner (boyada korun çevresinde kahve halka kalıyordu)"""
    q = {n for n, t in L.items() if t == "kor" and math.dist(n, kor) > r}
    for _ in range(20):
        for n in sorted(q):
            v = [L[(n[0] + a, n[1] + e)] for a, e in N8 if (n[0] + a, n[1] + e) in P and (n[0] + a, n[1] + e) not in q]; v = [t for t in v if t in ("gomlek", "uzak_kol", "onluk", "kol")]
            if v: L[n] = max(sorted(set(v)), key=v.count); q.discard(n)


def etiket(ad, i, P):
    J = eklem(ad, i, P); u, t, tg = uclar(ad)[i]; uc = (J["kalca"][0] + u[0], J["kalca"][1] + u[1]); topuz = (J["kalca"][0] + t[0], J["kalca"][1] + t[1]); kor = bul_kor(P, J, kol_alani(J["y"], (12, 10, 12))); L, koyu, kolg = tohum(ad, i, P, J, kor, topuz, uc, tg); L = K.yay(P, L, koyu)
    for n in P.keys() - L.keys(): L[n] = "pantolon"
    sabit = {"kol", "uzak_kol", "bas", "kor", "kilic", "kin"}
    for _ in range(3):
        for (x, y), t in list(L.items()):
            if t in sabit: continue
            v = [L.get((x + a, y + e)) for a, e in R2N]; v = [q for q in v if q and q not in sabit]
            if v:
                m = max(sorted(set(v)), key=v.count)
                if m != t and v.count(m) >= 2 * v.count(t) + 3: L[(x, y)] = m
    on = {}                                                     # koyu çizgi: yanındaki en öndeki parçanın (kılıca ve kora geçmez)
    for x, y in koyu:
        if L[(x, y)] in ("kor", "kilic"): continue
        v = [L[(x + a, y + e)] for a, e in N8 if (x + a, y + e) in P and (x + a, y + e) not in koyu and L[(x + a, y + e)] not in ("kor", "kilic")]
        if v: on[(x, y)] = max(v, key=Z.get)
    L.update(on); K.ada(P, L, (("pantolon", 2, 260), ("onluk", 1, 40), ("cizme", 2, 300), ("gomlek", 2, 60), ("kusak", 2, 60), ("kin", 1, 60), ("uzak_kol", 1, 40), ("kol", 1, 90), ("bas", 1, 60), ("kilic", 2, 10)))
    h = J["kalca"]; diz = max(J[a]["diz"][1] for a in "yu")
    uzak_ = [n for n, t in L.items() if t == "kin" and (parca(n, topuz, uc)[0] > 10 or n[0] > h[0] - 12)]
    for n in uzak_: L[n] = "pantolon"
    for g in obek([n for n, t in L.items() if t == "onluk"]):
        if ort(g)[1] > diz + 12: L.update(dict.fromkeys(g, "cizme"))
    K.ada(P, L, (("pantolon", 2, 40), ("kin", 1, 60)))
    for n in kolg:                                              # yenin geniş kenarı: kumaş kahvesi önlük olamaz
        if L.get(n) == "onluk" and kr(P[n]) >= .24 and sm(P[n]) > 130: L[n] = "kol"
    for j, g in enumerate(obek([n for n, t in L.items() if t == "onluk" and n[1] > h[1]])):      # dizdeki ve kuşağın ardındaki gri kırıntı önlük değil
        if j and (ort(g)[0] > h[0] + 10 or ort(g)[1] > h[1] + 22): L.update(dict.fromkeys(g, "pantolon"))
    for n in [n for n, t in L.items() if t == "pantolon" and n[0] < h[0] - 22 and parca(n, topuz, uc)[0] < 11 and min(parca(n, J[a]["kalca"], J[a]["diz"])[0] for a in "yu") > 15]: L[n] = "kin"
    if i not in UZAK_YOK[ad]:                                   # uzak kolun dış çizgisi: kolun hemen yanındaki koyu kırıntı
        uz_ = kol_alani(J["u"], (18, 15, 18))
        for g in obek([n for n, t in L.items() if t in ("onluk", "pantolon", "kusak", "gomlek") and n in uz_ and n in koyu]):
            if sum(L.get((x + a, y + e)) == "uzak_kol" for x, y in g for a, e in N8) > .5 * len(g) and sum((x + a, y + e) not in P for x, y in g for a, e in N8) > .5 * len(g): L.update(dict.fromkeys(g, "uzak_kol"))
    if tg: siper(P, L, topuz, uc)
    aski(P, L, J); kin_ucu(P, L, J, topuz, uc)
    if kor: hale(P, L, kor)
    if ad == "yay" and i < 10:                                  # gövde öne uzanınca göğüslüğün alt ucu kalça çizgisinin altına iner: pantolon değil
        L.update({n: "onluk" for n, t in L.items() if t == "pantolon" and 14 < n[0] - h[0] < 52 and -14 < n[1] - h[1] < 14}); etek(P, L, J)
    for q, kim, neye, r in YER[ad].get(i, []):
        for n in O.poly(q):
            if n in P and L[n] in kim and RENKLER[r](P[n]): L[n] = neye
    y = [n for n, c in P.items() if L[n] == "bas" and ten(c) and n[1] < J["bas"][1] + 28 and n[0] > J["bas"][0] - 6]; cene = max(q for _, q in y); burun = max(q for q, e in y if e > cene - 24)
    yuz = O.poly([(burun - 26, cene - 28), (burun - 2, cene - 31), (burun + 2, cene - 28), (burun + 2, cene + 2), (burun - 22, cene + 2), (burun - 28, cene - 10)]); return L, yuz, kor, J, tg and topuz, uc


def kare(ad, i):
    P = pikseller(ad, i); L, yuz, kor, J, topuz, uc = etiket(ad, i, P); k = {t: {} for t in SIRA}
    for n, t in L.items(): k[t][n] = P[n]
    k["yuz"] = {n: c for n, c in k["bas"].items() if n in yuz}
    for t in ("gomlek", "onluk", "pantolon"):
        c = sorted((c for c in k[t].values() if sm(c) > 76), key=sm); u = {n for n, e in L.items() if Z[e] > Z[t]}
        if c: k[t].update({n: c[len(c) // 2] for n in O.arada(k[t], u)})
    top = Image.new("RGBA", (W, H)); asil = Image.new("RGBA", (W, H)); z = asil.load(); im = {}
    for n, c in P.items(): z[n] = c + (255,)
    for t in SIRA:
        j = Image.new("RGBA", (W, H)); z = j.load()
        for n, c in k[t].items(): z[n] = c + (255,)
        im[t] = j; top.alpha_composite(j)
    assert top.tobytes() == asil.tobytes(), (ad, i, "katmanlar kareyle aynı değil")
    return im | {"birlikte": top}, L, kor, J, topuz, uc


def etiket_resmi(ad, R, cikti, b=1, sut=9, pay=8):
    N = list(R); kut = {i: R[i][0]["birlikte"].getbbox() for i in N}; w = max(k[2] - k[0] for k in kut.values()) + 2 * pay; h = max(k[3] - k[1] for k in kut.values()) + 2 * pay; sut = min(sut, len(N)); p = Image.new("RGB", (sut * w * b, -(-len(N) // sut) * 2 * h * b), (90, 140, 150)); d = ImageDraw.Draw(p)
    for s, i in enumerate(N):
        e = Image.new("RGBA", (W, H)); z = e.load(); y = R[i][0]["yuz"].load(); k = (kut[i][0] - pay, kut[i][1] - pay); X, Yy = s % sut * w * b, s // sut * 2 * h * b
        for q, t in R[i][1].items(): z[q] = K.RENK["yuz" if t == "bas" and y[q][3] else t] + (255,)
        for g, m in enumerate((R[i][0]["birlikte"], e)): m = m.crop((*k, k[0] + w, k[1] + h)).resize((w * b, h * b), Image.NEAREST); p.paste(m, (X, Yy + g * h * b), m)
        for m, r in [(R[i][3][a][t], "white" if a == "y" else "black") for a in "yu" for t in ("omuz", "dirsek", "el", "diz", "bilek")] + [(R[i][4], "red"), (R[i][5], "red")]:
            if m: x_, y_ = X + (m[0] - k[0]) * b, Yy + (h + m[1] - k[1]) * b; d.ellipse((x_ - 2, y_ - 2, x_ + 2, y_ + 2), outline=r)
        d.text((X + 4, Yy + 2), f"{ad} {i} sol üst {k}", fill="white")
    p.save(cikti); print(cikti, p.size)


if __name__ == "__main__":
    ad = sys.argv[1]; sec = [int(a) for a in sys.argv[2:] if a.isdigit()]; D = f"{A}/demirci_sicrayis_{ad}_katman"; R = {}
    for i in sec or range(Y.KARE): R[i] = kare(ad, i); print(ad, i, {t: sum(1 for e in R[i][1].values() if e == t) for t in SIRA if t not in ("yuz", "namlu")}, flush=True)
    if sec: etiket_resmi(ad, R, next((a for a in sys.argv if a.endswith(".png")), f"{A}/demirci_sicrayis_{ad}_etiket_sinama.png"), next((int(a[1:]) for a in sys.argv if a[0] == "x" and a[1:].isdigit()), 2), 5); sys.exit()
    etiket_resmi(ad, R, f"{A}/demirci_sicrayis_{ad}_etiket.png")
    if "etiket" in sys.argv: sys.exit()
    for i in R:
        for t, j in R[i][0].items(): os.makedirs(f"{D}/{t}", exist_ok=True); j.save(f"{D}/{t}/{i:02d}.png")
    json.dump({"sira": SIRA, "video": "demirci_sicrayis_v1.mp4", "video_kareleri": SEC[ad], "dizi": list(range(Y.KARE)), "ms": [17] * Y.KARE, "ayak": KOK, "kor": [R[i][2] and [round(v, 1) for v in R[i][2]] for i in R],
               "not": "döngü yok; 0. kare tuşa basılan an (oyun onu 35 ms dondurur). Kor yakın kolun arkasındaysa kor: null"}, open(f"{D}/klip.json", "w", encoding="utf-8"), indent=1, ensure_ascii=False); print(D)
