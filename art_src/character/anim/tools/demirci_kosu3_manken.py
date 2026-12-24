"""Yeni koşu videosunun hareket örneği: çırağın ölçülerinde gri manken. Yalnız örnek; oyuna girmez. Kredisiz.

Boy = 1 (saç ucundan tabana). Video 24 kare/sn, 86 kare = 3,58 sn, 2,5 kat AĞIR ÇEKİM: 38 kare = 1 tur (iki adım).
Oyunda gerçek hızına döner: saniyede 60 kare, tur 633 ms, saniyede 3,54 boy (130 birim). Ekranın her karesine bir çizim düşer.
Basan ayak yere kilitli: her karede tam 2,167 birim geri gider (oyunda gövdenin bir ekran karesinde aldığı yol). Yerdeki çizgiler de aynı hızla akar.
0-9: eski koşu videosunun 61. karesindeki duruştan (ilk kare resmi) yeni koşuya geçiş; 10-85: koşu, tam 2 tur. Videoda fren yok (Şef'in kararı, 24 Aralık: tek videoda tek hareket).
Topuk freni yalnız hedef filmi için duruyor: poz(n, fren=True), 75-85.
python tools/demirci_kosu3_manken.py [çıktı klasörü]   → 00..85.png, manken_sayfa.png, ölçü yazısı
"""
import math, os, sys
from PIL import Image, ImageDraw

r = math.radians
FPS, KARE, AGIR = 24, 86, 2.5
TUR = 38                                            # bir tur kaç video karesi
V = 130 / 36.75                                     # boy/sn
TC = TUR / FPS / AGIR                               # tur, gerçek süre (sn)
TB = .1455                                          # ayağın yerde kalması (sn)
S = TB / TC
UY, BL, BILEK, TOPUK, BURUN = .245, .205, .045, .040, .105      # uyluk, baldır, bilek yüksekliği, bilekten topuğa ve buruna
GOV, UK, OK_, EL = .255, .160, .140, .030           # kalça-omuz, üst kol, ön kol, yumruk yarıçapı
KY, INIS = .463, .054                               # kalça yüksekliği (orta), gövdenin inip kalkması
ON = .132                                           # basarken bilek kalçanın bu kadar önünde
EGIM = 13.0


def kalca_y(p): return KY - INIS / 2 * math.cos(2 * math.pi * (2 * p - S * .90))


def ayak_noktalari(b, f):
    """b: bilek, f: topuğun kalkışı (derece; + topuk yukarı). Bilek, topuk altı, burun altı"""
    c, s = math.cos(r(f)), math.sin(r(f)); d = lambda x, y: (b[0] + x * c + y * s, b[1] - x * s + y * c)
    return d(-TOPUK, -BILEK), d(BURUN, -BILEK)


def basis(p):
    """Basan ayak: yere göre sabit; önce topuk, sonra düz, sonda burnun üstünde kalkar. (bilek, f)"""
    u = p / S; x = ON - V * p * TC                  # düz basarken bileğin yeri
    if u < .14: f = -7 * (1 - u / .14); hx = x - TOPUK; c, s = math.cos(r(f)), math.sin(r(f)); return (hx + TOPUK * c + BILEK * s, -TOPUK * s + BILEK * c), f
    if u < .40: return (x, BILEK), 0.0
    f = 66 * ((u - .40) / .60) ** 1.45; tx = x + BURUN; c, s = math.cos(r(f)), math.sin(r(f)); return (tx - BURUN * c + BILEK * s, BURUN * s + BILEK * c), f


def ik(h, b):
    dx, dy = b[0] - h[0], b[1] - h[1]; d = min(math.hypot(dx, dy), UY + BL - .0015); a = math.atan2(dx, -dy)
    k = math.acos((UY * UY + d * d - BL * BL) / (2 * UY * d)); q = math.acos((UY * UY + BL * BL - d * d) / (2 * UY * BL)); return math.degrees(a + k), 180 - math.degrees(q)


def legen(p): return .013 * math.cos(2 * math.pi * (p - .87))          # bacak öne giderken kalça eklemi de az öne gelir


def basis_acisi(p):
    b, f = basis(p); u, d = ik((legen(p), kalca_y(p)), b); return u, d, f


