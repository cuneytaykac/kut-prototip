"""Ağaçtan ve yaydan sıçrayışın gri mankeni: duruşlar ve oyundaki yol. Kredisiz örnek; oyuna girmez.

Zaman birimi oyunun fizik karesi (1/60 sn). n = 0: tuşa basılan kare; oyun onu 35 ms dondurur (kopuş duraklaması), manken yüklenmiş durur.
Yol, oyunun kendi formülüdür (scripts/player/player_leap.gd): ilk 0,16 sn dash hızı (450 birim/sn), sonra 0,1 sn'de 233'e iner; 176 birim, tepe 50 birim, 0,56 sn.
Duruşta kalçanın yeri köke göre yazılır. Değme noktası nesnenin gerilmiş resminden okundu: ip ağaçta (6, 12), yayın kirişi (2,5, 11) biriminde bükülüyor; ayak ilk iki karede oraya basar.
Çırak tuşa nesnenin ortasında basarsa ayak tam ipe oturur; 16 birime kadar uzakta basabildiği için kalan pay koddan giderilir (planda yazılı).
python -B tools/demirci_sicrayis_manken.py <çıktı.png>           → bütün klip kareleri, yan yana
python -B tools/demirci_sicrayis_manken.py --video <klasör> [yay | takla]   → üretilirse yüklenecek manken videosunun 120 karesi (5 sn), sayfası ve yer şeritsiz görünüş resmi; hiçbir yere yüklenmez
"""
import math, os, sys
sys.path[:0] = [os.path.dirname(os.path.abspath(__file__))]
import demirci_kosu3_manken as M
from PIL import Image, ImageDraw

B = 36.75                                           # çırağın boyu (birim); mankenin 1'i
DASH, DASH_SN, YOL, TEPE, SURE, OTUR = 450.0, .16, 176.0, 50.0, .56, .1
KARE = 34                                           # klip: 0..33, kare başına 17 ms


def pay(t, yol=YOL):
    yavas = (yol - DASH * (DASH_SN + OTUR / 2)) / (SURE - DASH_SN - OTUR / 2); a = t - DASH_SN; g = DASH * t
    if a >= OTUR: g = DASH * (DASH_SN + OTUR / 2) + yavas * (a - OTUR / 2)
    elif a > 0: g += (yavas - DASH) * a * a / (2 * OTUR)
    return g / yol


def kok(n, yol=YOL):
    """n. karede kökün, tuşa basılan yere göre yeri (birim; y yukarı). İlk adım aynı karede atılır"""
    s = min(1.0, pay((n + 1) / 60, yol)); return yol * s, 4 * TEPE * s * (1 - s)


def basi(e, ek=0.0):
    """Baş omuza göre: gövde yatınca boyun az doğrulur"""
    a = math.radians(.62 * e); return .018 + .146 * math.sin(a) + ek, .146 * math.cos(a)


# Bileğin yeri, tuşa basılan yere göre (birim): ağaçta yakın ayak, yayda iki ayak ipin üstünde
DEGME = {"agac": (7.6, 12.6), "yay": (4.0, 11.8), "takla": (4.0, 11.8)}
# n: (kalça x, y köke göre birim; gövde eğimi; yakın bacak; uzak bacak; yakın kol; uzak kol; omuzların öne payı yakın, uzak). Bacak: (uyluk, diz, ayak) derece
# "deg": ayak nesnede, "yer": ayak yerde (basılan yerden birim); açıyı ters hesap bulur
AGAC = {0: (3.4, 8.4, 42, ("deg", 60), ("yer", 0, 13.5), (-74, 24), (-52, 34), -.052, -.010),
        1: (1.6, 8.4, 40, ("deg", 78), (30, 62, 16), (-14, 50), (-60, 26), .000, -.030),
        2: (1.2, 9.8, 41, (-42, 6, 92), (62, 90, 14), (66, 38), (-66, 20), .040, -.045),
        4: (1.0, 12.4, 42, (-47, 3, 104), (82, 100, 16), (114, 14), (-70, 16), .052, -.052),
        9: (.4, 15.8, 38, (-45, 10, 106), (80, 94, 14), (124, 10), (-64, 18), .050, -.050),
        13: (0, 17.6, 22, (-26, 66, 100), (74, 66, 8), (98, 28), (-26, 30), .025, -.025),
        17: (0, 18.6, 10, (10, 92, 70), (66, 52, 0), (30, 44), (40, 40), -.010, .012),
        22: (0, 19.0, 12, (42, 74, 26), (62, 60, 4), (-44, 38), (92, 24), -.060, .066),
        27: (0, 18.6, 14, (34, 52, 14), (50, 52, 4), (-58, 30), (90, 16), -.066, .074),
        33: (0, 17.2, 12, (22, 46, 14), (38, 50, 6), (-34, 40), (64, 18), -.066, .074)}
