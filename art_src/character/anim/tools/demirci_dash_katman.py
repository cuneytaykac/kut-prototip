"""Dash duruşunu (demirci_dash_v1.png) oyun boyuna indirir, 12 katmana ayırır ve renkleri palete oturtur.

Renk: her katman yalnız kendi parçasının bekleme ve koşuda geçen renklerine eşlenir (kuşak turuncuya, çizme kızıla, ten alın bağına kayamaz). Boyama, yapıştırma yok.
Katmanlar üst üste gelince kare birebir aynıdır; denetlenir. Sınırlar elle çizildi. Ayak noktasının yatayı: bel, koşunun 1. karesindeki belle aynı yerde.
Çıktı: demirci_dash_katman/<ad>/00.png, birlikte/00.png, klip.json; demirci_dash_katman_onizleme.png. Çalıştır (anim klasöründe):  python tools/demirci_dash_katman.py
"""
import glob, json, math, os
from PIL import Image, ImageDraw
import demirci_ortak as O
from demirci_ortak import SIRA, Z, N4, R2N, sm, kr
from demirci_yesil_kare import A, maske, parcalar
O.W, O.H = W, H = 300, 330; AYAK = (190, 325); TEPE, CENE, KOR = 400, 893, (226, 175)
B = {"kol": [(182,158),(176,180),(172,182),(172,195),(174,206),(171,211),(176,228),(181,240),(184,255),(190,264),(198,264),(210,254),(211,246),(205,238),(196,235),(194,217),(191,208),(191,201),(196,201),(200,190),(205,182),(210,166),(206,152),(196,146),(186,150)],
 "uzak_kol": [(163,165),(173,159),(176,160),(172,176),(169,183),(169,187),(164,194),(158,200),(150,208),(146,211),(143,211),(147,200),(151,186),(155,178),(159,170)],
 "bas": [(186,76),(262,76),(262,116),(252,122),(254,146),(235,146),(229,143),(224,151),(218,147),(212,140),(204,138),(196,136),(186,118)], "yuz": [(228,112),(250,112),(254,130),(246,145),(230,143),(224,130)],
 "kilic": [(204,214),(212,216),(226,212),(236,212),(236,225),(222,226),(212,224),(208,222),(203,218)], "kin": [(82,234),(90,225),(136,219),(158,204),(162,206),(162,222),(150,225),(144,223),(133,238),(100,241)],
 "cizme": [(84,272),(88,276),(90,285),(98,293),(60,305),(70,326),(34,326),(36,286),(50,283)], "cizme2": [(219,281),(225,284),(246,284),(235,300),(260,311),(260,326),(206,326),(206,308),(216,286)],
 "kusak": [(160,196),(165,194),(175,199),(172,211),(160,204)], "kusak2": [(192,206),(207,208),(204,219),(194,218)], "kusak3": [(129,250),(171,219),(178,230),(170,240),(140,260)],
 "onluk": [(163,208),(172,212),(178,232),(184,258),(196,217),(210,220),(257,240),(250,246),(226,262),(219,269),(200,281),(172,287),(170,270),(150,269),(163,260),(168,245),(166,225)],
 "onluk2": [(200,189),(208,183),(224,185),(211,208),(205,208),(190,204)], "onluk3": [(200,142),(206,142),(215,155),(217,166),(213,186),(209,183),(211,166),(208,152)]}