def hermit(K, m0, m1, p):
    n = len(K); M = [m0] + [(K[i + 1][1] - K[i - 1][1]) / (K[i + 1][0] - K[i - 1][0]) for i in range(1, n - 1)] + [m1]
    for i in range(n - 1):
        if p <= K[i + 1][0]:
            h = K[i + 1][0] - K[i][0]; t = (p - K[i][0]) / h
            return (2 * t ** 3 - 3 * t * t + 1) * K[i][1] + (t ** 3 - 2 * t * t + t) * h * M[i] + (-2 * t ** 3 + 3 * t * t) * K[i + 1][1] + (t ** 3 - t * t) * h * M[i + 1]
    return K[-1][1]


_t1, _i0 = basis_acisi(S), basis_acisi(0)            # yerden kalkış ve basış açıları: savrulma bunlara bağlanır
UYLUK = [(S, _t1[0]), (.30, -29), (.40, -9), (.50, 17), (.60, 41), (.70, 57), (.78, 61.5), (.87, 54), (.94, 41), (1, _i0[0])]
DIZ = [(S, _t1[1]), (.31, 47), (.41, 90), (.52, 112), (.62, 107), (.72, 82), (.81, 47), (.90, 19), (.95, 20), (1, _i0[1])]
AYAK = [(S, _t1[2]), (.31, 80), (.41, 103), (.52, 98), (.62, 64), (.72, 25), (.82, -8), (.92, -18), (1, _i0[2])]


def bacak_kosu(p):
    p %= 1
    if p < S: return basis_acisi(p)
    return hermit(UYLUK, -160, -170, p), hermit(DIZ, -60, 380, p), hermit(AYAK, 330, 130, p)


def kosu(p):
    """p: yakın bacağın tur evresi. Bütün açılar derece, + öne."""
    q = 2 * math.pi; s = math.cos(q * (p - .87)); sg = math.cos(q * (p - .87) - .35)      # s=+1: yakın bacak en önde → yakın kol en arkada; ön kol biraz gecikir
    return dict(ky=kalca_y(p), kx=0.0, egim=EGIM + 2.5 * math.cos(q * (2 * p - S)), yb=bacak_kosu(p), ub=bacak_kosu(p + .5),
                yo=-.012 - .046 * s, uo=.012 + .046 * s, yk=legen(p), uk=legen(p + .5),
                yko=(-12 - 48 * s, 94 - 15 * sg), uko=(-12 + 48 * s, 94 + 15 * sg), bas=(.047, .140 + .004 * math.cos(q * (2 * p - S * .9))), kafa=-2.0)


# ilk kare: demirci_run_v2 61. kare (yakın bacak önde, uzak bacak arkada, yakın kol geride); eklemler resimden okundu
ILK = dict(ky=.487, kx=0.0, egim=16.0, yb=(32, 13, -33), ub=(-24, 43, 92), yo=-.066, uo=.068, yk=.016, uk=-.016, yko=(-73, 69), uko=(14, 128), bas=(.043, .146), kafa=0.0)
# fren: yakın ayak önde topuktan basar, gövde geriye yaslanır, uzak diz kırılır; sonra doğrulur
FREN1 = dict(ky=.42, kx=0.0, egim=1, yb=(45, 13, -25), ub=(4, 88, 84), yo=-.058, uo=.056, yk=.014, uk=-.012, yko=(-66, 62), uko=(42, 84), bas=(.036, .142), kafa=-3.0)
FREN2 = dict(FREN1, ky=.39, egim=-7, yb=(53, 30, -15), ub=(23, 101, 75), yko=(-72, 42), uko=(56, 58), bas=(.026, .146))
FREN3 = dict(FREN1, ky=.44, egim=3, yb=(27, 27, 0), ub=(-1, 42, 44), yko=(-34, 34), uko=(26, 44), bas=(.020, .148))
DUR = dict(FREN1, ky=.485, egim=3, yb=(13, 9, 0), ub=(-10, 7, 3), yo=-.070, uo=.074, yko=(-12, 14), uko=(10, 18), bas=(.006, .150))


def kar(a, b, w):
    o = {}
    for k in a: o[k] = tuple(x + (y - x) * w for x, y in zip(a[k], b[k])) if isinstance(a[k], tuple) else a[k] + (b[k] - a[k]) * w
    return o | {k: b[k] * w for k in b if k not in a}                     # yalnız yeni turda olan sayılar (omzun inip kalkması) sıfırdan başlar


def yumusak(t): t = max(0.0, min(1.0, t)); return t * t * (3 - 2 * t)