YAY = {0: (.8, 8.0, 54, ("deg", 44), ("deg", 38), (-84, 8), (-72, 10), -.030, -.010),
       1: (-.6, 8.0, 51, ("deg", 66), ("deg", 62), (-76, 6), (-64, 8), -.030, -.010),
       2: (.2, 9.8, 49, (-43, 6, 92), (-39, 8, 88), (-68, 4), (-56, 6), -.030, -.010),
       4: (.4, 12.6, 50, (-48, 2, 110), (-44, 4, 106), (-64, 2), (-50, 4), -.030, -.010),
       9: (.2, 15.6, 45, (-42, 10, 108), (-35, 16, 102), (-58, 6), (-44, 8), -.030, -.010),
       12: (0, 17.0, 44, (34, 104, 60), (52, 108, 50), (6, 48), (20, 48), .010, .020),
       15: (0, 17.6, 46, (88, 138, 34), (100, 140, 30), (44, 62), (56, 62), .020, .030),
       19: (0, 18.3, 42, (82, 132, 34), (95, 135, 28), (42, 58), (55, 58), .010, .030),
       24: (0, 18.8, 22, (56, 88, 24), (70, 84, 10), (4, 48), (72, 38), -.030, .046),
       28: (0, 18.6, 15, (36, 56, 16), (52, 56, 5), (-48, 32), (90, 18), -.064, .072),
       33: (0, 17.2, 12, (22, 46, 14), (38, 50, 6), (-34, 40), (64, 18), -.066, .074)}
DON = {"takla": {9: 0, 11: 30, 23: 350, 25: 360}}     # öne takla (derece)


def ara(a, b, w): return tuple(ara(x, y, w) if isinstance(x, tuple) else x + (y - x) * w for x, y in zip(a, b))


def egri(K, n):
    """Anahtar karelerden yumuşak geçiş; her sayı kendi eğrisinde, taşmaz (Fritsch-Carlson)"""
    k = sorted(K); n = max(k[0], min(k[-1], n)); i = max(j for j in range(len(k)) if k[j] <= n)
    if k[i] == n: return K[k[i]]
    x0, x1 = k[i], k[i + 1]; h = x1 - x0; t = (n - x0) / h

    def bir(y):                                     # y(anahtar) → sayı
        d = (y(x1) - y(x0)) / h; onc = (y(x0) - y(k[i - 1])) / (x0 - k[i - 1]) if i > 0 else d; son = (y(k[i + 2]) - y(x1)) / (k[i + 2] - x1) if i + 2 < len(k) else 0.0
        m0 = 0.0 if onc * d <= 0 else 2 * onc * d / (onc + d); m1 = 0.0 if son * d <= 0 else 2 * son * d / (son + d)
        return (2 * t ** 3 - 3 * t * t + 1) * y(x0) + (t ** 3 - 2 * t * t + t) * h * m0 + (-2 * t ** 3 + 3 * t * t) * y(x1) + (t ** 3 - t * t) * h * m1

    def gez(yol):
        o = K[x0]
        for p in yol: o = o[p]
        if not isinstance(o, tuple):
            def y(a):
                v = K[a]
                for p in yol: v = v[p]
                return v
            return bir(y)
        return tuple(gez(yol + (p,)) for p in range(len(o)))
    return gez(())