def ham():
    """Hücrenin orta rengi, palet olmadan (demirci_yesil_kare.indir ile aynı seçim)."""
    im = Image.open(f"{A}/demirci_dash_v1.png").convert("RGB"); w, h = im.size; p = im.load(); ic = bytearray(w * h)
    for n in parcalar(maske(im), 400)[0]: ic[n] = 1
    x0, y0, x1, y1 = Image.frombytes("L", (w, h), bytes(255 * v for v in ic)).getbbox(); b = Image.open(f"{A}/demirci_run_katman/bas/01.png").getbbox(); S = (CENE - TEPE) / (b[3] - b[1]); sol, ust = (x0 + x1) / 2 - W / 2 * S, y1 - 325 * S; P = {}
    for y in range(H):
        for x in range(W):
            alan = [(e, j) for j in range(max(0, int(ust + y * S)), min(h, math.ceil(ust + (y + 1) * S))) for e in range(max(0, int(sol + x * S)), min(w, math.ceil(sol + (x + 1) * S)))]; v = [p[e, j] for e, j in alan if ic[j * w + e]]
            if not alan or len(v) < .5 * len(alan): continue
            v = [c for c in v if c[1] <= max(c[0], c[2]) + 4] or [(c[0], max(c[0], c[2]), c[2]) for c in v]; dk = [c for c in v if sm(c) < 130]; u = dk if len(dk) >= .5 * len(v) else [c for c in v if sm(c) >= 130] or v
            P[(x, y)] = tuple(sorted(c[t] for c in u)[len(u) // 2] for t in range(3))
    return P


def etiket(P):
    R = {t: O.poly(v) for t, v in B.items()}; L = {}
    for t in ("cizme", "kusak", "onluk"): R[t] = set().union(*[v for k, v in R.items() if k.rstrip("23") == t])
    for n, c in P.items():
        r = math.dist(n, KOR)
        if r < 5 or r < 9 and c[0] > 130 and c[0] > 1.5 * c[1]: L[n] = "kor"; continue
        for t in ("kol", "kilic", "uzak_kol", "bas", "kusak", "cizme", "kin", "onluk"):
            if n in R[t]: L[n] = t; break
        else: L[n] = "gomlek" if n[1] < 205 else "pantolon"
    for _ in range(3):                                        # sınırda kalan tek tük piksel çoğunluğa uyar
        for n, t in list(L.items()):
            v = [L.get((n[0] + a, n[1] + e)) for a, e in R2N]; v = [q for q in v if q]; m = max(sorted(set(v)), key=v.count)
            if t != "kor" and m != "kor" and m != t and v.count(m) >= 2 * v.count(t) + 4: L[n] = m
    return L, R["yuz"]


def palet():
    """Parça → o parçanın bekleme ve koşu katmanlarında geçen renkler; ten ve alın bağı ayrı ayrı."""
    P = {}
    for t in SIRA:
        s = {}
        for f in glob.glob(f"{A}/demirci_idle_katman/{t}/*.png") + glob.glob(f"{A}/demirci_run_katman/{t}/*.png"):
            for k, c in Image.open(f).convert("RGBA").getcolors(99999):
                if c[3]: s[c[:3]] = s.get(c[:3], 0) + k
        top = sum(s.values()); P[t] = [c for c, k in s.items() if k > top * .0008]
    return P


def en(c, pal): return min(pal, key=lambda v: 2 * (v[0] - c[0]) ** 2 + 4 * (v[1] - c[1]) ** 2 + 3 * (v[2] - c[2]) ** 2 + 3 * (sm(v) - sm(c)) ** 2 / 3)


if __name__ == "__main__":
    P = ham(); L, yuz = etiket(P); PAL = palet(); K = {t: {} for t in SIRA}
    bag = lambda c: c[0] > 130 and c[1] < .62 * c[0] and c[2] < .48 * c[0]      # alın bağının turuncusu
    for n, t in L.items():
        pal = PAL[t]
        if t == "bas" and n in yuz: pal = [v for v in PAL["yuz"] if not bag(v)]
        K[t][n] = en(P[n], pal)
    C = {n: K[t][n] for n, t in L.items()}; K["yuz"] = {n: c for n, c in K["bas"].items() if n in yuz}
    for t in ("gomlek", "onluk", "pantolon"):                 # üst katmanın örttüğü yer: katmanın kendi orta rengi; tam giyimde görünmez
        c = sorted((c for c in K[t].values() if sm(c) > 76), key=sm); ust = {q for q, e in L.items() if Z[e] > Z[t]}; K[t].update({q: c[len(c) // 2] for q in O.arada(K[t], ust)})
    D = f"{A}/demirci_dash_katman"; t_ = Image.new("RGBA", (W, H)); asil = Image.new("RGBA", (W, H)); z = asil.load()
    for n, c in C.items(): z[n] = c + (255,)
    for t in SIRA:
        j = Image.new("RGBA", (W, H)); z = j.load()
        for n, c in K[t].items(): z[n] = c + (255,)
        os.makedirs(f"{D}/{t}", exist_ok=True); j.save(f"{D}/{t}/00.png"); t_.alpha_composite(j)
    assert t_.tobytes() == asil.tobytes(), "katmanlar kareyle aynı değil"
    os.makedirs(f"{D}/birlikte", exist_ok=True); t_.save(f"{D}/birlikte/00.png"); json.dump({"sira": SIRA, "kaynak": "demirci_dash_v1.png", "dizi": [0], "ms": [100], "ayak": AYAK}, open(f"{D}/klip.json", "w"), indent=1)
    print({t: len(K[t]) for t in SIRA}); RK = {"uzak_kol": (90, 200, 255), "kin": (255, 140, 0), "cizme": (140, 90, 40), "pantolon": (100, 160, 60), "bas": (255, 220, 120), "gomlek": (200, 150, 255), "onluk": (110, 110, 110), "kilic": (255, 0, 255), "kusak": (220, 30, 30), "kor": (255, 255, 0), "kol": (0, 110, 255)}
    e = Image.new("RGBA", (W, H)); z = e.load(); h = Image.new("RGBA", (W, H)); y = h.load()
    for n, t in L.items(): z[n] = RK[t] + (255,); y[n] = P[n] + (255,)
    p = Image.new("RGB", (2080, 620), (150, 151, 156)); d = ImageDraw.Draw(p); X = 10
    for ad, j in (("ham renk", h), ("palete oturmus", t_), ("katmanlar", e), ("kosu 1", Image.open(f"{A}/demirci_run_katman/birlikte/01.png"))): j = j.crop(j.getbbox()); j = j.resize((j.width * 2, j.height * 2), 0); p.paste(j, (X, 610 - j.height), j); d.text((X, 5), ad, fill=(0, 0, 0)); X += j.width + 30
    p.crop((0, 0, X, 620)).save(f"{A}/demirci_dash_katman_onizleme.png")
    for t in ("demirci_dash_katman", "demirci_run_katman"):
        f = f"{A}/{t}/kusak/" + ("00.png" if "dash" in t else "01.png"); q = Image.open(f).convert("RGBA"); a = json.load(open(f"{A}/{t}/klip.json"))["ayak"]; b = q.getbbox(); xs = [x for x in range(W if "dash" in t else q.width) for y_ in range(b[1], b[1] + 18) if q.getpixel((x, y_))[3]]; print(t, "bel ortası (ayağa göre)", round(sum(xs) / len(xs)) - a[0], "kutu", b)