def yere(z):
    """Kalçayı öyle indirir ki en alttaki ayak noktası tam yere değsin (fren)"""
    J = eklem(z); return dict(z, ky=z["ky"] - min(J[a][n][1] for a in "yu" for n in ("topuk", "burun")))


BASAR, F_BAS, F_TOPUK, F_DUR = 4, 75, 80, 85         # yakın ayağın ilk basışı; fren: gövde ayrılır, topuk basar, yer durur
P0 = 1 - BASAR / TUR                                # ilk karenin evresi


def evre(n): return P0 + n / TUR


def yol(n, fren=False):
    """Yerin n. kareye kadar aldığı yol (boy): koşuda sabit hız, frende topuk bastıktan sonra düzgün yavaşlayıp durur"""
    k = V * TC / TUR
    if not fren: return k * n
    f = F_DUR - F_TOPUK; t = max(0, min(f, n - F_TOPUK)); return k * (min(n, F_TOPUK) + t - t * t / (2 * f))


def poz(n, fren=False):
    """n: video karesi (0..85)"""
    if n < F_BAS or not fren:
        k = kosu(evre(n))
        if n >= 10: return k
        z = kar(ILK, k, yumusak(n / 10))            # kollar ve gövde 10 karede, basan bacak basana kadar, uzak bacak 7 karede tura girer
        for ad, son in (("yb", BASAR), ("ub", 7)): w = yumusak(n / son); z[ad] = tuple(a + (b - a) * w for a, b in zip(ILK[ad], k[ad]))
        z["ky"] = ILK["ky"] + (k["ky"] - ILK["ky"]) * yumusak(n / BASAR); return z
    t = n - F_BAS + 1; u = F_TOPUK - F_BAS + 1; f1 = yere(FREN1)
    if t <= u: return kar(kosu(evre(n)), f1, yumusak(t / u))
    return yere(kar(FREN1, FREN2, yumusak((t - u) / 5)))


def eklem(z):
    kx, ky = z["kx"], z["ky"]; J = {}
    for a, k in (("y", "yb"), ("u", "ub")):
        u, d, f = z[k]; h = (kx + z[a + "k"], ky); e = u - d; diz = (h[0] + UY * math.sin(r(u)), h[1] - UY * math.cos(r(u))); b = (diz[0] + BL * math.sin(r(e)), diz[1] - BL * math.cos(r(e))); t, n = ayak_noktalari(b, f); J[a] = dict(kalca=h, diz=diz, bilek=b, topuk=t, burun=n)
    e = z["egim"]; o = (kx + GOV * math.sin(r(e)), ky + GOV * math.cos(r(e))); J["omuz"] = o; J["kalca"] = (kx, ky); J["bas"] = (o[0] + z["bas"][0], o[1] + z["bas"][1]); J["kafa"] = z["kafa"]
    for a, k in (("y", "yko"), ("u", "uko")):
        q, d = z[k]; m = (o[0] + z[a + "o"], o[1] - .012 + z.get(a + "oy", 0.0)); dd = (m[0] + UK * math.sin(r(q)), m[1] - UK * math.cos(r(q))); g = q + d; J[a].update(omuz=m, dirsek=dd, el=(dd[0] + (OK_ + .022) * math.sin(r(g)), dd[1] - (OK_ + .022) * math.cos(r(g))), g=g)
    return J


KENAR, BOY, YER, ORTA = 960, 706, 848, 492          # 960 karelik tuvalde çırağın koşu videosundaki boyu (0. kare), taban çizgisi, kalçanın x'i (resim 40 piksel sağa kaydırıldı)
YESIL, YER_KOYU, CIZGI = (3, 132, 53), (2, 92, 36), (38, 158, 82)      # zemin, yer şeridi (üst kenarı = taban çizgisi), yerdeki işaretler
ARALIK = V * TC / 8                                 # işaretlerin arası (boy): bir turda 8 işaret geçer, desen her turda aynı yere gelir


def yer_ciz(im, n, kenar=KENAR, boy=BOY, yer=YER, orta=ORTA, kat=1):
    """Yer şeridi ve n. karedeki işaretler. İşaretler taban çizgisinin 20 piksel altından başlar: ayağa hiç değmez"""
    d = ImageDraw.Draw(im); K = kenar * kat; y = round(yer * kat); o = boy * kat / BOY; d.rectangle((0, y, K, K), fill=YER_KOYU); p = yol(n) / ARALIK
    for i in range(int(p) - 8, int(p) + 9):
        x = orta * kat + (i - p) * ARALIK * boy * kat; d.rectangle((x - 6 * o, y + 20 * o, x + 6 * o, y + (56 if i % 4 == 0 else 36) * o), fill=CIZGI)


