"""Yeni koşunun 38 karesini 13 katmana ayırır. Katmanlar üst üste gelince kare birebir aynıdır; denetlenir. Kareye hiçbir şey eklenmez, silinmez.

Sınırlar elle çizilmedi: video mankeni izlediği için her karenin eklemleri bilinir (demirci_kosu3_manken.eklem). Eklemden ve renkten tohum atılır; tohumlar aynı renkli komşuya yayılır, koyu çizgide durur.
Koyu çizgi yanındaki en öndeki parçanın olur. Üst katmanın örttüğü yer katmanın kendi orta rengiyle dolar; tam giyimde görünmez.
Çıktı: demirci_kosu3_katman/<katman>/NN.png, birlikte/, klip.json, demirci_kosu3_etiket.png (denetim resmi). Tek işlemle çalışır.
Çalıştır (anim klasöründe):  python tools/demirci_kosu3_katman.py [etiket: yalnız denetim resmi] [kare numaraları] [xN: büyütme] [çıktı.png]
"""
import heapq, json, math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image, ImageDraw
import demirci_ortak as O
import demirci_kosu3_manken as M
from demirci_ortak import N4, N8, R2N, sm, kr
from demirci_kosu3_kare import A, W, H, KOK, TUR, KALCA_X, S, YER, TABAN
O.W, O.H = W, H; KARE = f"{A}/demirci_kosu3_kare"; D = f"{A}/demirci_kosu3_katman"
SIRA = ["uzak_kol", "kin", "cizme", "pantolon", "bas", "yuz", "gomlek", "onluk", "kilic", "namlu", "kusak", "kor", "kol"]; Z = {t: i for i, t in enumerate(SIRA)}
B = M.BOY / M.KENAR * 640 / S; YERC = KOK[1] - (TABAN - YER) / S          # bir boy kaç piksel; taban çizgisinin tuvaldeki yeri
POZ0 = 55                                                       # 0. karenin mankendeki karesi (video 43'ten sonra bir kare ileride)
UC = [(-74, 52), (-75, 49), (-77, 46), (-80, 43), (-82, 37), (-83, 35), (-82, 34), (-81, 36), (-80, 41), (-78, 45), (-77, 48), (-75, 48), (-76, 51), (-76, 50), (-77, 49), (-78, 49), (-79, 47), (-81, 44), (-83, 42), (-83, 41),
      (-84, 39), (-85, 33), (-88, 27), (-88, 23), (-89, 22), (-88, 18), (-88, 20), (-86, 21), (-86, 27), (-84, 33), (-82, 39), (-79, 43), (-77, 48), (-74, 52), (-72, 54), (-71, 53), (-73, 54), (-74, 55)]      # kının ucu, kalçaya göre
KLIP = json.load(open(f"{KARE}/klip.json"))
al = lambda c: c[0] > 2.05 * c[1] and c[0] > 88                 # kuşağın kırmızısı
gri = lambda c: kr(c) < .20                                     # önlük, askı, demir; pantolonun en renksiz tonu .23
ten = lambda c: c[0] > 170 and c[0] - c[2] > 48


def eklem(i):
    J = M.eklem(M.poz(POZ0 + i)); k = KLIP[i]["kay"]; P = lambda c: (KALCA_X + k + c[0] * B, YERC - c[1] * B); o = {a: {b: P(v) for b, v in J[a].items() if b != "g"} for a in "yu"}
    return o | {b: P(J[b]) for b in ("omuz", "kalca", "bas")}


def parca(p, a, b):
    """Noktanın doğru parçasına uzaklığı ve parçadaki yeri (0..1 dışı da olur)."""
    ux, uy = b[0] - a[0], b[1] - a[1]; t = ((p[0] - a[0]) * ux + (p[1] - a[1]) * uy) / (ux * ux + uy * uy); s = max(0, min(1, t)); return math.hypot(p[0] - a[0] - ux * s, p[1] - a[1] - uy * s), t


def bul_kor(P, J):
    o = J["omuz"]; k = [q for q, c in P.items() if 12 < q[0] - o[0] < 32 and 8 < q[1] - o[1] < 26 and c[0] > 225 and c[1] > 120 and c[0] - c[2] > 120]
    return (sum(x for x, _ in k) / len(k), sum(y for _, y in k) / len(k)) if len(k) > 9 else None


