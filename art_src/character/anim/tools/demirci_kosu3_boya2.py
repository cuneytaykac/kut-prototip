"""Yeni koşunun YENİ (bölge bölge) boyası. Kredisiz. Oyuna ve ortak boya.py'ye dokunmaz.

Kol: omuzdan dirseğe kumaş al, dirsekten ele deri, dirsekte ve parmakta ten boyanmaz (eklemlerle ve bölgenin parlaklığıyla; öneri sayfasındaki kural, bilekliğin koyu kenarı düzeltilmiş).
Baş: al yalnız alın bağının şeridinde, parlak ön ucuyla birlikte (demirci_boya_bag). Öteki katmanlar bugünkü kural (cirak_kat). Boyadan önce önlüğün askısı ve boyundaki ten kendi katmanına taşınır (demirci_boya_sahip).
python -B tools/demirci_kosu3_boya2.py <ortak not klasörü>
  → demirci_kosu3_al2/<katman>/NN.png, birlikte/  ve  demirci_kosu3_boya_sayfasi.png (38 kare, bugünkü | yeni)
"""
import math, os, sys
sys.dont_write_bytecode = True
NOT = sys.argv[1]; T_ = os.path.dirname(os.path.abspath(__file__)); A = os.path.normpath(T_ + "/.."); sys.argv = ["x", NOT]; sys.path[:0] = [T_]
import demirci_kosu3_boya_onerisi as O
from PIL import Image, ImageDraw
from demirci_boya_bag import bag
from demirci_kosu3_boya import AD, SIRA
from demirci_boya_sahip import duzelt, icinde, BILEK
from kontrast import yazi
K, cirak_kat, T, L_ = O.K, O.cirak_kat, O.T, O.L_
N4, orta = O.N4, O.orta
ELLE = {(13, "uzak_kol"): [((183, 143, 198, 153), .28, "al"), ((177, 157, 188, 171), .42, "ten")], (27, "uzak_kol"): [((182, 142, 194, 151), .28, "al"), ((180, 150, 187, 156), .24, "al"), ((174, 157, 188, 175), .36, "ten")],
        (24, "uzak_kol"): [((194, 130, 204, 139), .36, "al")], (26, "kol"): [((139, 144, 149, 157), .30, "al")], (28, "uzak_kol"): [((183, 148, 190, 154), .28, "al")]}     # (kare, katman): [(kutu ya da çokgen, en az parlaklık, malzeme[, en çok parlaklık])]
ELLE.update({(n, "uzak_kol"): [(BILEK[n], 0, "deri", .31)] for n in (6, 7, 33, 34)}); ELLE[(25, "uzak_kol")] = [((178, 97, 192, 116), 0, "al")]; ELLE[(32, "uzak_kol")] = [((130, 149, 137, 154), .35, "ten")]     # dirseğin hemen altındaki deri kumaş sanılmıştı
ZAYIF = {8: "uzak el bulanık (videoda da)", 9: "uzak el hafif bulanık", 31: "85. kare yerine 47", 32: "86. kare yerine 48"}


def kol(im, j, uzak, elle=()):
    """Önce ten (parlak çekirdek ve kenarı), sonra bölgeler: dirsek teninin omuz yanı kumaş, el yanı deri. elle: [(alan, en az parlaklık, malzeme)], gözle bakılıp düzeltilen yerler."""
    im = im.copy(); p = im.load(); k = im.getbbox()
    if not k: return im
    P = {(x, y): p[x, y][:3] for y in range(k[1], k[3]) for x in range(k[0], k[2]) if p[x, y][3] > 7}; V = {n: max(c) / 255 for n, c in P.items()}; D = {n: (max(c) - min(c)) / max(1, max(c)) for n, c in P.items()}; L = {}

    def yer(n):                                                 # 0 omuz, 1 dirsek, 2 el
        a, u = K.parca(n, j["omuz"], j["dirsek"]); b, w = K.parca(n, j["dirsek"], j["el"]); return min(1, max(0, u)) if a < b else 1 + max(0, w)
    cek, ken = (.575, .50) if uzak else (.79, .45); Y = {n: yer(n) for n in P if V[n] > .42}; g = [n for n in Y if .2 < D[n] < .62 and V[n] > (.46 if Y[n] > 1.45 else cek)]; L.update(dict.fromkeys(g, "ten"))     # kumaşın en açık kıvrımı çekirdek parlaklığına çıkmaz; el yanında deri koyu, eşik düşük
    for _ in range(4): g = [(x + a, y + e) for x, y in g for a, e in N4 if (x + a, y + e) in Y and (x + a, y + e) not in L and V[(x + a, y + e)] > ken and D[(x + a, y + e)] < .62]; L.update(dict.fromkeys(g, "ten"))
    TEN = bolge(set(L), lambda a, b: True); ort = lambda g: (sum(x for x, _ in g) / len(g), sum(y for _, y in g) / len(g)); G = [g for g in TEN if len(g) >= 14 and math.dist(ort(g), j["dirsek"]) < 26]; E = min(G, key=lambda g: math.dist(ort(g), j["dirsek"])) if G else None
    for g in TEN:                                               # ten: dirsekteki bölge ve el; ötekiler kumaşın açık kıvrımı ya da perçin
        if g is not E and (len(g) < 4 or orta([Y[n] for n in g]) < 1.45): [L.pop(n) for n in g]
    E = E and ort(E); bir = lambda a: ((a[0] - E[0]) / math.dist(a, E), (a[1] - E[1]) / math.dist(a, E)); u, f = (bir(j["omuz"]), bir(j["el"])) if E else (0, 0)
    for alan, v, m, *ust in elle:
        if isinstance(alan, list): ic = icinde(alan, im.size)
        else: ic = lambda n, k=alan: k[0] <= n[0] < k[2] and k[1] <= n[1] < k[3]
        L.update({n: m for n in P if ic(n) and v < V[n] <= (ust or [2])[0]})
    for g in bolge({n for n in P if n not in L and V[n] > .165}, lambda a, b: sum(abs(u - v) for u, v in zip(P[a], P[b])) < 26 and (V[a] > .20) == (V[b] > .20)):
        s = orta([yer(n) for n in g]); v = orta([V[n] for n in g]); r = (ort(g)[0] - E[0], ort(g)[1] - E[1]) if E else None; el = s > 1.6 or (r[0] * f[0] + r[1] * f[1] > r[0] * u[0] + r[1] * u[1] if E else s > (.55 if v < .285 else 1.2))
        if len(g) >= 24: L.update(dict.fromkeys(g, "al" if not el or s < 1.6 and v > (.34 if uzak else .37) else "deri"))
    for n in [n for n in P if n not in L and V[n] < .55]:       # iki yanı ten olan çizgi (parmak arası) boyanmaz
        if any(all(any(L.get((n[0] + q * a * h, n[1] + q * e * h)) == "ten" for h in (1, 2, 3)) for q in (1, -1)) for a, e in ((1, 0), (0, 1), (1, 1), (1, -1))): L[n] = "cizgi"
    q = [n for n, t in L.items() if t in ("al", "deri")]        # öteki çizgiler ve kırıntılar yanındaki kumaşın ya da derinin
    for x, y in q:
        for a, e in N4:
            n = (x + a, y + e)
            if n in P and n not in L: L[n] = L[(x, y)]; q.append(n)
    for n, t in L.items():
        if t in ("al", "deri"): p[n] = (T["deri"][min(255, round(L_(P[n]) * 1.35))] if t == "deri" else T["al"][L_(P[n])]) + (255,)
    return im


