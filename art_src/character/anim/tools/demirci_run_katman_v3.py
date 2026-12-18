"""Demirci çırağının koşusu: video karelerinin gövdesi + duruşun onaylı başı, yüzü, kılıcı ve Kor'u -> dolu katmanlar.

Girdi : demirci_run_kare/NN.png (demirci_kare.py), ../player_demirci/katman/*.png
Çıktı : demirci_run_katman/<ad>/NN.png, demirci_run_katman/birlikte/NN.png, demirci_run_katman/klip.json
Çalıştır (anim klasöründe):  python tools/demirci_run_katman.py
"""
import json, math, os, sys
from multiprocessing import Pool
from PIL import Image, ImageDraw
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); K = os.path.join(A, "..", "player_demirci", "katman")
sys.path.insert(0, os.path.join(A, "..", "player_demirci"))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import demirci_kol
from durus import LINEN, WOOL, LEATHER, REDS, SHEATH, OUT
SRC, DST = os.path.join(A, "demirci_run_kare"), os.path.join(A, "demirci_run_katman")
W, H = 320, 330; FOOT = (158, 320)
VIDEO = [42, 44, 45, 46, 48, 49, 50, 52, 53, 54, 56, 57]   # 24 fps, döngü 16 kare
POZ = [0, 0, 1, 2, 3, 4, 5, 5, 6, 7, 8, 9]                 # karenin aşağıdaki sınır listelerindeki sırası
# Her adım (6 kare): uçuş, uçuş, basış, çökme, orta, itiş. Uçuş uzun, yerdeki kareler kısa: ayak daha az kayar.
MS = [100, 100, 50, 50, 50, 50] * 2
UCUS = [5, 8, 0, 0, 0, 0] * 2                              # ayakların yerden yüksekliği (videoda uçuş yoktu)
EGIM = [.065, .06, .05, .055, .065, .07] * 2               # gövdenin öne eğimi (yatay/dikey), kemerden yukarısı
BAS_Y = [1, 0, -2, 0, 1, 1] * 2                            # baş gövdeyi geriden izler (- yukarı)
BAS_X = [0, 1, 1, 0, 0, -1] * 2
SAC_Y = [2, 0, -3, -2, 1, 2] * 2                           # ensedeki tutamlar: yükselirken sarkar, inerken kalkar
SAC_X = [-2, -2, -1, -2, -3, -2] * 2                       # tepedeki tutamlar rüzgârla geriye
KUSAK_Y = [4, 2, -2, -5, -3, 2] * 2                        # arkadaki kuşak ucu, saçtan da geç
# Kollar videodan alınmaz, demirci_kol.py kurar. Bacakla çapraz: yakın kol 0-2. karelerde geride, 6-8. karelerde önde.
KOL_FAZ = [-45, 0, 34, 56, 79, 101, 135, 180, 214, 236, 259, 281]   # karenin ortasındaki an, derece; 0 = yakın kol en geride
UST_ORTA, UST_GENIS = -8, 46                               # üst kolun dikeyle açısı: geride -54, önde +38
DIR_ACIK, DIR_KAPALI, DIR_GEC = 38, 88, 14                 # dirseğin bükülmesi: geride açık, önde kapalı; omuzu geriden izler


def kol_acisi(no, uzak):
    f = KOL_FAZ[no] + (180 if uzak else 0); u = UST_ORTA - UST_GENIS * math.cos(math.radians(f))
    b = (1 - math.cos(math.radians(f - DIR_GEC))) / 2; return u, u + DIR_ACIK + (DIR_KAPALI - DIR_ACIK) * b ** 1.8, -math.cos(math.radians(f))