def bul_topuz(P, J, kol):
    """Topuzun orta yüksekliği (kalçaya göre); elin arkasındaysa None"""
    h = J["kalca"]; k = [y for (x, y), c in P.items() if 38 <= x - h[0] <= 47 and -22 < y - h[1] < 8 and kr(c) < .2 and sm(c) > 280 and (x, y) not in kol]
    return sum(k) / len(k) - h[1] if len(k) > 14 else None


def kol_alani(J, a, r):
    j = J[a]; q = set(); X = [j[t][0] for t in ("omuz", "dirsek", "el")]; Y = [j[t][1] for t in ("omuz", "dirsek", "el")]
    for x in range(int(min(X)) - 22, int(max(X)) + 23):
        for y in range(int(min(Y)) - 22, int(max(Y)) + 23):
            if parca((x, y), j["omuz"], j["dirsek"])[0] < r[0] or parca((x, y), j["dirsek"], j["el"])[0] < r[1] or math.dist((x, y), j["el"]) < r[2]: q.add((x, y))
    return q


def tohum(i, P, J, kor, topuz):
    h, o, b = J["kalca"], J["omuz"], J["bas"]; g = lambda q: [(x + h[0], y + h[1]) for x, y in q]; L = {}; koyu = set()
    kol = kol_alani(J, "y", (10, 9, 10)); kolg = kol_alani(J, "y", (17, 14, 15)); uzak = kol_alani(J, "u", (14, 9, 12))
    govde = O.poly([(o[0] - 17, o[1] - 14), (o[0] + 14, o[1] - 14), (o[0] + 27, o[1] + 4), (o[0] + 27, o[1] + 22), (h[0] + 24, h[1] - 16), (h[0] + 20, h[1]), (h[0] - 17, h[1] - 4), (h[0] - 22, h[1] - 20), (o[0] - 27, o[1] + 26)])
    kabza = O.poly([(x, y + topuz + 11) for x, y in g([(21, -9), (27, -11), (38, -18), (47, -18), (48, -5), (40, -1), (29, 7), (22, 5)])]); topuz_ = (h[0] + 42, h[1] + topuz); balcak = (h[0] + 24, h[1] + topuz + 6); uc = (h[0] + UC[i][0], h[1] + UC[i][1]); kin0 = (h[0] - 12, h[1] + 12)
    diz = max(J[a]["diz"][1] for a in "yu"); etek = O.poly(g([(-22, -4), (-10, 4), (-14, 26), (-38, 30), (-38, 16)]))
    for n, c in P.items():
        x, y = n; l = sm(c); k = kr(c); dx, dy = x - b[0], y - b[1]
        if kor and n not in kolg and (math.dist(n, kor) < 5 or math.dist(n, kor) < 9.5 and c[0] > 130 and c[0] > 1.5 * c[1]): L[n] = "kor"; continue
        if abs(dx) < 38 and dy < 27 and not (dy > 14 and dx < 12 and k > .28 and l > 120 and not ten(c)) and n not in kol:                 # saç, yüz, alın bağı
            if dy < 14 or ten(c) or l < 110 and k < .4 and dy < 22: L[n] = "bas"
            elif l < 76: koyu.add(n)
            continue
        if ten(c) and -14 < dx < 16 and 14 < dy < 40 and n not in kolg: L[n] = "bas"; continue             # boyun
        if n in kabza and not ten(c) and not al(c):             # topuz, sapın koyu yeri, balçağın gümüşü; gerisi önlüğün üstüdür
            t = math.dist(n, topuz_)
            if t < 5.5 and gri(c) and (l > 190 or n not in kolg) or n not in kolg and (parca(n, topuz_, balcak)[0] < 5 and l < 112 or gri(c) and l > 250 and math.dist(n, balcak) < 9): L[n] = "kilic"; continue
        if ten(c) and c[0] < 1.5 * c[1] and dy > 40 and n not in kol:       # elin zarfından taşan parmak; kuşağın turuncusu değil. Uzak el gövdenin ardındaysa aranmaz
            u, v = math.dist(n, J["y"]["el"]), math.dist(n, J["u"]["el"]) if J["u"]["el"][0] > h[0] + 12 else 99
            if min(u, v) < 22: L[n] = "kol" if u <= v else "uzak_kol"; continue
        if n in kol: L[n] = "kol"; continue
        if n in uzak and n not in govde and n not in kolg and not al(c) and not (h[0] - 17 < x < h[0] + 23 and h[1] - 16 < y): L[n] = "uzak_kol"; continue
        if l < 76: koyu.add(n); continue
        if n in kolg: continue                                  # kolun kenarı: yayılma karar verir
        if al(c) and -92 < x - h[0] < 32 and -32 < y - h[1] < 76: L[n] = "kusak"; continue
        if n in etek and l > 185 and k > .28: L[n] = "gomlek"; continue
        if x < h[0] - 14 and parca(n, kin0, uc)[0] < 5 and y < uc[1] + 8 and c[0] > 1.5 * c[1]: L[n] = "kin"; continue
        if gri(c) and l > 96 and (n in govde if y < h[1] - 12 else x > h[0] - 24 and y < diz + 14): L[n] = "onluk"; continue
        if k > .22 and y > h[1] - 6:
            for a in "yu":                                      # öndeki (yakın) bacak önce; dizin üstü pantolon, altı çizme
                j = J[a]; d, t = parca(n, j["diz"], j["bilek"]); e, u = parca(n, j["kalca"], j["diz"])
                if d < 16 and t > .42 or parca(n, j["topuk"], j["burun"])[0] < 15:
                    if c[0] > 1.5 * c[1]: L[n] = "cizme"
                    break
                if e < 17 and u > .2 or d < 22 and t < .40:
                    f = J["u"]; r, v = parca(n, f["diz"], f["bilek"])
                    if a == "y" and c[0] > 1.55 * c[1] and (r < 12 and v > .45 or parca(n, f["topuk"], f["burun"])[0] < 14): L[n] = "cizme"      # yakın dizin yanından görünen uzak çizme
                    elif c[0] < 1.62 * c[1] or l < 110: L[n] = "pantolon"
                    break
        if n in L: continue
        if n in govde and k > .27 and y < h[1] - 14: L[n] = "gomlek"
    return L, koyu, kolg


