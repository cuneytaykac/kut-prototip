"""Demirci videolarından indirilen kareleri 12 katmana ayırır. Katmanlar üst üste gelince kare birebir aynıdır (denetlenir).

Girdi : demirci_run_video_kare/, demirci_idle_video_kare/ (demirci_video_kare.py). Duruştan parça alınmaz.
Çıktı : demirci_run_katman/<ad>/NN.png, demirci_idle_katman/<ad>/NN.png, birlikte/NN.png, klip.json
Üstteki katman çıkarılınca görünen yerler, katmanın kendi orta rengiyle düz doldurulur; tam giyimde hiç görünmez.
Çalıştır (anim klasöründe):  python tools/demirci_video_katman.py
"""
import json, math, os
from multiprocessing import Pool
from PIL import Image, ImageChops, ImageFilter, ImageStat
from demirci_ortak import poly, SIRA, Z, N4, N8, R2N, sm, kr, W, H
import demirci_run_katman_v4 as V4                       # önceki turda elle çizilen kol, uyluk ve bel sınırları
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
K4 = {k: i for i, k in enumerate(V4.VIDEO)}; K4[43] = K4[44]; K4[52] = K4[53]
KOL = {k: V4.KOL[i] for k, i in K4.items()}; UZAK = {k: V4.UZAK[i] for k, i in K4.items()}; UYLUK = {k: V4.UYLUK[i] for k, i in K4.items()}
BEL = {k: V4.BEL[i] for k, i in K4.items()}; KIN = {k: V4.KIN[i] for k, i in K4.items()}
KOL[49] = [(152,100),(165,100),(173,110),(176,125),(175,148),(181,150),(180,157),(197,157),(205,147),(215,141),(228,150),(228,165),(220,172),(200,173),(182,177),(168,178),(160,172),(150,171),(149,160),(142,160),(140,150),(141,120),(145,106)]
UZAK[49] = [(139,110),(128,116),(120,124),(119,140),(121,152),(126,161),(134,160),(140,152),(139,135)]
KOL[57] = [(150,98),(163,100),(167,112),(168,126),(163,133),(150,140),(146,148),(138,150),(134,152),(140,158),(148,165),(158,170),(168,178),(171,186),(166,193),(156,196),(150,190),(140,182),(128,172),(118,162),(113,150),(107,142),(111,128),(125,117),(138,105)]
UZAK[57] = [(172,157),(180,155),(192,161),(205,158),(210,158),(223,162),(224,172),(218,181),(210,185),(198,181),(185,178),(174,176)]
UYLUK[49], UYLUK[57], BEL[49], BEL[57], KIN[49], KIN[57] = UYLUK[48], UYLUK[56], 179, 178, (60, 212), (58, 211)
# Kalkışın iki karesi (video 5 ve 6): sınırlar elle
KOL[5] = [(150,94),(160,98),(168,108),(168,124),(164,130),(157,140),(149,143),(146,151),(139,151),(138,160),(138,180),(141,190),(148,200),(146,211),(136,213),(125,210),(119,198),(118,172),(113,168),(114,156),(118,150),(115,140),(119,128),(130,118),(138,102)]
KOL[6] = [(150,98),(160,100),(166,110),(166,124),(160,132),(146,138),(138,148),(130,149),(129,160),(126,170),(124,184),(131,190),(134,200),(129,207),(120,210),(108,203),(104,192),(104,168),(100,160),(100,148),(106,142),(106,132),(110,120),(118,114),(138,102)]
UZAK[5] = [(175,191),(183,183),(192,180),(198,185),(205,198),(200,206),(190,208),(182,207),(176,203)]
UZAK[6] = [(180,136),(186,138),(188,155),(202,164),(216,168),(225,182),(216,196),(206,198),(198,192),(189,182),(180,185),(173,181),(170,172),(176,162),(179,150)]
BEL[5], BEL[6], KIN[5], KIN[6] = 177, 180, (96, 243), (84, 240); UYLUK[5] = UYLUK[6] = UYLUK[58]
KABZA = {5: [(174,176),(184,173),(194,166),(201,168),(201,180),(192,180),(183,183),(177,192),(174,186)], 6: [(171,181),(180,185),(186,183),(184,196),(178,202),(173,194)]}
OX = {5: -16, 6: -4}                                            # kalkışta gövde koşudakinden geride
ILK = {"run": 42, "idle": 30, "gecis": 5}                       # video_kare klasöründeki ilk karenin videodaki numarası
VK = {"run": list(range(42, 94)), "idle": list(range(34, 60)), "gecis": [5, 6]}     # çizimler; koşu art arda üç tam tur (94. kare 42. kareyle aynı duruş)
def gez(*d): return [d[0]] + [k for a, b in zip(d, d[1:]) for k in (range(a + 1, b + 1) if b > a else range(a - 1, b - 1, -1))]
DONUS = (37, 59, 44, 55, 34, 50, 37)                            # bekleme bu kareler arasında ileri geri gezer: uç kareler bir kez geçer, tekrar göze batmaz
DIZI = {"run": VK["run"], "idle": gez(*DONUS)[:-1], "gecis": [5, 6]}
MS = {"run": 48, "idle": 42, "gecis": 42}; AYAK = {"run": (158, 320), "idle": (154, 324), "gecis": (154, 320)}
CIZME_SABIT = 54                                                # bundan sonraki bekleme karelerinde çizme ve paça bu kareden: videoda topuk kayıyor
# beklemede 0, 10 ve 20. karelerde çizilen sınırlar; aradakiler oranlanır
ANA = {"kol": [
 [(133,94),(141,99),(148,108),(150,118),(146,124),(138,136),(138,143),(133,153),(127,152),(129,160),(129,172),(125,190),(130,200),(134,204),(133,211),(127,211),(129,219),(120,221),(108,212),(105,200),(103,160),(107,150),(104,145),(105,130),(115,118),(117,100),(125,94)],
 [(133,95),(141,99),(147,109),(148,118),(143,125),(136,136),(136,143),(131,153),(125,152),(126,160),(127,170),(121,186),(122,196),(125,206),(125,213),(120,213),(121,222),(112,223),(100,211),(100,198),(100,160),(105,150),(103,145),(103,130),(112,118),(116,100),(124,95)],
 [(136,96),(145,101),(151,110),(152,120),(147,127),(142,137),(142,145),(137,154),(133,153),(132,165),(131,180),(131,196),(134,203),(135,208),(135,214),(130,216),(129,225),(120,226),(108,214),(110,198),(109,165),(114,152),(109,148),(110,133),(118,122),(119,103),(128,96)]],
 "uzak_kol": [
 [(175,99),(180,110),(182,130),(188,138),(187,148),(184,158),(192,165),(196,180),(196,190),(201,200),(200,212),(190,216),(180,212),(181,198),(180,180),(176,172),(176,158),(179,150),(177,130)],
 [(174,98),(179,110),(181,130),(186,138),(185,148),(182,157),(190,165),(196,182),(198,192),(202,200),(201,212),(190,216),(180,212),(181,198),(178,182),(174,172),(173,158),(174,150),(173,130)],
 [(173,98),(178,110),(179,130),(183,137),(182,147),(178,157),(185,165),(187,180),(191,190),(197,200),(196,213),(186,219),(180,215),(180,200),(178,185),(176,172),(175,158),(177,150),(175,130)]],
 "kilic": [
 [(175,168),(178,166),(192,157),(201,157),(201,168),(197,172),(196,185),(193,185),(193,174),(184,174),(180,177),(180,182),(176,181)],
 [(172,168),(175,166),(190,156),(200,156),(200,167),(194,171),(194,182),(190,182),(190,172),(181,174),(178,177),(178,182),(174,182)],
 [(174,168),(178,167),(193,157),(203,158),(203,169),(197,172),(196,180),(188,185),(191,174),(183,175),(180,179),(179,182),(175,182)]],
 "yuz": [[(152,50),(174,50),(174,82),(152,82),(146,72)], [(153,52),(176,52),(176,83),(153,83),(147,73)], [(158,56),(181,56),(181,87),(158,87),(152,77)]],
 "govde": [[(133,91),(172,92),(178,105),(177,160),(132,160),(127,150),(122,130),(121,110)], [(132,92),(171,93),(176,106),(174,160),(130,160),(126,150),(120,130),(119,110)], [(135,94),(172,95),(177,108),(176,160),(134,160),(130,152),(124,132),(122,112)]],
 "kemer": [[(132,157),(176,157),(177,174),(132,174)], [(130,157),(174,157),(175,174),(130,174)], [(134,157),(176,157),(177,174),(134,174)]],
 "bacak": [[(134,170),(176,170),(179,200),(179,258),(172,266),(152,268),(148,262),(120,262),(124,220),(126,178)], [(131,170),(174,170),(178,200),(180,258),(174,266),(152,268),(147,262),(118,262),(122,220),(124,178)], [(135,170),(176,170),(180,200),(180,258),(172,266),(152,268),(150,262),(124,262),(128,220),(130,178)]]}