# uzak_kol: duruşta görünmeyen öbür kol; gövdenin arkasında kaldığı için "kol" ile aynı katman olamaz
SIRA = ["uzak_kol", "kin", "cizme", "pantolon", "bas", "yuz", "gomlek", "onluk", "kilic", "kusak", "kor", "kol"]
Z = {t: i for i, t in enumerate(SIRA)}
BOOT = [(54, 34, 29), (71, 32, 31), (82, 47, 40), (103, 60, 49), (118, 72, 55), (148, 89, 64)]
SKIN = [(148, 89, 63), (180, 107, 78), (200, 125, 95), (212, 132, 91), (248, 141, 91), (248, 171, 124)]
BRACER = [(61, 22, 23), (71, 32, 31), (98, 43, 39), (103, 60, 49), (118, 72, 55)]
RAMP = {"gomlek": (LINEN, 120, 345), "pantolon": (WOOL, 84, 165), "cizme": (BOOT, 84, 215), "onluk": (LEATHER, 84, 232), "kusak": (REDS, 70, 270),
        "ten": (SKIN, 230, 560), "bilek": (BRACER, 70, 200)}
BELT = [169, 171, 176, 177, 172, 169, 171, 177, 177, 171]        # kemerin alt kenarı
KOR = [(174, 112), (175, 115), (178, 120), (178, 120), (179, 117), (179, 111), (179, 115), (178, 120), (178, 120), (176, 117)]
EDGE_ = [(194, 192), (189, 193), (186, 197), (187, 196), (192, 193), (190, 188), (189, 191), (185, 195), (187, 196), (189, 193)]  # kabzanın kapattığı önlük kenarı
KIN = [(0, 0), (0, 0), (2, 1), (3, 2), (2, 3), (0, 3), (-1, 4), (0, 5), (1, 4), (1, 2)]   # kın ucunun salınımı
KOL = [
 [(128,90),(137,90),(142,100),(143,118),(131,122),(121,127),(117,131),(116,142),(122,158),(131,160),(138,166),(140,173),(135,179),(120,185),(112,181),(90,148),(84,130),(89,110),(100,105),(116,94)],
 [(130,94),(139,94),(143,102),(144,118),(134,124),(124,130),(119,136),(119,145),(126,160),(136,161),(145,170),(144,180),(128,187),(116,184),(94,148),(86,132),(91,116),(100,110),(110,104),(122,96)],
 [(130,103),(139,101),(147,105),(151,116),(149,126),(141,136),(138,143),(135,150),(140,155),(150,162),(163,167),(169,174),(168,182),(160,190),(146,191),(132,179),(117,169),(99,152),(99,138),(104,129),(113,126),(123,109)],
 [(131,110),(138,102),(147,101),(155,106),(158,118),(158,150),(183,151),(190,145),(197,142),(209,148),(210,164),(204,171),(185,172),(133,172),(131,158),(128,150),(128,142),(131,138)],
 [(136,108),(142,101),(152,98),(161,104),(166,115),(167,130),(178,139),(181,140),(199,131),(206,121),(222,120),(226,135),(220,144),(200,154),(182,162),(165,167),(155,162),(152,156),(146,160),(139,155),(141,147),(150,140),(143,130),(138,120)],
 [(142,108),(149,96),(157,93),(166,97),(172,106),(174,117),(181,122),(184,128),(191,124),(203,116),(201,106),(206,99),(217,97),(230,108),(231,117),(222,128),(210,140),(196,150),(183,156),(176,159),(168,152),(156,145),(156,140),(150,133),(144,120)],
 [(142,112),(150,99),(158,96),(168,102),(172,112),(176,122),(185,132),(200,129),(201,118),(208,110),(220,109),(229,124),(225,135),(212,144),(200,152),(190,154),(175,162),(168,163),(164,156),(157,151),(152,145),(155,140),(147,130),(141,120)],
 [(131,112),(138,103),(148,101),(157,106),(161,118),(161,150),(184,151),(191,150),(195,143),(202,140),(212,142),(215,155),(213,165),(205,171),(180,174),(160,174),(138,171),(133,160),(128,150),(129,138)],
 [(125,113),(133,104),(142,101),(151,106),(155,118),(153,127),(146,136),(142,142),(143,149),(138,152),(142,156),(152,160),(160,165),(172,163),(179,163),(185,174),(184,183),(170,191),(158,187),(145,181),(133,176),(126,171),(112,164),(107,158),(106,140),(109,132),(117,127)],
 [(126,102),(137,98),(145,102),(149,112),(147,126),(138,133),(131,138),(128,143),(127,146),(133,152),(140,160),(150,164),(159,170),(160,178),(152,185),(146,188),(130,182),(116,172),(106,158),(96,150),(95,138),(99,124),(106,115),(116,108)]]