def yay(P, L, koyu):
    """Tohumlar komşudan komşuya yayılır; renk değiştikçe ve koyudan geçerken pahalıdır, sınır böylece çizgiye oturur."""
    H_ = [(0, q) for q in L]; heapq.heapify(H_); mal = dict.fromkeys(L, 0)
    while H_:
        m, q = heapq.heappop(H_)
        if m > mal[q]: continue
        c = P[q]
        for a, e in N4:
            n = (q[0] + a, q[1] + e)
            if n not in P: continue
            d = P[n]; y = m + 1 + sum(abs(u - v) for u, v in zip(c, d)) / 12 + (14 if n in koyu else 0)
            if n not in mal or y < mal[n]:
                if n in mal and mal[n] == 0: continue
                mal[n] = y; L[n] = L[q]; heapq.heappush(H_, (y, n))
    return L


def ada(P, L, kurallar):
    for t, kal, en in kurallar:                                 # ada gibi kalan küçük yama komşusuna geçer
        kalan = {n for n, q in L.items() if q == t}; ob = []
        while kalan:
            g = [kalan.pop()]
            for x, y in g:
                for a, e in N8:
                    if (x + a, y + e) in kalan: kalan.remove((x + a, y + e)); g.append((x + a, y + e))
            ob.append(g)
        for g in sorted(ob, key=len, reverse=True)[kal:]:
            v = [L.get((x + a, y + e)) for x, y in g for a, e in N4]; v = [q for q in v if q and q != t]
            if t == "pantolon" and len(g) > 60 and sorted(kr(P[n]) for n in g)[len(g) // 2] > .22: continue       # önlüğün altından görünen diz
            if len(g) < en and v: m = max(sorted(set(v)), key=v.count); L.update({n: m for n in g})


def etiket(i, P, topuz):
    J = eklem(i); kor = bul_kor(P, J); L, koyu, kolg = tohum(i, P, J, kor, topuz); L = yay(P, L, koyu)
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
    L.update(on); ada(P, L, (("pantolon", 2, 260), ("onluk", 1, 40), ("cizme", 2, 400), ("gomlek", 2, 60), ("kusak", 2, 60), ("kin", 1, 80), ("uzak_kol", 1, 40), ("kol", 1, 90), ("bas", 1, 60), ("kilic", 2, 10)))
    k = {n for n, t in L.items() if t == "kin"}; ic = {(x, y) for x, y in k if all((x + a, y + e) in k for a, e in N8)}; at = k - {(x + a, y + e) for x, y in ic for a, e in N8 + [(0, 0)]}
    while at:                                                   # kının ağzında 3 pikselden ince kalan kırıntı pantolonundur: kın orada bacağın ardında
        v = {n: [q for q in (L.get((n[0] + a, n[1] + e)) for a, e in N8) if q and q != "kin"] for n in at}; v = {n: max(sorted(set(q)), key=q.count) for n, q in v.items() if q}
        if not v: break
        L.update(v); at -= v.keys()
    ada(P, L, (("kin", 1, 80),))
    y = [n for n, c in P.items() if L[n] == "bas" and ten(c) and n[1] < J["bas"][1] + 28 and n[0] > J["bas"][0] - 6]; cene = max(q for _, q in y); burun = max(q for q, e in y if e > cene - 24)
    yuz = O.poly([(burun - 26, cene - 28), (burun - 2, cene - 31), (burun + 2, cene - 28), (burun + 2, cene + 2), (burun - 22, cene + 2), (burun - 28, cene - 10)])
    return L, yuz, kor


def onar(i, P, L, J):
    """Tohumun ve yayılmanın şaştığı, boyada leke olarak görünen yerler. Yalnız etiket değişir, kare değişmez."""
    h, o = J["kalca"], J["omuz"]; kirmizi = lambda c: c[0] >= 85 and c[0] > 2 * c[1]; fark = lambda a, b: sum(abs(u - v) for u, v in zip(a, b))
    def dol(q, uy, t):                                          # q'dan başlayıp uy() olan komşulara yayılır
        q = list(q)
        for x, y in q:
            for a, e in N8:
                n = (x + a, y + e)
                if n in P and L[n] != t and uy(n, (x, y)): L[n] = t; q.append(n)
    # gömleğin etek ucu uzak elin önündedir: aynı renkle süren bölge ve onu çeviren çizgi gömleğin
    etek = [n for n, t in L.items() if t == "gomlek" and n[0] < h[0] - 6 and h[1] - 4 < n[1] < h[1] + 34 and sm(P[n]) > 124] + [n for n in ETEK.get(i, ())]
    dol(etek, lambda n, m: L[n] in ("uzak_kol", "kol", "kin") and n[1] > h[1] - 12 and n[0] < h[0] and (sm(P[n]) > 124 or n[1] > h[1] and sm(P[n]) > 100) and fark(P[n], P[m]) < 46 and not kirmizi(P[n]) and P[n][0] < 118 and (L[n] == "uzak_kol" or i in ETEK), "gomlek") if etek else None
    g = {n for n, t in L.items() if t == "gomlek" and n[0] < h[0] and n[1] > h[1] - 12 and sm(P[n]) > 100}
    for n in [n for n, t in L.items() if t in ("uzak_kol", "kol") and sm(P[n]) <= 100 and n[0] < h[0] and n[1] > h[1] - 12 and (t == "uzak_kol" or i in ETEK)]:
        if any((n[0] + a, n[1] + e) in g for a, e in N8): L[n] = "gomlek"
    # kuşağın kırmızısı kola ve pantolona taşmış
    turuncu = lambda c: c[0] >= 140 and c[0] - c[2] > .535 * c[0] or c[0] >= 60 and c[0] > 4 * c[1]
    dol([n for n, t in L.items() if t == "kusak"], lambda n, m: L[n] in ("kol", "uzak_kol", "pantolon") and (kirmizi(P[n]) and (L[n] == "pantolon" or n[1] < h[1] + 12) or L[n] == "pantolon" and P[n][0] > 108 or L[n] == "kol" and turuncu(P[n]) and h[1] - 16 < n[1] < h[1] + 12 and abs(n[0] - h[0]) < 34), "kusak")
    k = {n for n, t in L.items() if t in ("kol", "uzak_kol") and kirmizi(P[n]) and h[0] - 34 < n[0] < h[0] + 18 and h[1] - 26 < n[1] < h[1] + 12}
    while k:
        g = [k.pop()]
        for x, y in g:
            for a, e in N8:
                if (x + a, y + e) in k: k.remove((x + a, y + e)); g.append((x + a, y + e))
        if len(g) >= 12: L.update(dict.fromkeys(g, "kusak"))
    # önlüğün grisi uzak kola, uzak omzun kopuk parçası, korun çevresindeki kumaş
    dol([n for n, t in L.items() if t == "onluk"], lambda n, m: L[n] == "uzak_kol" and gri(P[n]) and sm(P[n]) > 86, "onluk")
    kum = lambda c: max(c) < 192 and (max(c) - min(c)) < .58 * max(c)
    dol([n for n, t in L.items() if t in ("gomlek", "onluk", "kol")], lambda n, m: L[n] == "kor" and kum(P[n]) and any(L.get((n[0] + a * 4, n[1] + e * 4)) in ("gomlek", "onluk", "kol") for a, e in N8), "gomlek")
    dol([n for n, t in L.items() if t == "kor"], lambda n, m: L[n] in ("kol", "uzak_kol") and (P[n][0] >= 250 or P[n][0] >= 185 and P[n][0] - P[n][2] > .6 * P[n][0]), "kor")     # korun kola kaçmış yarısı
    k = {n for n, t in L.items() if t == "uzak_kol"}
    while k:
        g = [k.pop()]
        for x, y in g:
            for a, e in N8:
                if (x + a, y + e) in k: k.remove((x + a, y + e)); g.append((x + a, y + e))
        if len(g) < 140 and sum(y for _, y in g) / len(g) < o[1] + 16 and min(x for x, _ in g) > o[0]: L.update(dict.fromkeys(g, "gomlek"))
    ada(P, L, (("uzak_kol", 1, 40), ("kol", 1, 90), ("kusak", 2, 12), ("kor", 1, 12), ("pantolon", 1, 24)))
    k = {n for n, t in L.items() if t == "gomlek"}
    while k:                                                    # kuşağın içinde kalmış gömlek beneği
        g = [k.pop()]
        for x, y in g:
            for a, e in N8:
                if (x + a, y + e) in k: k.remove((x + a, y + e)); g.append((x + a, y + e))
        v = [L.get((x + a, y + e)) for x, y in g for a, e in N4 if L.get((x + a, y + e)) != "gomlek"]
        if len(g) < 60 and v.count("kusak") * 3 > len(v): L.update(dict.fromkeys(g, "kusak"))


ETEK = {21: [], 22: [(113, 187)]}                               # etek ucu yakın elin ardında kalmış kareler: içinden bir nokta


def kare(i, topuz):
    q = Image.open(f"{KARE}/{i:02d}.png").convert("RGBA").load(); P = {(x, y): q[x, y][:3] for y in range(H) for x in range(W) if q[x, y][3]}; L, yuz, kor = etiket(i, P, topuz); onar(i, P, L, eklem(i)); K = {t: {} for t in SIRA}
    for n, t in L.items(): K[t][n] = P[n]
    K["yuz"] = {n: c for n, c in K["bas"].items() if n in yuz}
    for t in ("gomlek", "onluk", "pantolon"):
        c = sorted((c for c in K[t].values() if sm(c) > 76), key=sm); u = {n for n, e in L.items() if Z[e] > Z[t]}
        if c: K[t].update({n: c[len(c) // 2] for n in O.arada(K[t], u)})
    top = Image.new("RGBA", (W, H)); asil = Image.new("RGBA", (W, H)); z = asil.load(); im = {}
    for n, c in P.items(): z[n] = c + (255,)
    for t in SIRA:
        j = Image.new("RGBA", (W, H)); z = j.load()
        for n, c in K[t].items(): z[n] = c + (255,)
        im[t] = j; top.alpha_composite(j)
    assert top.tobytes() == asil.tobytes(), (i, "katmanlar kareyle aynı değil")
    return im | {"birlikte": top}, L, kor


def topuzlar():
    """Her karede topuzun yüksekliği; elin arkasında kaldığı karelerde komşu karelerden oranla"""
    T = []
    for i in range(len(TUR)):
        q = Image.open(f"{KARE}/{i:02d}.png").convert("RGBA").load(); P = {(x, y): q[x, y][:3] for y in range(100, 230) for x in range(120, 240) if q[x, y][3]}; J = eklem(i); T.append(bul_topuz(P, J, kol_alani(J, "y", (17, 14, 15))))
    N = len(T); o = []
    for i in range(N):
        if T[i] is not None: o.append(T[i]); continue
        a = next(k for k in range(1, N) if T[(i - k) % N] is not None); b = next(k for k in range(1, N) if T[(i + k) % N] is not None); o.append((T[(i - a) % N] * b + T[(i + b) % N] * a) / (a + b))
    return o


RENK = {"uzak_kol": (90, 200, 255), "kin": (255, 140, 0), "cizme": (140, 90, 40), "pantolon": (100, 160, 60), "bas": (255, 220, 120), "gomlek": (200, 150, 255), "onluk": (110, 110, 110), "kilic": (255, 0, 255), "namlu": (255, 255, 255), "kusak": (220, 30, 30), "kor": (255, 255, 0), "kol": (0, 110, 255), "yuz": (255, 160, 170)}


def etiket_resmi(R, N, cikti, b=1, sut=10):
    kut = (34, 24, 276, 326); w, h = kut[2] - kut[0], kut[3] - kut[1]; sut = min(sut, len(N)); p = Image.new("RGB", (sut * w * b, -(-len(N) // sut) * 2 * h * b), (90, 140, 150)); d = ImageDraw.Draw(p)
    for j, i in enumerate(N):
        e = Image.new("RGBA", (W, H)); z = e.load(); y = R[i][0]["yuz"].load()
        for q, t in R[i][1].items(): z[q] = RENK["yuz" if t == "bas" and y[q][3] else t] + (255,)
        for k, m in enumerate((R[i][0]["birlikte"], e)): m = m.crop(kut).resize((w * b, h * b), Image.NEAREST); p.paste(m, (j % sut * w * b, (j // sut * 2 + k) * h * b), m)
        d.text((j % sut * w * b + 4, j // sut * 2 * h * b + 2), str(i), fill="white")
    p.save(cikti); print(cikti, p.size)


if __name__ == "__main__":
    sec = [int(a) for a in sys.argv[1:] if a.isdigit()]; T = topuzlar(); print("topuz (kalçaya göre)", [round(t, 1) for t in T]); R = {}
    for i in sec or range(len(TUR)): R[i] = kare(i, T[i]); print(i, "kor", R[i][2] and tuple(round(v, 1) for v in R[i][2]), {t: sum(1 for e in R[i][1].values() if e == t) for t in SIRA if t not in ("yuz", "namlu")}, flush=True)
    if sec: etiket_resmi(R, sec, next((a for a in sys.argv if a.endswith(".png")), f"{A}/demirci_kosu3_etiket_sinama.png"), next((int(a[1:]) for a in sys.argv if a[0] == "x" and a[1:].isdigit()), 2), 6); sys.exit()
    etiket_resmi(R, list(R), f"{A}/demirci_kosu3_etiket.png")
    if "etiket" in sys.argv: sys.exit()
    for i in R:
        for t, j in R[i][0].items(): os.makedirs(f"{D}/{t}", exist_ok=True); j.save(f"{D}/{t}/{i:02d}.png")
    json.dump({"sira": SIRA, "video": "demirci_kosu3_v1.mp4", "video_kareleri": TUR, "dizi": list(range(len(TUR))), "ms": [17] * len(TUR), "referans_hiz": 127.5, "birim_kare_basina": round(130 / 60, 4), "ayak": KOK, "kay": [k["kay"] for k in KLIP], "kor": [R[i][2] and [round(v, 1) for v in R[i][2]] for i in R],
               "not": "yola bağlı oynatılır: gövde 2,1667 birim gidince bir çizim ilerler. Kor yakın kolun arkasındaysa kor: null"}, open(f"{D}/klip.json", "w", encoding="utf-8"), indent=1, ensure_ascii=False); print(D)
