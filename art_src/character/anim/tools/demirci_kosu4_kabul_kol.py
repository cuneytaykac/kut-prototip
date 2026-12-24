"""Yeni koşu videosunun kol ölçümü (yakın kol): bugünkü koşunun videosu, hedef manken ve yeni video aynı ölçüyle. Yalnız okur.

python -B tools/demirci_kosu4_kabul_kol.py <ortak not klasörü> [-v]   → tablo + demirci_kosu4_kabul_kol.png
Uzunluklar ekran pikseli (çırak 147 piksel). Üst kol: 0 derece aşağı, + öne. Dirsek: 180 derece dümdüz kol.
Dirsek ve el = çıplak tenin ortası (tenin ekleme göre sabit payı çıkarılır). Açılar = kolun iki kenarının orta çizgisi. Omuzun çizimde belli bir noktası yok; iki ayrı yolla bulunur, ikisi de yazılır.
"""
import colorsys, math, os, sys
sys.dont_write_bytecode = True
T = os.path.dirname(os.path.abspath(__file__)); A = os.path.join(T, ".."); NOT = sys.argv[1]; sys.path[:0] = [NOT + "/geri_bildirim", NOT + "/geri_bildirim_2", T]
from PIL import Image, ImageDraw
from kontrast import yazi
import demirci_kosu4_manken as Y
M = Y.M; OL = 640 / 960; BOY, YER, ORTA = 706 * OL, 848 * OL, 492 * OL; EK = 147 / BOY; UST = .160 * BOY
mankende = lambda v: v if v < 43 else v + 1                    # iki videoda da 42 ile 43 arasında bir kare atlanmış
TUR3 = list(range(54, 85)) + list(range(47, 54)); TUR4 = list(TUR3); TUR4[3], TUR4[7], TUR4[8] = 20, 24, 25
bir = lambda a, b: (lambda n: ((b[0] - a[0]) / n, (b[1] - a[1]) / n))(math.dist(a, b)); aci = lambda u: math.degrees(math.atan2(u[0], u[1])); med = lambda q: sorted(q)[len(q) // 2]; ort = lambda g: (sum(x for x, _ in g) / len(g), sum(y for _, y in g) / len(g))
zem = lambda c: c[1] - max(c[0], c[2]) > 27


def eklem(v, hal):
    M.kosu = Y.ESKI if hal == "eski" else Y.kosu_omuz; J = M.eklem(M.poz(mankende(v))); f = lambda c: (ORTA + c[0] * BOY, YER - c[1] * BOY)
    return {k: ({a: f(b) for a, b in w.items() if isinstance(b, tuple)} if isinstance(w, dict) else f(w)) for k, w in J.items() if isinstance(w, (dict, tuple))}


def bol(S):
    S = set(S); R = []
    while S:
        g = [S.pop()]
        for x, y in g:
            for a in (-1, 0, 1):
                for b in (-1, 0, 1):
                    if (x + a, y + b) in S: S.remove((x + a, y + b)); g.append((x + a, y + b))
        R.append(g)
    return R


def ten(p, m, r, esik, bas):
    """m'nin çevresinde (kare, yarıçap r) çıplak ten bölgeleri"""
    S = []
    for y in range(int(m[1]) - r, int(m[1]) + r):
        for x in range(int(m[0]) - r, int(m[0]) + r):
            t, s, w = colorsys.rgb_to_hsv(*(q / 255 for q in p[x, y]))
            if w > esik and 6 / 360 < t < 45 / 360 and .18 < s < .75 and math.dist((x, y), bas) > 66: S.append((x, y))
    return bol(S)


def kenar(p, m, n, esik):
    for k in [6 + q * .5 for q in range(68)]:
        c = p[int(round(m[0] + n[0] * k)), int(round(m[1] + n[1] * k))]
        if zem(c) or max(c) < esik: return k


def orta(p, q, u, kesit, esik, en):
    """q'dan u yönünde uzanan kolun orta çizgisi: (üstünde bir nokta, yön); iki kenar da çizimden bulunur"""
    for _ in range(5):
        n = (-u[1], u[0]); L = []
        for s in kesit:
            m = (q[0] + u[0] * s, q[1] + u[1] * s); a, b = kenar(p, m, n, esik), kenar(p, m, (-n[0], -n[1]), esik)
            if a and b and en[0] <= a + b <= en[1]: L.append((s, (a - b) / 2))
        if len(L) < 5: return None
        o = med([c[1] for c in L]); L = [c for c in L if abs(c[1] - o) < 5]
        if len(L) < 5: return None
        sx, sy = ort(L); eg = max(-.3, min(.3, sum((a - sx) * (b - sy) for a, b in L) / max(1e-6, sum((a - sx) ** 2 for a, _ in L)))); c0 = sy - eg * sx; q = (q[0] + n[0] * c0, q[1] + n[1] * c0); y = (u[0] + n[0] * eg, u[1] + n[1] * eg); u = bir((0, 0), y)
    return q, u


def olc(klasor, tur, hal):
    H = [eklem(v, hal) for v in tur]; P = [Image.open(f"{A}/{klasor}/{v:03d}.png").convert("RGB").load() for v in tur]; D, E = [], []
    for J, p in zip(H, P):
        j = J["y"]; b = J["bas"]; d = min((g for g in ten(p, j["dirsek"], 42, .78, b) if len(g) > 150), key=lambda g: math.dist(ort(g), j["dirsek"]), default=None); D.append(ort(d) if d else None); ds = set(d or ())
        e = [q for g in ten(p, j["el"], 34, .72, b) if len(g) >= 18 and math.dist(ort(g), j["el"]) < 26 for q in g if q not in ds]; E.append(ort(e) if len(e) >= 40 else None)
    f = [bir(J["y"]["dirsek"], J["y"]["el"]) for J in H]; yer = lambda c, m, k: ((c[0] - m[0]) * k[0] + (c[1] - m[1]) * k[1], -(c[0] - m[0]) * k[1] + (c[1] - m[1]) * k[0]); ger = lambda c, m, k: (c[0] - m[0] * k[0] + m[1] * k[1], c[1] - m[0] * k[1] - m[1] * k[0])
    def pay(X, ad): L = [yer(c, J["y"][ad], k) for c, J, k in zip(X, H, f) if c]; m = (med([a for a, _ in L]), med([b for _, b in L])); return [ger(c, m, k) if c else J["y"][ad] for c, J, k in zip(X, H, f)]
    D, E = pay(D, "dirsek"), pay(E, "el"); R = []
    for J, p, d, e in zip(H, P, D, E):
        U = orta(p, d, bir(d, J["y"]["omuz"]), range(24, 62, 2), 58, (32, 60)); F = orta(p, d, bir(d, e), range(20, 56, 2), 40, (20, 46)); (a, u), (b, g) = U, F
        t = ((b[0] - a[0]) * -g[1] + g[0] * (b[1] - a[1])) / (u[0] * -g[1] + g[0] * u[1]); k = (a[0] + u[0] * t, a[1] + u[1] * t); s = -aci(u) if False else aci((-u[0], -u[1]))
        n = (-u[1], u[0]); c = (a[0] - d[0]) * n[0] + (a[1] - d[1]) * n[1]
        R.append(dict(ust=s, dirsek=180 - ((aci(g) - s + 180) % 360 - 180), omuz1=(k[0] + u[0] * UST, k[1] + u[1] * UST), omuz2=(d[0] + u[0] * UST + n[0] * c, d[1] + u[1] * UST + n[1] * c), d=d, el=e, boyun=J["omuz"]))
    return R


def hedef(tur, hal):
    R = []
    for v in tur: J = eklem(v, hal); j = J["y"]; a, b = aci(bir(j["omuz"], j["dirsek"])), aci(bir(j["dirsek"], j["el"])); R.append(dict(ust=a, dirsek=180 - ((b - a + 180) % 360 - 180), omuz1=j["omuz"], omuz2=j["omuz"], d=j["dirsek"], el=j["el"], boyun=J["omuz"]))
    return R


ar = lambda q: max(q) - min(q); yol = lambda q: sum(math.dist(a, b) for a, b in zip(q, q[1:] + q[:1])) * EK
def ozet(R):
    o = lambda k: ar([(r[k][0] - r["boyun"][0]) * EK for r in R]); e = [r["el"] for r in R]; h = [math.dist(a, b) * EK for a, b in zip(e, e[1:] + e[:1])]
    return dict(acik=max(r["dirsek"] for r in R), kapali=min(r["dirsek"] for r in R), sayi=sum(r["dirsek"] > 100 for r in R), ust0=min(r["ust"] for r in R), ust1=max(r["ust"] for r in R), yol=yol(e), en=ar([a for a, _ in e]) * EK, boy=ar([b for _, b in e]) * EK, h0=min(h), h1=max(h), dyol=yol([r["d"] for r in R]), o1=o("omuz1"), o2=o("omuz2"))


if __name__ == "__main__":
    X = [("Bugün (videosu)", olc("demirci_kosu3_v1_frames", TUR3, "eski"), "demirci_kosu3_v1_frames", TUR3), ("Hedef (manken)", hedef(TUR4, "yeni"), None, None), ("Yeni video", olc("demirci_kosu4_v1_frames", TUR4, "yeni"), "demirci_kosu4_v1_frames", TUR4)]
    for ad, R, _, _ in X:
        z = ozet(R); print(f"{ad:16s} dirsek {z['kapali']:.0f}..{z['acik']:.0f}, 100'den açık {z['sayi']} kare | üst kol {z['ust0']:.0f}..{z['ust1']:.0f} ({z['ust1']-z['ust0']:.0f}) | el yolu {z['yol']:.0f}, yay {z['en']:.0f}x{z['boy']:.0f}, karede {z['h0']:.1f}-{z['h1']:.1f} | dirsek yolu {z['dyol']:.0f} | omuz ileri geri {z['o1']:.1f} / {z['o2']:.1f}")
    sap = lambda k: [math.dist(a[k], b[k]) * EK for a, b in zip(X[1][1], X[2][1])]; print("yeni video hedeften ne kadar ayrı (ekran pikseli, ortalama / en çok): el %.1f / %.1f, dirsek %.1f / %.1f" % (sum(sap("el")) / 38, max(sap("el")), sum(sap("d")) / 38, max(sap("d"))))
    if "-v" in sys.argv: [print(i, TUR4[i], "hedef %.0f %.0f | yeni %.0f %.0f" % (a["ust"], a["dirsek"], b["ust"], b["dirsek"])) for i, (a, b) in enumerate(zip(X[1][1], X[2][1]))]
    k = 5; w, h = 600, 640; o = Image.new("RGB", (3 * w, h + 84), (248, 244, 236)); d = ImageDraw.Draw(o)
    for s, (ad, R, kl, tur) in enumerate(X):
        f = lambda c: (s * w + 285 + (c[0] - ORTA) * EK * k, 40 + (c[1] - 165) * EK * k)
        if kl:                                        # soluk arka plan: kolun en arkada olduğu kare
            v = tur[18]; g = Image.open(f"{A}/{kl}/{v:03d}.png").convert("RGB"); q = g.load(); x0, y0 = ORTA - 285 / EK / k, 165; bw, bh = w / EK / k, h / EK / k; g = Image.eval(g, lambda c: 255 - (255 - c) * 30 // 100); m = Image.new("L", g.size); mp = m.load()
            for yy in range(640):
                for xx in range(640): mp[xx, yy] = 0 if zem(q[xx, yy]) else 255
            kutu = (int(x0), int(y0), int(x0 + bw), int(y0 + bh)); o.paste(g.crop(kutu).resize((w - 4, h), Image.LANCZOS), (s * w, 40), m.crop(kutu).resize((w - 4, h)))
        d = ImageDraw.Draw(o)
        for ad2, renk, r in (("omuz2", (40, 140, 70), 3), ("d", (214, 120, 20), 4), ("el", (30, 80, 200), 5)):
            L = [f(c[ad2]) for c in R]; d.line(L + L[:1], fill=renk, width=2); [d.ellipse((x - r, y - r, x + r, y + r), fill=renk) for x, y in L]
        for i in (0, 18): p = [f(R[i][c]) for c in ("omuz2", "d", "el")]; d.line(p, fill=(60, 50, 50), width=5 if i else 3)
        z = ozet(R); d.text((s * w + 14, 8), ad, font=yazi(26), fill=(40, 26, 18)); d.text((s * w + 14, h + 42), f"el {z['yol']:.0f} px yol, yay {z['en']:.0f}x{z['boy']:.0f}   dirsek {z['kapali']:.0f}-{z['acik']:.0f} derece", font=yazi(19), fill=(40, 26, 18)); s and d.line((s * w, 0, s * w, h + 84), fill=(150, 140, 126), width=2)
    d.text((3 * w - 330, 14), "mavi el, turuncu dirsek, yeşil omuz", font=yazi(18), fill=(90, 70, 50)); o.save(f"{A}/demirci_kosu4_kabul_kol.png"); print(o.size)