ON = [(184, 92), (240, 92), (240, 168), (184, 168)]; AR = [(130, 88), (130, 130), (128, 135), (135, 150), (134, 179), (85, 150), (85, 100)]; AR2 = [(130, 104), (130, 145), (133, 160), (134, 176), (104, 160), (104, 110)]
UZAK = [ON, ON, ON, AR2, AR, AR, AR, AR2, ON, ON]
R1 = [(109,249),(126,268),(110,290),(122,322),(60,322),(60,275)]; F1 = [(170,250),(190,252),(206,259),(225,322),(165,322)]
R2 = [(113,250),(126,269),(105,285),(108,322),(70,322),(70,258)]; F2 = [(165,264),(202,268),(225,322),(165,322)]
CIZME = [[R1, F1], [R2, F2], [[(90,245),(152,238),(152,270),(90,300)], [(140,268),(155,268),(168,275),(182,276),(200,322),(138,322)]],
 [[(110,248),(131,250),(133,272),(128,287),(110,290)], [(130,268),(140,270),(157,279),(175,322),(110,322),(125,284)]],
 [[(110,262),(118,262),(128,270),(141,277),(150,325),(90,325)], [(141,277),(150,262),(178,258),(180,268),(165,275),(176,305),(150,305)]],
 [R1, F1], [R2, F2], [[(90,245),(140,240),(140,272),(90,300)], [(150,269),(160,269),(181,277),(205,322),(140,322)]],
 [[(112,248),(135,250),(158,240),(160,262),(138,267),(130,291),(112,291)], [(138,268),(145,271),(160,278),(180,322),(115,322),(128,290)]],
 [[(110,262),(120,263),(130,271),(142,277),(156,322),(95,322)], [(142,277),(153,262),(178,256),(180,266),(165,275),(176,305),(153,305)]]]
# önlüğün altındaki ön uyluk (önlük çıkınca görünen bacak)
UYLUK = [[(146,172),(180,172),(205,212),(221,230),(214,245),(205,258),(180,252),(168,222)], [(146,174),(180,174),(206,216),(222,236),(206,250),(200,266),(174,262),(166,226)],
 [(140,180),(180,180),(204,222),(217,242),(192,258),(182,274),(158,268),(150,232)], [(138,180),(178,180),(196,220),(208,248),(184,262),(168,262),(150,240)],
 [(134,176),(180,176),(204,214),(215,236),(212,246),(186,258),(158,262),(150,236)], [(146,172),(180,172),(205,212),(221,230),(212,245),(205,257),(182,252),(150,236)],
 [(146,174),(180,174),(206,216),(222,236),(206,250),(200,266),(176,262),(150,236)], [(138,180),(180,180),(204,222),(214,244),(192,256),(182,274),(160,268),(146,236)],
 [(138,180),(180,180),(192,222),(203,252),(176,262),(160,262),(146,232)], [(140,174),(180,174),(204,214),(215,238),(210,248),(184,260),(158,262),(152,232)]]
sm = lambda c: c[0] + c[1] + c[2]
kr = lambda c: (max(c[:3]) - min(c[:3])) / max(1, max(c[:3]))
N4 = ((1, 0), (-1, 0), (0, 1), (0, -1)); N8 = [(a, b) for a in (-1, 0, 1) for b in (-1, 0, 1) if a or b]
R2N = [(a, b) for a in range(-2, 3) for b in range(-2, 3) if a or b]


def poly(pts):
    m = Image.new("L", (W, H)); ImageDraw.Draw(m).polygon([tuple(p) for p in pts], fill=255, outline=255); p = m.load()
    b = m.getbbox(); return {(x, y) for y in range(b[1], b[3]) for x in range(b[0], b[2]) if p[x, y]}


def ton(t, s):
    r, lo, hi = RAMP[t]; return r[int(max(0, min(.999, (s - lo) / (hi - lo))) * len(r))] + (255,)