def bolge(kal, es):
    o = []
    while kal:
        g = [kal.pop()]
        for x, y in g:
            for a, e in N4:
                n = (x + a, y + e)
                if n in kal and es(n, (x, y)): kal.remove(n); g.append(n)
        o.append(g)
    return o


def bas(im):
    im = im.copy(); p = im.load()
    for n in bag(im): p[n] = T["al"][L_(p[n][:3])] + (p[n][3],)
    return im


def kare(n):                                                    # önce yanlış katmanda kalan pikseller (önlüğün askısı, boyundaki ten) gerçek sahibine gider
    J = K.eklem(n); r = {}; H = {t: Image.open(f).convert("RGBA") for t in SIRA for f in (f"{A}/demirci_kosu3_katman/{t}/{n:02d}.png",) if os.path.exists(f)}
    for t, im in duzelt("kosu3", n, H)[0].items():
        r[t] = kol(im, J["y" if t == "kol" else "u"], t == "uzak_kol", ELLE.get((n, t), ())) if t in ("kol", "uzak_kol") else bas(im) if t == "bas" else cirak_kat(AD[t], im) if t in AD else im
    return r


if __name__ == "__main__":
    H = f"{A}/demirci_kosu3_al2"; Y = []
    for n in range(38):
        top = Image.new("RGBA", (K.W, K.H))
        for t, im in kare(n).items(): os.makedirs(f"{H}/{t}", exist_ok=True); im.save(f"{H}/{t}/{n:02d}.png"); top.alpha_composite(im)
        os.makedirs(f"{H}/birlikte", exist_ok=True); top.save(f"{H}/birlikte/{n:02d}.png"); Y.append(top)
    kut = (34, 20, 290, 330); s, kat = 10, 1; w, h = kut[2] - kut[0], kut[3] - kut[1]; b = 26; o = Image.new("RGB", (s * w, 4 * (2 * h + b + 14) + 64), (22, 21, 26)); d = ImageDraw.Draw(o)
    d.text((12, 20), "Yeni koşu, 38 kare: her sırada üstte bugünkü boya (oyundaki kural), altta yeni boya (bölge bölge). Çerçeveli kareler zayıf (yazısı üstünde).", font=yazi(22), fill=(255, 214, 150), anchor="lm"); d.text((12, 46), "Çizim boyu 294 px; oyunda bunun yarısı görünür. Oyuna girmedi.", font=yazi(17), fill=(190, 185, 175), anchor="lm")
    for n in range(38):
        x, y = n % s * w, 64 + n // s * (2 * h + b + 14); z = n in ZAYIF; d.text((x + 6, y + 13), f"{n}" + (f"  {ZAYIF[n]}" if z else ""), font=yazi(15), fill=(255, 140, 110) if z else (220, 215, 205), anchor="lm")
        for q, im in enumerate((Image.open(f"{A}/demirci_kosu3_al/birlikte/{n:02d}.png").convert("RGBA"), Y[n])): p = Image.new("RGB", (w - 2, h - 2), (205, 172, 97)); a = im.crop(kut); p.paste(a, (0, 0), a); o.paste(p, (x, y + b + q * h))
        if z: d.rectangle((x, y + b, x + w - 3, y + b + 2 * h - 3), outline=(255, 110, 80), width=2)
    o.save(f"{A}/demirci_kosu3_boya_sayfasi.png"); print(o.size)