def coz(ad, n):
    """Anahtarı mankenin sayılarına çevirir; nesnedeki ayağın bacağını ters hesapla bulur"""
    K = {"agac": AGAC, "yay": YAY, "takla": YAY}[ad]; S = {}
    for a, v in K.items():
        hx, hy = v[0], v[1]; kx, ky = kok(a); v = list(v)
        for j in (3, 4):
            if v[j][0] in ("deg", "yer"):
                dx, dy = DEGME[ad] if v[j][0] == "deg" else (v[j][2], M.BILEK * B); b = ((dx - kx) / B, (dy - ky) / B); u, d = M.ik((hx / B, hy / B), b); v[j] = (u, d, v[j][1])
        S[a] = tuple(v)
    hx, hy, e, yb, ub, yk, uk, yo, uo = egri(S, n)
    return dict(kx=hx / B, ky=hy / B, egim=e, yb=yb, ub=ub, yko=yk, uko=uk, yo=yo, uo=uo, yk=0.0, uk=0.0, bas=basi(e), kafa=0.0)


def donme(ad, n): return egri({a: (float(v),) for a, v in DON[ad].items()}, n)[0] if ad in DON else 0.0


def resim(ad, n, boy=147, kenar=320, orta=160, yer=210, kat=4, **k):
    """n. karenin saydam resmi ve kökün resimdeki yeri"""
    z = coz(ad, n); im = M.ciz(z, None, kenar, boy, yer, orta, kat, **k); a = donme(ad, n)
    if a % 360: J = M.eklem(z); mx, my = (J["kalca"][0] + J["omuz"][0]) / 2 + .05, (J["kalca"][1] + J["omuz"][1]) / 2; im = im.convert("RGBa").rotate(-a, Image.BICUBIC, center=(orta + mx * boy, yer - my * boy)).convert("RGBA")
    return im, (orta, yer)


# --- Üretim için manken videosu: 24 kare/sn, 120 kare, kalça karede sabit ---
KALCA = M.kalca_y(M.evre(0))                         # ilk kare, görünüş resmindeki koşu duruşu: yeri ve boyu koşu videosuyla aynı


def uclar(z): J = M.eklem(z); return [J["y"]["el"], J["u"]["el"], J["y"]["bilek"], J["u"]["bilek"]]


def sabit(z): return dict(z, kx=0.0, ky=KALCA)


def yayil(ad, kare, tab=.8, A=8):
    """Klibin 34 karesini `kare` video karesine yayar: hızlı yerde çok, durgun yerde az kare; el ve ayak hızı her yerde aynı sınırda kalır → [klip yeri]"""
    U = [uclar(sabit(coz(ad, i / A))) for i in range((KARE - 1) * A + 1)]; y = [max(math.dist(p, q) for p, q in zip(a, b)) for a, b in zip(U, U[1:])]; lo, hi = 1e-4, 1.0
    for _ in range(60): v = (lo + hi) / 2; lo, hi = (v, hi) if sum(max(q / v, tab / A) for q in y) > kare else (lo, v)
    t = [0.0]
    for q in y: t.append(t[-1] + max(q / hi, tab / A))
    S = []
    for j in range(kare + 1): i = max(k for k in range(len(t)) if t[k] <= j + 1e-6); S.append(min(KARE - 1, (i + ((j - t[i]) / (t[i + 1] - t[i]) if i + 1 < len(t) else 0)) / A))
    return S