def yay(p, hedef, sinir):
    """hedef pikselleri, katmanın kendi renginden (koyu hat hariç) komşudan komşuya yayarak doldurur."""
    todo = {n for n in hedef if n not in p}; front = [n for n in p if p[n] != OUT]; 
    while todo and front and sinir:
        sinir -= 1; new = {}
        for (x, y) in front:
            for a, b in N4:
                n = (x + a, y + b)
                if n in todo and n not in new: new[n] = p[(x, y)]
        p.update(new); todo -= set(new); front = list(new)


def arada(p, kapali):
    """Kapalı piksellerden, aynı satırda ya da sütunda iki yanında bu katman olanlar."""
    o = set(); rows, cols = {}, {}
    for x, y in p: rows.setdefault(y, []).append(x); cols.setdefault(x, []).append(y)
    for x, y in kapali:
        r = rows.get(y); c = cols.get(x)
        if (r and min(r) < x < max(r)) or (c and min(c) < y < max(c)): o.add((x, y))
    return o


def sac(im, dx, dy):
    """Duruşun saçını tam piksel büker: yüz ve alın bağının önü yerinde kalır, tepe ve ense uçları oynar."""
    o = Image.new("RGBA", im.size); p, z = im.load(), o.load()
    for y in range(im.height):
        for x in range(im.width):
            ax = round(dx * max(0, 23 - y) / 20) if y < 23 else 0
            ay = round(dy * max(0, 46 - x) / 22) if y > 18 else 0
            if y > 23 and x < 46: ax = round(dx * .5 * (46 - x) / 22)
            a, b = x - ax, y - ay
            if 0 <= a < im.width and 0 <= b < im.height and p[a, b][3]: z[x, y] = p[a, b]
    for y in range(1, im.height - 1):                         # bükülünce açılan tek piksellik aralıklar
        for x in range(1, im.width - 1):
            if not z[x, y][3] and p[x, y][3] and sum(z[x + a, y + b][3] > 0 for a, b in N4) >= 3: z[x, y] = p[x, y]
    return o