def gogusluk(d, P, J, z, ust, bel, ton, KN):
    """Göğsün ön yüzü (deri göğüslük). Gövde yuvarlak bir boru sayılır: yakın omuz geri gidince göğüs bize döner ve göğüslük genişler, öne gidince kaybolur; belde az döner.
    ust, bel: gövdenin iki ucu (merkez, yarıçap)"""
    (cx, cy), R1 = ust; (bx, by), R0 = bel; u = math.hypot(cx - bx, cy - by); sx, sy = (cx - bx) / u, (cy - by) / u; nx, ny = sy, -sx; don = math.asin(max(-1, min(1, (z["uo"] - z["yo"]) / 2 / .125))); kenar, on = [], []
    for i in range(21):
        t = -.10 + 1.38 * i / 20; w = max(0, min(1, t)); w = w * w * (3 - 2 * w); R = R0 + (R1 - R0) * min(1, t); h = t if t <= 1 else 1
        q = math.sqrt(max(0, 1 - ((t - 1) * u / R1) ** 2)) if t > 1 else 1                            # tepedeki yuvarlak omuz kubbesi
        c = (bx + (cx - bx) * h + sx * max(0, t - 1) * u, by + (cy - by) * h + sy * max(0, t - 1) * u); x = R * q * math.cos(r(50) + don * (.35 + .65 * w)); kenar.append((c[0] + nx * x, c[1] + ny * x)); on.append((c[0] + nx * R * q, c[1] + ny * R * q))
    d.polygon([P(q) for q in kenar + on[::-1]], fill=ton); d.line([P(q) for q in kenar], fill=tuple(round(c * .55) for c in ton), width=max(1, KN // 2), joint="curve"); d.line([P(q) for q in on], fill=tuple(round(c * .38) for c in ton), width=KN, joint="curve")


def ciz(z, zemin=YESIL, kenar=KENAR, boy=BOY, yer=YER, orta=ORTA, kat=2, n=None, kolr=None, onluk=None):
    """Düz gri manken: yakın kol ve bacak açık, uzaktakiler koyu; her parçanın ince koyu kenarı var. zemin=None: saydam; n: kare no verilirse yer şeridi de çizilir; kolr: (yakın, uzak) kol rengi, yalnız gösterme GIF'i için; onluk: göğüslüğün rengi verilirse göğsün önü boyanır ve omuzlarla döner"""
    J = eklem(z); B = boy * kat; im = Image.new("RGBA", (kenar * kat, kenar * kat), tuple(zemin) + (255,) if zemin else (0, 0, 0, 0))
    if n is not None: yer_ciz(im, n, kenar, boy, yer, orta, kat)
    d = ImageDraw.Draw(im); P = lambda c: (orta * kat + c[0] * B, yer * kat - c[1] * B)
    KN = max(2, round(.0055 * B))

    def kapsul(l, ton):                             # l: [(nokta, yarıçap)...] düzgün daralan parça; önce kenar, sonra dolgu, sonra ışık
        for ek, renk, kay in ((KN, tuple(round(c * .38) for c in ton), 0), (0, ton, 0), (None, tuple(min(255, round(c * 1.13)) for c in ton), 1)):
            for (a, ra), (b, rb) in zip(l, l[1:]):
                q = []
                for c, w in ((P(a), ra * B), (P(b), rb * B)):
                    x, y = c
                    if kay: w *= .42; x, y = x + w * .55, y - w * .75
                    else: w += ek
                    d.ellipse((x - w, y - w, x + w, y + w), fill=renk); q.append((x, y, w))
                (x, y, w), (x2, y2, w2) = q; u = math.hypot(x2 - x, y2 - y)
                if u > 1: nx, ny = -(y2 - y) / u, (x2 - x) / u; d.polygon([(x + nx * w, y + ny * w), (x2 + nx * w2, y2 + ny * w2), (x2 - nx * w2, y2 - ny * w2), (x - nx * w, y - ny * w)], fill=renk)

    def ayak(l, ton):
        t, n, b = l["topuk"], l["burun"], l["bilek"]; ux, uy = (n[0] - t[0]) / (TOPUK + BURUN), (n[1] - t[1]) / (TOPUK + BURUN); N = (-uy, ux); g = lambda c, m, k: (c[0] + N[0] * m + ux * k, c[1] + N[1] * m + uy * k)
        kapsul([(g(t, .026, .022), .026), (g(n, .021, -.052), .021), (g(n, .015, -.014), .015)], ton); kapsul([(b, .036), (g(t, .028, .030), .027)], ton)

    def bacak(l, ton): ayak(l, ton); kapsul([(l["diz"], .042), (l["bilek"], .034)], ton); kapsul([(l["kalca"], .060), (l["diz"], .044)], ton)

    def kol(l, ton):
        kapsul([(l["omuz"], .038), (l["dirsek"], .030)], ton); el = l["el"]; dd = l["dirsek"]; w = (dd[0] + (el[0] - dd[0]) * .82, dd[1] + (el[1] - dd[1]) * .82); kapsul([(dd, .031), (w, .024)], ton); kapsul([(el, .031), (el, .031)], ton)
    UZAK, YAKIN, GOVDE = (118, 120, 126), (222, 223, 226), (186, 188, 193)
    kol(J["u"], kolr[1] if kolr else UZAK); bacak(J["u"], UZAK); o, k = J["omuz"], J["kalca"]; bel = (k[0] + (o[0] - k[0]) * .38, k[1] + (o[1] - k[1]) * .38); gen = abs(z["uo"] - z["yo"]) / 2
    kapsul([((o[0], o[1] + .010), .030), ((o[0] + z["bas"][0] * .55, o[1] + .062), .028)], GOVDE); kapsul([((o[0] - .002, o[1] - .042), .070 + gen * .35), (bel, .062), ((k[0], k[1] + .006), .064)], GOVDE)
    if onluk: gogusluk(d, P, J, z, ((o[0] - .002, o[1] - .042), .070 + gen * .35), (bel, .062), onluk, KN)
    x, y = P(J["bas"]); a, b = .088 * B, .096 * B; kc = tuple(round(c * .38) for c in GOVDE)
    d.ellipse((x - a - KN, y - b - KN, x + a + KN, y + b + KN), fill=kc); d.polygon([(x + a * .80, y - b * .10), (x + a * 1.32, y + b * .22), (x + a * .78, y + b * .42)], fill=kc); d.ellipse((x - a, y - b, x + a, y + b), fill=GOVDE); d.polygon([(x + a * .78, y - b * .04), (x + a * 1.20, y + b * .21), (x + a * .74, y + b * .34)], fill=GOVDE)
    d.ellipse((x - a * .10, y - b * .72, x + a * .52, y - b * .10), fill=tuple(min(255, round(c * 1.13)) for c in GOVDE))
    bacak(J["y"], YAKIN); kol(J["y"], kolr[0] if kolr else YAKIN); im = im.convert("RGBa").resize((kenar, kenar), Image.LANCZOS).convert("RGBA"); return im.convert("RGB") if zemin else im


if __name__ == "__main__":
    C = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "demirci_kosu3_manken"); os.makedirs(C, exist_ok=True)
    print("hiz %.2f boy/sn, dakikada %.0f adim, adim %.2f boy, yerde %.0f ms, havada %.0f ms, inip kalkma %.1f px (147 px boyda)" % (V, 120 / TC, V * TC / 2, TB * 1e3, (TC / 2 - TB) * 1e3, INIS * 147)); print("yerden kalkis: uyluk %.0f diz %.0f | basis: uyluk %.0f diz %.0f | en alcak: diz %.0f" % (_t1[0], _t1[1], _i0[0], _i0[1], max(basis_acisi(i / 100 * S)[1] for i in range(101))))
    F = [ciz(poz(n), n=n) for n in range(KARE)]
    for n, f in enumerate(F): f.save(f"{C}/{n:02d}.png")
    w = 190; o = Image.new("RGB", (10 * w, 9 * w), (0, 0, 0)); d = ImageDraw.Draw(o)
    for n, f in enumerate(F): o.paste(f.resize((w, w), Image.LANCZOS), (n % 10 * w, n // 10 * w)); d.text((n % 10 * w + 4, n // 10 * w + 3), str(n), fill=(255, 255, 0))
    o.save(f"{C}/manken_sayfa.png"); print(C)