def video(yaydaki="yay", giris=12, agac=46, gecis=15, yay=43):
    """[(ad, klip yeri, duruş)]: koşu duruşu → ağaç → yay. Kalan kareler yüklenmiş duruşlarda ve sonda bekler"""
    L = []; bas = sabit(M.poz(0)); a0, a1, b0 = sabit(coz("agac", 0)), sabit(coz("agac", KARE - 1)), sabit(coz(yaydaki, 0))
    L += [("giris", None, M.kar(bas, a0, M.yumusak(i / giris))) for i in range(giris)] + [("agac", 0, a0)] + [("agac", n, sabit(coz("agac", n))) for n in yayil("agac", agac)]
    L += [("gecis", None, M.kar(a1, b0, M.yumusak(i / gecis))) for i in range(1, gecis)] + [(yaydaki, 0, b0)] + [(yaydaki, n, sabit(coz(yaydaki, n))) for n in yayil(yaydaki, yay)]
    return L + [L[-1]] * (120 - len(L))


def video_ciz(C, yaydaki):
    os.makedirs(C, exist_ok=True); L = video(yaydaki); w = 180; o = Image.new("RGB", (12 * w, 10 * w)); d = ImageDraw.Draw(o); E = [9, 9, 0, 0]
    for j, (ad, n, z) in enumerate(L):
        im = M.ciz(z); a = donme(ad, n) if n is not None else 0
        if a % 360: J = M.eklem(z); mx, my = (J["kalca"][0] + J["omuz"][0]) / 2 + .05, (J["kalca"][1] + J["omuz"][1]) / 2; im = im.rotate(-a, Image.BICUBIC, center=(M.ORTA + mx * M.BOY, M.YER - my * M.BOY), fillcolor=M.YESIL)
        im.save(f"{C}/{j:03d}.png"); kutu = Image.eval(im.split()[0], lambda v: 255 if v > 40 else 0).getbbox(); E = [min(E[0], kutu[0] / 960), min(E[1], kutu[1] / 960), max(E[2], kutu[2] / 960), max(E[3], kutu[3] / 960)]
        x, y = j % 12 * w, j // 12 * w; o.paste(im.resize((w, w), Image.LANCZOS), (x, y)); d.text((x + 4, y + 3), f"{j} {ad}" + (f" {n:.1f}" if n is not None else ""), fill=(255, 255, 0))
    g = Image.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "demirci_kosu3_ilk_kare.png")).convert("RGB"); g.paste(tuple(M.YESIL), (0, 848, 960, 960)); g.save(f"{C}/gorunus.png")      # koşunun görünüş resmi, yer şeridi olmadan (sıçrayışta yer yok); çizmeler 830'da bitiyor, çırağa dokunulmaz
    U = [uclar(z) for _, _, z in L]; V = [max(math.dist(p, q) for p, q in zip(a, b)) * 1000 for a, b in zip(U, U[1:])]; k = max(range(len(V)), key=V.__getitem__)
    o.save(f"{C}/sayfa.png"); print(len(L), "kare; el ya da ayak kare başına en çok", round(V[k]), "(boyun binde biri), kare", k, "; figür karenin içinde:", [round(v, 2) for v in E])


if __name__ == "__main__" and sys.argv[1] == "--video": video_ciz(sys.argv[2], (sys.argv[3:] or ["yay"])[0])
elif __name__ == "__main__":
    w, h = 190, 200; s = 12; Y = ("agac", "yay", "takla"); sat = -(-KARE // s); o = Image.new("RGB", (s * w, len(Y) * (sat * h + 10)), (205, 172, 97)); d = ImageDraw.Draw(o)
    for r, ad in enumerate(Y):
        for n in range(KARE):
            im, (kx, ky) = resim(ad, n); x, y = n % s * w, r * (sat * h + 10) + n // s * h; c = im.crop((kx - 105, ky - 185, kx + 85, ky + 15)); o.paste(c, (x, y), c); d.line((x + 95, y + 185, x + 115, y + 185), fill=(160, 40, 30)); d.text((x + 4, y + 3), f"{ad} {n}", fill=(60, 30, 20))
    o.save(sys.argv[1]); print(o.size, [tuple(round(v, 1) for v in kok(n)) for n in range(0, 34, 3)])