def ara(ad, i):
    a, b = (0, 1) if i <= 10 else (1, 2); t = (i - 10 * a) / 10
    return poly([(round(p[0] + (q[0] - p[0]) * t), round(p[1] + (q[1] - p[1]) * t)) for p, q in zip(ANA[ad][a], ANA[ad][b])])


def tasi(k, P):
    """Yeni koşu karesinin kol sınırlarını, elle çizilmiş en benzer karelerden benekleri eşleyerek bulur."""
    duz = lambda im: Image.composite(im.convert("RGB"), Image.new("RGB", (W, H), (148, 149, 153)), im.getchannel("A"))
    oku = lambda v: duz(Image.open(f"{A}/demirci_run_video_kare/{v - 42:02d}.png").convert("RGBA")); T = oku(k); K = (44, 88, 252, 216); w = K[2] - K[0]; h = K[3] - K[1]
    e = (k - 59) * 17 / 18 if k < 77 else k - 77; evre = {42 + round(e + a) % 17 for a in (-2, -1, 0, 1, 2)}       # yalnız aynı adım evresi: iki kol karışmasın
    ref = sorted((sum(ImageStat.Stat(ImageChops.difference(T, oku(v))).mean), v) for v in evre)[:2]; en = [1e9] * (w * h); ad = [0] * (w * h); hd = T.crop(K)
    for _, v in ref:
        R = oku(v); M = Image.new("L", (W, H)); q = M.load()
        for n in poly(UZAK[v]) if UZAK[v] else (): q[n] = 2
        for n in poly(KOL[v]): q[n] = 1
        for dx in range(-13, 14):
            for dy in range(-10, 11):
                kk = (K[0] + dx, K[1] + dy, K[2] + dx, K[3] + dy); f = ImageChops.difference(hd, R.crop(kk)).convert("L").filter(ImageFilter.BoxBlur(3)).tobytes(); m = M.crop(kk).tobytes(); ce = .12 * math.hypot(dx, dy)
                for n, c in enumerate(f):
                    if c + ce < en[n]: en[n] = c + ce; ad[n] = m[n]
    m = Image.frombytes("L", (w, h), bytes(ad)).filter(ImageFilter.ModeFilter(13)).tobytes()
    al = lambda d: {(K[0] + n % w, K[1] + n // w) for n, c in enumerate(m) if c == d}
    return ref[0][1], al(1), al(2)


def etiket(tur, i, P, kor):
    """Her piksele katman adı verir. Dönen: etiketler, yüz bölgesi, dolgu bölgeleri {katman: piksel kümesi}."""
    L = {}; koyu = []; kx, ky = kor; kirmizi = lambda c: c[0] > 1.75 * c[1] and c[0] > 84
    if tur == "idle":
        kol, uzak, kabza, yuz = ara("kol", i), ara("uzak_kol", i), ara("kilic", i), ara("yuz", i); cene = max(y for x, y in yuz)
        for n, c in P.items():
            x, y = n; l = sm(c)
            if math.hypot(x - kx, y - ky) < 9 and c[0] > 130 and c[0] > 1.5 * c[1] or math.hypot(x - kx, y - ky) < 5: L[n] = "kor"
            elif y < cene - 1 or (y < cene + 11 and 140 < x < 161 and l > 330): L[n] = "bas"
            elif n in kol: L[n] = "kol"
            elif n in kabza: L[n] = "kilic"
            elif n in uzak: L[n] = "uzak_kol"
            elif y > 210 and x < 127 and c[0] > 1.9 * c[1] and c[0] > 50: L[n] = "kin"
            elif l < 76: koyu.append(n)
            elif kirmizi(c) and 155 < y < 242 and 128 < x < 178: L[n] = "kusak"
            elif y > (273 if x < 146 else 269): L[n] = "cizme"
            elif kr(c) < .27 and y < 268: L[n] = "onluk"
            else: L[n] = "gomlek" if y < 160 else "pantolon"
        D = {"gomlek": ara("govde", i), "onluk": ara("kemer", i), "pantolon": ara("bacak", i), "uzak_kol": uzak | kabza & uzak}
    else:
        k = ILK[tur] + i; ox = OX.get(k, 0); ka = k < 42
        if k > 58: k, kol, uzak = tasi(k, P)
        else: kol = poly(KOL[k]); uzak = (poly(UZAK[k]) if UZAK[k] else set()) - kol
        bacak5 = poly([(138,210),(149,210),(149,262),(186,264),(170,272),(158,276),(136,268),(138,245)]) if k == 5 else set()
        bb = BEL[k]; dy = bb - 174
        ten = [n for n, c in P.items() if n[1] < 98 and n[0] > 186 + ox and c[0] > 190 and c[1] > 120]; cene = max(y for _, y in ten); burun = max(x for x, y in ten if y > cene - 22)
        yuz = poly([(burun - 26, cene - 28), (burun - 2, cene - 31), (burun + 2, cene - 28), (burun + 2, cene + 2), (burun - 22, cene + 2), (burun - 28, cene - 10)])
        kabza = poly([(168, bb + 1), (177, bb - 2), (187, bb - 6), (199, bb - 8), (200, bb + 14), (180, bb + 17), (176, bb + 23), (169, bb + 12)])
        if k in KABZA: kabza = poly(KABZA[k])
        (ux, uy), (gx, gy) = KIN[k], (150, bb + 11); n_ = math.hypot(ux - gx, uy - gy); kd = lambda n: abs((n[0] - gx) * (uy - gy) - (n[1] - gy) * (ux - gx)) / n_
        al = {n for n, c in P.items() if c[0] > 95 and c[0] > 1.9 * c[1]}
        for n, c in P.items():
            x, y = n; l = sm(c)
            if n not in kol and math.hypot(x - kx, y - ky) < 8 and c[0] > 130 and c[0] > 1.5 * c[1] or n not in kol and math.hypot(x - kx, y - ky) < 4: L[n] = "kor"
            elif y < cene + 1 and not (168 <= x - ox <= 189 and y > cene - 10 and 110 < l < 330) or (y < cene + 10 and 166 <= x - ox <= 189 and l > 330) or (x < 172 + ox and y < cene + 3 and l < 110 and kr(c) < .35): L[n] = "bas"
            elif n in kol: L[n] = "kol"
            elif n in uzak: L[n] = "uzak_kol"
            elif n in kabza and (ka or x > 178 or kr(c) < .2 and l > 260 or l < 90): L[n] = "kilic"
            elif x < (138 if ka else 126) and y > bb + 12 and kd(n) < 12 and not (c[0] > 95 and c[0] > 1.9 * c[1]) and y < (250 if ka else 232) and not (x > 110 and l > 150) and sum((x + a, y + b) in al for a, b in R2N) < 4: L[n] = "kin"
            elif n in bacak5: L[n] = "pantolon"
            elif l < 76: koyu.append(n)
            elif kirmizi(c) and bb - 24 < y < bb + (64 if ka else 56) and x < (186 if ka else 175): L[n] = "kusak"
            elif y <= bb + 2 and kr(c) > .25: L[n] = "gomlek"
            elif kr(c) <= .25 and y < 262: L[n] = "onluk"
            elif y < bb + 22 and x < 140 and l > 120: L[n] = "gomlek"
            elif y < 236: L[n] = "pantolon"
            else: L[n] = "cizme" if y > 288 or c[0] - c[1] > 17 and c[0] > 1.34 * c[1] else "pantolon"
        tas = lambda Q: [(x, y + dy) for x, y in Q]
        D = {"onluk": poly([(140, bb - 18), (170, bb - 10), (170, bb), (172, bb + 20), (146, bb + 20), (138, bb - 6)]) | poly(tas([(164, 134), (183, 138), (178, 155), (171, 167), (140, 155), (152, 147), (160, 139)])),
             "gomlek": poly(tas([(158, 93), (178, 94), (188, 101), (189, 122), (183, 138), (171, 168), (132, 162), (132, 146), (134, 135), (139, 118), (147, 103)])),
             "kusak": poly([(131, bb - 20), (170, bb - 11), (170, bb), (130, bb - 8)]), "pantolon": poly([(136, bb - 6), (172, bb - 3)] + UYLUK[k]) | poly([(134, bb - 4), (168, bb - 4), (168, bb + 30), (128, bb + 34)])}
    sabit = ("kol", "uzak_kol", "bas", "kor", "kilic", "kin")
    for _ in range(4):
        for (x, y), t in list(L.items()):
            if t in sabit: continue
            v = [L.get((x + a, y + b)) for a, b in R2N]; v = [q for q in v if q and q not in sabit]
            if v:
                m = max(set(v), key=v.count)
                if m != t and v.count(m) >= 2 * v.count(t) + 3: L[(x, y)] = m
    while koyu:                                                # koyu çizgi: yanındaki en öndeki parçanın
        new = {}
        for x, y in koyu:
            v = [L[(x + a, y + b)] for a, b in R2N if (x + a, y + b) in L]
            if v: new[(x, y)] = max(v, key=Z.get)
        if not new: L.update({n: "pantolon" for n in koyu}); break
        L.update(new); koyu = [n for n in koyu if n not in new]
    for t, kal, en in (("pantolon", 1, 260), ("onluk", 1, 80), ("cizme", 2, 400), ("gomlek", 2, 60), ("kusak", 1, 40), ("kin", 1, 60), ("uzak_kol", 1, 40), ("kol", 1, 40)):      # ada gibi kalan yama komşusuna geçer
        kalan = {n for n, q in L.items() if q == t}; ob = []
        while kalan:
            g = [kalan.pop()]
            for x, y in g:
                for a, b in N8:
                    if (x + a, y + b) in kalan: kalan.remove((x + a, y + b)); g.append((x + a, y + b))
            ob.append(g)
        for g in sorted(ob, key=len, reverse=True)[kal:]:
            v = [L.get((x + a, y + b)) for x, y in g for a, b in N4]; v = [q for q in v if q and q != t]
            if len(g) < en and v: m = max(set(v), key=v.count); L.update({n: m for n in g})
    return L, yuz, D


def paca_tut(k, K, K0):
    """Bacağı K0 karesinden alır; kının kestiği kırıntıları siler, etek altında açılan ince boşluğu paçanın kendi koyu tonuyla kapatır."""
    K = dict(K, cizme=K0["cizme"], pantolon=K0["pantolon"].copy()); p = K["pantolon"].load(); koyu = min((p[x, y][:3] for x in range(W) for y in range(240, 270) if p[x, y][3]), key=sm)
    for _ in range(8):
        for n in [(x, y) for x in range(100, 130) for y in range(215, 264) if p[x, y][3] and sum(p[x + a, y + b][3] > 0 for a, b in N8) < 5]: p[n] = (0, 0, 0, 0)
    t = Image.new("RGBA", (W, H)); [t.alpha_composite(K[q]) for q in SIRA]; d = t.load()
    for x in range(115, 146):
        for y in range(254, 276):
            if not d[x, y][3] and any(d[x, y - a][3] for a in (1, 2, 3)) and any(d[x, y + a][3] for a in (1, 2, 3)): p[x, y] = koyu + (255,)
    t = Image.new("RGBA", (W, H)); [t.alpha_composite(K[q]) for q in SIRA]
    return K, t


def kare(a):
    tur, i, kor = a; T = Image.open(f"{A}/demirci_{tur}_video_kare/{i:02d}.png").convert("RGBA"); p = T.load(); P = {(x, y): p[x, y][:3] for y in range(H) for x in range(W) if p[x, y][3]}
    L, yuz, D = etiket(tur, i - 7 if tur == "idle" else i, P, kor); K = {t: {} for t in SIRA}
    for n, t in L.items(): K[t][n] = P[n]
    K["yuz"] = {n: c for n, c in K["bas"].items() if n in yuz}
    for t, hed in D.items():                                  # yalnız üstteki bir katmanın örttüğü yerler
        if not K[t]: continue
        c = sorted((v for v in K[t].values() if sm(v) > 76), key=sm); orta = c[len(c) // 2]; dis = min(K[t].values(), key=sm); ust = {n for q in SIRA[Z[t] + 1:] for n in L if L[n] == q}
        yeni = {n for n in hed if n in ust and n not in K[t]}
        for n in yeni: K[t][n] = orta if all((n[0] + e * d, n[1] + f * d) in hed or (n[0] + e * d, n[1] + f * d) in K[t] for e, f in N4 for d in (1, 2)) else dis
    t_ = Image.new("RGBA", (W, H))
    for t in SIRA:
        j = Image.new("RGBA", (W, H)); z = j.load()
        for n, c in K[t].items(): z[n] = c + (255,)
        t_.alpha_composite(j); K[t] = j
    assert t_.tobytes() == Image.composite(T, Image.new("RGBA", (W, H)), T.getchannel("A")).tobytes(), (tur, i, "katmanlar kareyle aynı değil")
    return tur, i, K, t_


if __name__ == "__main__":
    is_ = []
    for tur in VK:
        v = json.load(open(f"{A}/demirci_{tur}_video_kare/klip.json")); is_ += [(tur, k - ILK[tur], v[k - ILK[tur]]["kor"]) for k in VK[tur]]
    with Pool(8) as po: R = po.map(kare, is_, chunksize=1)
    for tur in VK:
        D = f"{A}/demirci_{tur}_katman"; F = {i + ILK[tur]: (K, t) for q, i, K, t in R if q == tur}
        if tur == "idle" and CIZME_SABIT:
            for k in VK[tur]:
                if k > CIZME_SABIT:
                    F[k] = paca_tut(k, F[k][0], F[CIZME_SABIT][0])
        for t in SIRA + ["birlikte"]:
            os.makedirs(f"{D}/{t}", exist_ok=True)
            for n, k in enumerate(VK[tur]): (F[k][1] if t == "birlikte" else F[k][0][t]).save(f"{D}/{t}/{n:02d}.png")
            for f in os.listdir(f"{D}/{t}"):
                if int(f[:2]) >= len(VK[tur]): os.remove(f"{D}/{t}/{f}")                  # önceki halden artan kare (kopyası _v3'te)
        ms = [MS[tur] * (2 if tur == "idle" and n and (k - DIZI[tur][n - 1]) * (DIZI[tur][(n + 1) % len(DIZI[tur])] - k) < 0 else 1) for n, k in enumerate(DIZI[tur])]      # dönüşte bir kare bekler: yumuşak
        json.dump({"sira": SIRA, "video": {"run": "demirci_run_v2.mp4", "idle": "demirci_idle_v1.mp4", "gecis": "demirci_run_v2.mp4"}[tur], "video_kareleri": VK[tur], "dizi": [VK[tur].index(k) for k in DIZI[tur]], "ms": ms, "ayak": AYAK[tur]}, open(f"{D}/klip.json", "w"), indent=1)
        print(tur, len(VK[tur]), "çizim", len(ms), "kare", sum(ms), "ms", {t: min(sum(v > 0 for v in F[k][0][t].getchannel("A").tobytes()) for k in F) for t in SIRA})