def doku(t, x, y):
    """Kumaşın duruştaki gibi benekli görünmesi için parlaklık oynaması; kaba ve ince iki ızgara."""
    f = lambda g, k: ((int(x // g) * 73856093 ^ int(y // g) * 19349663 ^ k) >> 3) % 101 / 50 - 1
    return (f(5, 7) * .6 + f(2.5, 91) * .4) * {"gomlek": 34, "onluk": 26, "kol": 30, "pantolon": 12}.get(t, 0)


def kare(no):
    i = POZ[no]; q = Image.open(f"{SRC}/{no:02d}.png").convert("RGBA"); s = q.load(); top = q.getbbox()[1]; kx, ky = KOR[i]
    v = [(x, y) for y in range(ky - 9, ky + 10) for x in range(kx - 9, kx + 10) if s[x, y][3] and s[x, y][0] > 235 and s[x, y][1] > 170]
    if v: kx, ky = round(sum(a for a, _ in v) / len(v)), round(sum(b for _, b in v) / len(v))
    od = ky - KOR[i][1]; bb = BELT[i] + od; EDGE = {i: (EDGE_[i][0], EDGE_[i][1] + od)}; kay_ = lambda P: [(x, y + od) for x, y in P]
    P = {(x, y): s[x, y][:3] for y in range(H) for x in range(W) if s[x, y][3]}
    P = {n: c for n, c in P.items() if not (kr(c) < .25 and sm(c) > 310)}                 # arka plan artığı, ışık halesi, metal
    for _ in range(2):                                                                    # kenardaki bulanık, açık gri saçak
        P = {n: c for n, c in P.items() if not (sm(c) > 245 and kr(c) < .3 and any((n[0] + a, n[1] + b) not in P for a, b in N4))}
    for _ in range(2):                                                                    # siluet kenarındaki tek piksellik diken ve çentikler
        say = lambda n: sum((n[0] + a, n[1] + b) in P for a, b in N8)
        P = {n: c for n, c in P.items() if say(n) >= 4}
        for n in {(x + a, y + b) for x, y in P for a, b in N4} - P.keys():
            if say(n) >= 6: P[n] = (18, 14, 13)
    kol, uzak = poly(kay_(KOL[i])), poly(kay_(UZAK[i])) - poly(kay_(KOL[i])); cz = set().union(*map(poly, CIZME[i])); L = {}; koyu = []
    for n, c in P.items():
        x, y = n; l = sm(c)
        if y < top + 60 and not (146 <= x <= 168 and y > top + 50 and l > 250): continue                # videonun başı kullanılmaz
        if x < 152 and y < top + 68 and l < 110 and kr(c) < .4: continue                                # ensedeki saç
        if y < top + 78 and 144 <= x <= 170 and l > 285 and c[0] > 165: L[n] = "bas"; continue           # boyun
        if n in kol: L[n] = "kol"; continue
        if n in uzak: L[n] = "uzak_kol"; continue
        if x >= 179 and bb - 12 < y < EDGE[i][1] and not (kr(c) < .25 and x < EDGE[i][0] - 6 and 150 < l < 232 and y > bb + 4): continue   # videonun kabzası
        if x < 133 and y < 226 and y > bb and not (c[0] > 1.75 * c[1] and c[0] > 60) and not (l > 170 and x > 126): 
            if not (x >= 127 and l > 84 and y > 196 and kr(c) > .3): continue                             # videonun kını yeniden çizilir
        if l < 76: koyu.append(n); continue
        if c[0] > 1.9 * c[1] and c[0] > 58 and y < 246 and not (n in cz): L[n] = "kusak"
        elif math.hypot(x - kx, y - ky) < 10: L[n] = "gomlek"
        elif y <= bb + 2 and kr(c) > .25: L[n] = "gomlek"
        elif kr(c) <= .25 and n not in cz: L[n] = "onluk"
        elif n in cz: L[n] = "cizme"
        elif l > 168 and x < 150 and y < 206: L[n] = "gomlek"
        else: L[n] = "pantolon"
    for _ in range(2):                                                                    # tek tük yanlış noktalar çoğunluğa uyar
        for (x, y), t in list(L.items()):
            if t in ("kol", "uzak_kol", "bas"): continue
            v = [L.get((x + a, y + b)) for a, b in N8]; v = [k for k in v if k]
            if v:
                m = max(set(v), key=v.count)
                if v.count(t) <= 2 and v.count(m) >= 4 and m not in ("kol", "uzak_kol", "bas"): L[(x, y)] = m
    while koyu:                                                                           # koyu hat: yanındaki en öndeki parçanın
        new = {}
        for (x, y) in koyu:
            v = [L[(x + a, y + b)] for a, b in R2N if (x + a, y + b) in L]
            if v: new[(x, y)] = max(v, key=Z.get)
        if not new: break
        L.update(new); koyu = [n for n in koyu if n not in new]
    D = {t: {} for t in SIRA}
    cen = {t: (sum(v) / len(v)) for t in SIRA if (v := [n[0] for n in L if L[n] == t])}
    for n, t in L.items():
        c = P[n]; l = sm(c)
        if l >= 100: l = max(84, l + doku(t, n[0] - cen[t] + 200, n[1] - bb + 400))
        if l < 76: r = OUT
        elif t in ("kol", "uzak_kol"):
            if c[0] > 118 and kr(c) > .36 and l > 250 and (c[0] - c[1] > 46 or l > 400): r = ton("ten", l)
            elif n[1] < top + 130 and l > 150 and kr(c) > .3 and not (n[0] > 184 and t == "kol"): r = ton("gomlek", l)
            else: r = ton("bilek", l)
            if t == "uzak_kol" and r in [k + (255,) for k in SKIN + LINEN]:                  # uzak kol bir basamak koyu
                R = SKIN if r[:3] in SKIN else LINEN; r = R[max(0, R.index(r[:3]) - 1)] + (255,)
        elif t == "bas": r = ton("ten", l - 60)
        elif t == "gomlek" and math.hypot(n[0] - kx, n[1] - ky) < 15: r = ton(t, min(l, 205 if math.hypot(n[0] - kx, n[1] - ky) < 9 else 235))
        else: r = ton(t, l)
        D[t][n] = r
    # ---- kapalı yerlerin doldurulması
    sil = set(L); on = lambda t: {n for k in SIRA[Z[t] + 1:] for n in D[k]}
    ex, ey = EDGE[i]; kenar = poly([(150, bb - 4), (180, bb - 4), (181, bb + 6), (ex, ey), (150, ey)])
    yay(D["onluk"], {n for n in kenar if n not in D["onluk"] and n not in D["pantolon"] and n not in D["gomlek"]} - {n for n in kenar if n[0] < 160 and n not in on("onluk")}, 30)
    bt = ky + 14; gog = poly([(160, bt), (182, bt), (182, bb), (142, bb), (152, bb - 14), (159, bb - 30)]) | poly([(142, bb), (180, bb), (182, bb + 25), (154, bb + 25)])
    yay(D["onluk"], gog & on("onluk") | arada(D["onluk"], {n for n in D["kusak"] if n[0] > 150 and n[1] > bb}), 60)
    for n in [n for n in D["onluk"] if n in kenar and n[0] > 176 and any((n[0] + a, n[1] + b) not in kenar and (n[0] + a, n[1] + b) not in D["onluk"] for a, b in N4)]: D["onluk"][n] = OUT
    ust = top + 66; arka = 133 if i not in (0, 1, 9) else 131
    govde = poly([(142, ust), (166, ust), (176, ust + 14), (182, ust + 40), (182, bb + 4), (134, bb + 6), (arka, ust + 50), (arka + 1, ust + 22)])
    yay(D["gomlek"], govde & on("gomlek"), 60)
    G = D["gomlek"]
    for n in [n for n in G if n in govde and n in on("gomlek") and n[0] < 150 and any((n[0] + a * d, n[1] + b * d) not in G for a, b in N4 for d in (1, 2))]: G[n] = OUT   # kol çıkınca sırtın hattı
    uy = poly(kay_(UYLUK[i])); pan = D["pantolon"]; ort = on("pantolon")
    uy |= poly([(137, bb - 3), (180, bb - 3), (181, bb + 20), (150, bb + 40), (139, bb + 20)]); hed = {n for n in uy if n in ort and n not in pan}
    for x, y in hed: pan[(x, y)] = WOOL[1 if (x * 3 + y * 2) % 97 < 9 or x > 150 + (y - bb) * .75 + 24 else 2] + (255,)
    for n in hed:
        if any((n[0] + a * d, n[1] + b * d) not in pan and (n[0] + a * d, n[1] + b * d) not in D["cizme"] for a, b in N4 for d in (1, 2)) and n[1] > bb: pan[n] = OUT
    yay(D["cizme"], arada(D["cizme"], {n for n in pan if n in cz}), 12)
    kb = {n for n in poly([(134, bb - 12), (179, bb - 12), (180, bb), (134, bb)]) if n in D["kol"]}; yay(D["kusak"], kb | poly([(161, bb), (171, bb), (175, bb + 20), (165, bb + 20)]) & D["kol"].keys(), 60)
    for n in kb:
        if n[1] in (bb - 12, bb - 11, bb, bb - 1): D["kusak"][n] = OUT
    for n in D["onluk"]:                                                                   # askı çıkınca sırt ile uzak kol arası açılmasın
        if n[0] < 150 and n[1] < bb - 20 and n not in G: G[n] = OUT
    for t, en in (("gomlek", 90), ("pantolon", 60), ("onluk", 30), ("kusak", 5), ("cizme", 8)):   # iğne deliği: kapalı kalmış küçük boşluklar
        p = D[t]; gor = set()
        for x0, y0 in [(x + a, y + b) for x, y in p for a, b in N4 if (x + a, y + b) not in p]:
            if (x0, y0) in gor: continue
            g = [(x0, y0)]; gs = {(x0, y0)}
            for x, y in g:
                if len(g) > en: break
                for a, b in N4:
                    k = (x + a, y + b)
                    if k not in p and k not in gs: gs.add(k); g.append(k)
            gor |= gs
            if len(g) <= en: yay(p, gs, 12); p.update({n: OUT for n in gs if n not in p})
    G = D["gomlek"]; gog = poly([(160, bt), (182, bt), (182, bb), (142, bb), (152, bb - 14), (159, bb - 30)]); kb_ = poly([(134, bb - 12), (179, bb - 12), (180, bb), (134, bb)])
    eski = set(D["kol"]) | set(D["uzak_kol"])                                              # eski kolun kapattığı yerler artık görünür: düzgün boya
    for (x, y) in govde & eski:
        if (x, y) in G and G[(x, y)] != OUT: G[(x, y)] = ton("gomlek", 178 + 60 * max(0, min(1, (x - arka) / 44)) - (26 if (x * 2 + y * 3) % 61 < 5 and x < 160 else 0) + doku("gomlek", x - 100, y - bb + 400))
    for (x, y) in gog & eski:
        if D["onluk"].get((x, y), OUT) != OUT: D["onluk"][(x, y)] = ton("onluk", 182 + doku("onluk", x - 100, y - bb + 400))
    for (x, y) in kb_ & eski:
        if D["kusak"].get((x, y), OUT) != OUT: D["kusak"][(x, y)] = ton("kusak", 105 + 95 * (x - 134) / 46 + (-40 if (y - bb) in (-5, -9) and (x * 7 + y) % 23 < 13 else 12))
    for t in ("onluk", "gomlek"):                                                          # sırtın gerisinde kalan askı ve yen kırıntısı
        for n in [n for n in D[t] if n[0] < 150 and ust + 4 < n[1] < bb - 16 and n not in govde]: del D[t][n]
    for n in [n for n in G if n in govde and n[0] < 148 and ust + 4 < n[1] < bb - 16 and any((n[0] + a * k, n[1]) not in G for a in (-1, 1) for k in (1, 2))]: G[n] = OUT
    for (x, y), c in list(D["onluk"].items()):                                             # kemerin altında eski kolun bıraktığı koyu leke
        if bb < y <= bb + 26 and c[:3] == (31, 25, 27): D["onluk"][(x, y)] = ton("onluk", 176 + doku("onluk", x - 100, y - bb + 400))
    aski = [(143, ust + 4), (150, ust + 5), (157, ust + 14), (161, ust + 28), (163, bt + 2)]
    for (x0, y0), (x1, y1) in zip(aski, aski[1:]):
        for k in range(40):
            cx, cy = x0 + (x1 - x0) * k / 40, y0 + (y1 - y0) * k / 40
            for a in range(-3, 4):
                n = (round(cx + a), round(cy))
                if n in eski and n in G: D["onluk"][n] = OUT if abs(a) == 3 else LEATHER[2 if a < 0 else 3] + (255,)
    # ---- dış hat: siluetin kenarı koyu, iki piksel
    for t in ("kol", "uzak_kol", "cizme", "pantolon", "gomlek", "onluk", "kusak"):
        p = D[t]; al = {n for k in SIRA for n in D[k]}
        for n in [n for n in p if any((n[0] + a, n[1] + b) not in al for a, b in N4)]:
            p[n] = OUT
        for n in [n for n in p if p[n] != OUT and sum(p.get((n[0] + a, n[1] + b)) == OUT and (n[0] + 2 * a, n[1] + 2 * b) not in al for a, b in N4) and (t != "kusak" or n[0] > 130)]: p[n] = OUT
    I = {}
    for t, p in D.items():
        m = Image.new("RGBA", (W, H)); z = m.load()
        seen = set()
        for n in p:                                                                        # kopuk kırıntı
            if n in seen: continue
            g = [n]; seen.add(n)
            for x, y in g:
                for a, b in N8:
                    k = (x + a, y + b)
                    if k in p and k not in seen: seen.add(k); g.append(k)
            if len(g) >= 25:
                for k in g: z[k] = p[k]
        I[t] = m
    # ---- duruştan gelen katı parçalar
    d = {t: Image.open(f"{K}/{t}.png").convert("RGBA") for t in ("bas", "yuz", "kilic", "kor")}; eg = lambda y: round(max(0, bb - y) * EGIM[no])
    yk, uk = kol_acisi(no, False), kol_acisi(no, True); donus = lambda y: round(1.6 * yk[2] * max(0, min(1, (bb - y) / 75)))   # omuz ve göğüs kolla döner
    for t in SIRA:                                                                         # öne eğim: satır satır tam piksel
        e = Image.new("RGBA", (W, H))
        for y in range(H): e.paste(I[t].crop((0, y, W, y + 1)), (eg(y) + (donus(y) if t in ("gomlek", "onluk") else 0), y))
        I[t] = e
    e = I["kusak"].copy()                                                                  # arkadaki uç: kökten uca doğru artan dikey savrulma
    for x in range(60, 130): e.paste((0, 0, 0, 0), (x, 0, x + 1, H)); e.paste(I["kusak"].crop((x, 0, x + 1, H)), (x, round(KUSAK_Y[no] * (130 - x) / 50)))
    I["kusak"] = e
    hx = 102 + (1 if i in (2, 3, 4, 6, 7, 8, 9) else 0) + eg(top + 62) + BAS_X[no]; hy = top + 3 + BAS_Y[no]
    I["bas"].alpha_composite(sac(d["bas"], SAC_X[no], SAC_Y[no]), (hx, hy)); I["yuz"].alpha_composite(d["yuz"], (hx, hy))
    I["kilic"].alpha_composite(d["kilic"], (100, bb - 148))
    b = d["kor"].getbbox(); I["kor"].alpha_composite(d["kor"].crop(b), (kx + eg(ky) + donus(ky) - (b[2] - b[0]) // 2, ky - (b[3] - b[1]) // 2))
    m = I["kin"]; z = m.load(); a0 = (146, bb + 10); a1 = (72 + KIN[i][0], bb + 40 + KIN[i][1] + KUSAK_Y[no] // 3); dx, dy = a1[0] - a0[0], a1[1] - a0[1]; n_ = math.hypot(dx, dy)
    for y in range(H):
        for x in range(60, 150):
            u = ((x - a0[0]) * dx + (y - a0[1]) * dy) / n_; v = ((x - a0[0]) * dy - (y - a0[1]) * dx) / n_ * -1
            w = 8 - 3 * max(0, u / n_) if u < n_ - 9 else math.sqrt(max(0, 1 - ((u - n_ + 9) / 9) ** 2)) * 5.2
            if 0 <= u <= n_ and abs(v) <= w:
                z[x, y] = OUT if abs(v) > w - 2 or u > n_ - 2 else SHEATH[3 if v < -w * .25 and u < n_ - 13 or 0 else 2 if v < w * .35 else 1] + (255,)
                if n_ - 15 < u < n_ - 13: z[x, y] = OUT
    oy = top + 83; I["kol"] = demirci_kol.ciz((W, H), (149 + eg(oy) + 3 * yk[2], oy), yk[0], yk[1]); I["uzak_kol"] = demirci_kol.ciz((W, H), (158 + eg(oy) + 3 * uk[2], oy - 1), uk[0], uk[1], True)
    # ---- yere oturtma
    alt = max(I["cizme"].getbbox()[3], 0); kay = FOOT[1] - alt - UCUS[no]
    t = Image.new("RGBA", (W, H))
    for k in SIRA:
        j = Image.new("RGBA", (W, H)); j.paste(I[k], (0, kay)); I[k] = j; j.save(f"{DST}/{k}/{no:02d}.png"); t.alpha_composite(j)
    t.save(f"{DST}/birlikte/{no:02d}.png")
    return no, kay, t.getbbox(), len({c for _, c in t.getcolors(99999)})


if __name__ == "__main__":
    for t in SIRA + ["birlikte"]: os.makedirs(f"{DST}/{t}", exist_ok=True)
    json.dump({"sira": SIRA, "video_kareleri": VIDEO, "ms": MS, "ayak": FOOT}, open(f"{DST}/klip.json", "w"), indent=1)
    with Pool(8) as po: print(*po.map(kare, range(len(MS))), sep="\n")
