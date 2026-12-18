"""Demirci çırağının koşusu (demirci_run_v2 videosu): gövde, kollar ve bacaklar videodan; baş, yüz, kılıç ve Kor onaylı duruştan.

Girdi : demirci_run2_kare/NN.png (demirci_kare.py), ../player_demirci/katman/*.png
Çıktı : demirci_run_katman/<ad>/NN.png, demirci_run_katman/birlikte/NN.png, demirci_run_katman/klip.json
Çalıştır (anim klasöründe):  python tools/demirci_run_katman.py          Önceki koşunun betiği: demirci_run_katman_v3.py
"""
import json, math, os, sys
from multiprocessing import Pool
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from demirci_ortak import *
SRC, DST = os.path.join(A, "demirci_run2_kare"), os.path.join(A, "demirci_run_katman")
VIDEO = [58, 42, 44, 45, 46, 47, 48, 50, 51, 53, 54, 55, 56]    # 24 fps, döngü 17 kare; bulanık geçişler (43, 49, 52, 57) atlandı
ARA = [1, 2, 1, 1, 1, 1, 2, 1, 2, 1, 1, 1, 2]                    # sonraki kareye kadar geçen video karesi
MS = [round(a * 47.6) for a in ARA]                              # videodan 1,14 kat yavaş; oyunda 68 ile çalınır (pack_player_demirci.py)
YERDE = {0, 4, 5, 6, 7, 10, 11, 12}                              # bu karelerde bir ayak yerde; ötekiler videodaki yüksekliğinde uçar
BEL = [175, 175, 174, 174, 177, 178, 180, 174, 174, 174, 178, 180, 181]   # kemerin ön alt kenarı
KOR = [(184, 123), (184, 123), (184, 122), (184, 122), (184, 126), (184, 127), (184, 129), (186, 122), (187, 122), (187, 122), (185, 126), (185, 128), (184, 128)]
KIN = [(67, 221), (67, 221), (68, 221), (67, 219), (59, 209), (58, 209), (58, 210), (67, 223), (68, 224), (66, 222), (60, 211), (58, 211), (58, 211)]   # kının ucu
SAC_Y = [1, 2, 2, 0, -3, -3, -1, 1, 2, 2, -2, -3, -1]            # ensedeki tutamlar: yükselirken sarkar, inerken kalkar (videodaki gibi)
SAC_X = [-2, -2, -2, -3, -3, -2, -2, -2, -2, -3, -3, -2, -2]
KOL = [
 [(160,91),(164,100),(163,110),(158,118),(150,122),(139,122),(135,128),(127,131),(121,130),(121,158),(131,168),(129,176),(127,184),(113,186),(100,178),(96,152),(93,140),(94,124),(99,112),(108,108),(110,100),(130,95),(146,90)],
 [(160,90),(164,100),(163,110),(158,118),(150,122),(140,122),(136,123),(130,127),(122,127),(119,124),(116,158),(120,165),(118,180),(102,181),(90,174),(90,138),(88,122),(98,118),(98,110),(106,106),(108,96),(125,93),(146,89)],
 [(160,88),(164,98),(163,108),(158,117),(150,121),(137,120),(132,126),(120,126),(117,122),(117,130),(112,155),(120,165),(118,172),(112,181),(100,180),(87,174),(88,140),(87,120),(96,115),(97,106),(106,102),(109,93),(125,91),(146,88)],
 [(160,89),(164,99),(163,110),(158,119),(150,122),(137,121),(133,127),(122,128),(118,124),(119,132),(113,156),(121,166),(119,174),(112,182),(100,181),(89,175),(90,140),(89,120),(98,116),(98,107),(106,103),(109,94),(125,92),(146,89)],
 [(158,94),(165,104),(164,115),(159,125),(150,130),(142,136),(135,141),(130,143),(133,155),(140,160),(148,167),(156,173),(161,180),(159,191),(151,194),(140,187),(128,180),(119,172),(111,157),(102,146),(103,128),(109,122),(110,114),(122,107),(135,100),(150,95)],
 [(157,96),(165,106),(166,118),(161,130),(153,140),(148,146),(146,152),(152,156),(160,166),(172,171),(181,182),(178,193),(163,199),(157,192),(146,185),(134,175),(124,166),(117,156),(109,148),(112,137),(114,127),(125,117),(138,105),(150,97)],
 [(152,100),(162,102),(169,112),(169,122),(163,134),(157,146),(156,152),(150,156),(160,159),(178,164),(190,161),(200,167),(204,178),(199,191),(188,195),(178,191),(160,182),(148,177),(142,168),(138,171),(127,168),(126,155),(120,150),(123,138),(130,130),(137,114),(145,104)],
 [(160,98),(175,97),(183,102),(186,114),(187,128),(196,129),(201,128),(212,125),(214,122),(216,110),(228,108),(240,117),(243,126),(237,137),(222,149),(210,161),(196,167),(183,166),(176,155),(165,142),(157,124),(156,110)],
 [(160,98),(175,97),(183,103),(186,116),(190,126),(198,134),(206,131),(213,127),(214,118),(213,107),(228,104),(240,114),(243,124),(233,139),(217,153),(208,160),(196,164),(183,163),(177,156),(164,142),(158,126),(156,110)],
 [(160,98),(175,97),(183,103),(186,116),(190,126),(198,134),(206,131),(212,127),(213,118),(212,107),(227,105),(240,116),(242,125),(233,140),(217,154),(208,161),(196,165),(182,164),(176,157),(164,143),(158,127),(156,110)],
 [(152,104),(165,100),(176,106),(180,118),(180,132),(185,135),(185,146),(202,141),(205,131),(214,126),(227,132),(231,146),(224,156),(206,164),(188,169),(174,169),(158,169),(152,160),(146,150),(146,138),(148,118)],
 [(146,108),(156,101),(168,102),(176,112),(177,126),(172,138),(172,152),(180,153),(192,153),(196,146),(206,143),(215,149),(218,160),(213,173),(196,174),(176,174),(160,173),(150,170),(140,165),(138,152),(132,148),(135,134),(142,118)],
 [(146,104),(156,101),(168,105),(172,118),(168,132),(160,146),(156,152),(166,156),(178,164),(190,160),(201,165),(205,176),(197,191),(184,200),(173,197),(171,188),(160,182),(146,174),(134,167),(124,161),(124,150),(121,146),(125,134),(133,124),(140,110)]]
UZAK = [
 [(192,98),(200,112),(200,128),(206,137),(213,139),(214,122),(224,118),(237,124),(245,138),(239,149),(222,157),(205,167),(195,171),(181,161),(180,152),(184,140),(190,130),(189,112)],
 [(192,97),(200,112),(201,124),(206,133),(213,136),(216,128),(214,117),(224,111),(237,116),(245,130),(239,138),(225,149),(215,161),(200,168),(182,154),(182,147),(186,135),(191,128),(190,112)],
 [(192,94),(200,108),(202,124),(206,129),(212,132),(216,127),(213,118),(218,107),(232,108),(244,124),(241,134),(227,148),(215,161),(202,168),(182,151),(182,144),(187,133),(191,126),(190,108)],
 [(192,95),(200,109),(202,125),(206,130),(212,133),(215,128),(213,119),(218,109),(232,110),(243,125),(240,135),(226,149),(214,162),(202,168),(182,152),(182,145),(187,134),(191,127),(190,109)],
 [(184,138),(192,141),(193,147),(202,148),(202,139),(214,134),(227,144),(228,160),(216,166),(196,171),(181,172),(177,168),(178,158),(181,148)],
 [(180,157),(190,159),(196,153),(206,151),(217,162),(218,178),(206,185),(196,180),(184,175),(171,171),(173,160)],
 [],
 [(152,95),(130,96),(114,102),(103,115),(101,132),(112,165),(117,176),(126,168),(130,158),(128,148),(128,132),(138,128),(140,118),(148,106)],
 [(152,91),(130,94),(114,97),(110,106),(103,110),(102,124),(100,130),(105,150),(105,172),(116,178),(127,170),(131,160),(125,152),(123,130),(130,128),(136,127),(140,114),(147,102)],
 [(152,91),(130,94),(114,97),(110,106),(103,110),(102,124),(100,130),(105,150),(105,172),(116,178),(127,170),(131,160),(125,152),(123,130),(130,128),(136,127),(140,114),(147,102)],
 [(146,102),(135,107),(124,106),(114,115),(108,126),(110,143),(117,153),(128,163),(134,156),(136,146),(135,132),(139,120)],
 [(138,118),(128,120),(120,129),(117,142),(120,155),(130,164),(136,160),(134,150),(134,140),(138,130)],
 []]
# önlük çıkınca görünen ön uyluk: kalçadan dize
UYLUK = [[(208,226),(212,238),(200,252),(172,250),(170,232),(150,205)], [(208,225),(212,242),(208,254),(180,256),(172,245),(150,212)], [(205,222),(210,236),(210,250),(180,256),(175,245),(150,212)],
 [(205,223),(210,237),(210,251),(180,257),(175,246),(150,213)], [(190,215),(192,240),(190,258),(158,258),(150,240),(138,205)], [(178,215),(184,240),(180,258),(150,258),(140,230),(134,205)],
 [(172,215),(184,240),(184,256),(150,262),(142,240),(134,205)], [(205,220),(211,238),(208,252),(178,256),(165,235),(145,205)], [(203,220),(211,236),(210,250),(183,256),(165,235),(145,205)],
 [(200,220),(210,234),(210,252),(180,258),(165,235),(145,205)], [(188,215),(194,240),(194,258),(164,262),(150,235),(138,205)], [(178,215),(184,240),(184,258),(150,262),(140,235),(134,205)],
 [(172,215),(182,240),(180,262),(148,262),(140,235),(134,205)]]
RAMP.update({"gomlek": (LINEN, 100, 348), "onluk": (LEATHER, 84, 262), "cizme": (BOOT, 84, 240), "bilek": (BRACER, 70, 190), "ten": (SKIN, 230, 560), "kusak": (REDS, 90, 285)})


def kare(i):
    s = Image.open(f"{SRC}/{i:02d}.png").convert("RGBA").load(); bb = BEL[i]; kx, ky = KOR[i]; dy = bb - 174
    P = {(x, y): s[x, y][:3] for y in range(H) for x in range(W) if s[x, y][3]}
    # ---- videonun yüzü: duruşun başı bu noktalara oturur
    ten = [n for n, c in P.items() if n[1] < 98 and n[0] > 186 and c[0] > 205 and c[1] > 130]; cene = max(y for _, y in ten); burun = max(x for x, y in ten if y > cene - 22)
    el = {n for n in P if i == 12 and 186 <= n[0] <= 206 and 160 <= n[1] <= 198}                  # 12. karede soluk parmaklar arka plan sanılmasın
    P = {n: c for n, c in P.items() if n in el or not (kr(c) < .25 and sm(c) > 310 and n[1] > 60)}          # kol arasında kalan arka plan, ışık halesi, metal
    for _ in range(2):
        P = {n: c for n, c in P.items() if n in el or not (sm(c) > 245 and kr(c) < .3 and any((n[0] + a, n[1] + b) not in P for a, b in N4))}
    for _ in range(2):
        say = lambda n: sum((n[0] + a, n[1] + b) in P for a, b in N8)
        P = {n: c for n, c in P.items() if say(n) >= 4}
        for n in {(x + a, y + b) for x, y in P for a, b in N4} - P.keys():
            if say(n) >= 6: P[n] = OUT[:3]
    (ux, uy_), (gx, gy) = KIN[i], (150, bb + 11); n_ = math.hypot(ux - gx, uy_ - gy); kd = lambda n: abs((n[0] - gx) * (uy_ - gy) - (n[1] - gy) * (ux - gx)) / n_
    kol = poly(KOL[i]); uzak = (poly(UZAK[i]) if UZAK[i] else set()) - kol; kabza = poly([(170, bb - 10), (177, bb - 4), (198, bb - 12), (200, bb + 14), (180, bb + 15), (176, bb + 23), (169, bb + 12)])
    al_ = {n for n, c in P.items() if c[0] > 95 and c[0] > 1.9 * c[1]}; L = {}; koyu = []
    for n, c in P.items():
        x, y = n; l = sm(c)
        if y < cene + 1 and not (168 <= x <= 189 and y > cene - 10 and l > 250 and c[0] > 130): continue          # videonun başı kullanılmaz
        if x < 172 and y < cene + 6 and l < 110 and kr(c) < .35: continue                                         # ensedeki saç
        if n in kol: L[n] = "kol"; continue
        if n in uzak: L[n] = "uzak_kol"; continue
        if y < cene + 12 and 168 <= x <= 189 and l > 285 and c[0] > 165: L[n] = "bas"; continue                   # boyun
        if n in kabza: continue                                                                                   # videonun kabzası
        if x < 126 and y > bb + 12 and kd(n) < 11 and not (c[0] > 95 and c[0] > 1.9 * c[1]) and y < 232 and not (x > 110 and l > 150) and sum((x + a, y + b) in al_ for a, b in R2N) < 4: continue   # videonun kını
        if l < 76: koyu.append(n); continue
        if c[0] > 1.75 * c[1] and c[0] > 84 and bb - 24 < y < bb + 56 and x < 175: L[n] = "kusak"
        elif y <= bb + 2 and kr(c) > .25: L[n] = "gomlek"
        elif kr(c) <= .25 and y < 262: L[n] = "onluk"
        elif y < bb + 22 and x < 140 and l > 120: L[n] = "gomlek"                                                 # gömleğin arka eteği
        elif y < 236: L[n] = "pantolon"
        else: L[n] = "cizme" if y > 288 or c[0] - c[1] > 17 and c[0] > 1.34 * c[1] else "pantolon"
    for _ in range(4):
        for (x, y), t in list(L.items()):
            if t in ("kol", "uzak_kol", "bas"): continue
            v = [L.get((x + a, y + b)) for a, b in R2N]; v = [k for k in v if k and k not in ("kol", "uzak_kol", "bas")]
            if v:
                m = max(set(v), key=v.count)
                if m != t and v.count(m) >= 2 * v.count(t) + 3: L[(x, y)] = m
    while koyu:                                                                           # koyu hat: yanındaki en öndeki parçanın
        new = {}
        for (x, y) in koyu:
            v = [L[(x + a, y + b)] for a, b in R2N if (x + a, y + b) in L]
            if v: new[(x, y)] = max(v, key=Z.get)
        if not new: break
        L.update(new); koyu = [n for n in koyu if n not in new]
    for t, diger, kal, en in (("pantolon", "cizme", 1, 260), ("onluk", "cizme", 1, 60), ("cizme", "pantolon", 2, 400)):   # yanlış parçaya düşen yama komşusuna geçer
        kalan = {n for n, k in L.items() if k == t}; obek = []
        while kalan:
            g = [kalan.pop()]
            for x, y in g:
                for a, b in N8:
                    if (x + a, y + b) in kalan: kalan.remove((x + a, y + b)); g.append((x + a, y + b))
            obek.append(g)
        for g in sorted(obek, key=len, reverse=True)[kal:]:
            v = [L.get((x + a, y + b)) for x, y in g for a, b in N4]; v = [k for k in v if k and k != t]
            if len(g) < en and v and v.count(diger) * 2 > len(v): L.update({n: diger for n in g})
    D = {t: {} for t in SIRA}
    for n, t in L.items():
        c = P[n]; l = sm(c)
        if l >= 100: l = max(84, l + .6 * doku(t, n[0] - 100, n[1] - bb + 400))
        if l < 76: r = OUT
        elif t in ("kol", "uzak_kol"):
            if c[0] > 125 and c[0] - c[1] > 44 and l > 285 and (l > 400 or c[2] > 70): r = ton("ten", l)
            elif (c[0] - c[2] > 44 and l > 170 and c[0] < 2.1 * c[1]) and (n[1] < bb - 18): r = ton("gomlek", l)
            else: r = ton("bilek", l)
            if t == "uzak_kol" and r[:3] in LINEN + SKIN:                                  # uzak kol bir basamak koyu
                R = SKIN if r[:3] in SKIN else LINEN; r = R[max(0, R.index(r[:3]) - 1)] + (255,)
        elif t == "bas": r = ton("ten", l - 60)
        elif t == "gomlek" and math.hypot(n[0] - kx, n[1] - ky) < 15: r = ton(t, min(l, 205 if math.hypot(n[0] - kx, n[1] - ky) < 9 else 235))
        else: r = ton(t, l)
        D[t][n] = r
    # ---- kapalı yerlerin doldurulması: her parça altındakini tam bırakır
    on = lambda t: {n for k in SIRA[Z[t] + 1:] for n in D[k]}; tas = lambda Q: [(x, y + dy) for x, y in Q]
    kenar = poly([(150, bb - 2), (169, bb - 2), (172, bb + 5), (182 if i in (0, 1, 2, 3, 7, 8, 9) else 173, bb + 20), (176 if i in (0, 1, 2, 3, 7, 8, 9) else 170, bb + 24), (150, bb + 20)])
    for x, y in kenar:
        if (x, y) not in L or (x, y) in on("onluk"): D["onluk"].setdefault((x, y), ton("onluk", 150 + doku("onluk", x - 100, y - bb + 400)))
    gog = poly(tas([(164, 134), (183, 138), (178, 155), (171, 167), (140, 155), (152, 147), (160, 139)])) | poly([(140, bb - 18), (170, bb - 10), (170, bb), (172, bb + 20), (146, bb + 20), (138, bb - 6)])
    for x, y in gog & on("onluk"): D["onluk"].setdefault((x, y), ton("onluk", 150 + doku("onluk", x - 100, y - bb + 400)))
    govde = poly(tas([(158, 91), (178, 92), (190, 100), (191, 122), (184, 138), (171, 170), (132, 164), (132, 146), (134, 135), (139, 118), (147, 102)])); G = D["gomlek"]; yeni = {n for n in govde & on("gomlek") if n not in G}
    for x, y in yeni: G[(x, y)] = ton("gomlek", 160 + 70 * max(0, min(1, (x - 134) / 44)) + doku("gomlek", x - 100, y - bb + 400))
    for n in yeni:
        if any((n[0] + a * d, n[1] + b * d) not in govde and (n[0] + a * d, n[1] + b * d) not in G for a, b in N4 for d in (1, 2)): G[n] = OUT
    for n in [n for n in D["onluk"] if n[0] < 160 and n[1] < bb - 30 and n not in govde and n in on("onluk") or n[0] < 150 and n[1] < bb - 40 and n not in govde]: del D["onluk"][n]
    etek = poly([(131, bb - 9), (139, bb), (129, bb + 20), (114, bb + 17)])                # gömleğin kalçadaki eteği
    for n in etek & D["kol"].keys():
        if n not in G: G[n] = ton("gomlek", 165) if all((n[0] + a, n[1] + b) in etek for a, b in R2N) else OUT
    ask = tas([(163, 97), (168, 112), (169, 135)])
    for (x0, y0), (x1, y1) in zip(ask, ask[1:]):                                           # kol çıkınca önlüğün askısı kesik kalmasın
        for k in range(y0, y1 + 1):
            cx = x0 + (x1 - x0) * (k - y0) / (y1 - y0)
            for a in range(-3, 4):
                n = (round(cx + a), k)
                if n in D["kol"]: D["onluk"][n] = OUT if abs(a) == 3 else LEATHER[2 if a < 0 else 3] + (255,)
    kus = D["kusak"]; kb = poly([(131, bb - 20), (170, bb - 11), (170, bb), (130, bb - 8)]); yeni = {n for n in kb if n in on("kusak") and n not in kus}
    for x, y in yeni: kus[(x, y)] = ton("kusak", 120 + 95 * (x - 131) / 40 + (-45 if (y - bb + 9 - (x - 131) * .22) % 7 < 1.5 else 0))
    for n in yeni:
        if any((n[0], n[1] + b * d) not in kb for b in (-1, 1) for d in (1, 2)) : kus[n] = OUT
    pan = D["pantolon"]; ort = on("pantolon"); uy = poly([(136, bb - 6), (172, bb - 3)] + UYLUK[i]) | poly([(134, bb - 4), (168, bb - 4), (168, bb + 30), (128, bb + 34)]); hed = {n for n in uy if n in ort and n not in pan}
    for x, y in hed: pan[(x, y)] = WOOL[1 if (x * 3 + y * 2) % 97 < 9 or x > 150 + (y - bb) * .75 + 24 else 2] + (255,)
    for n in hed:
        if n[1] > bb and any((n[0] + a * d, n[1] + b * d) not in pan and (n[0] + a * d, n[1] + b * d) not in D["cizme"] for a, b in N4 for d in (1, 2)): pan[n] = OUT
    for n in arada(pan, {n for n in kus if n[1] > bb + 6 and n not in pan and (n[0] > 126 or i in (0, 1, 2, 3, 7, 8, 9))}): pan[n] = WOOL[1 if (n[0] * 3 + n[1] * 2) % 97 < 9 else 2] + (255,)   # kuşak ucunun altındaki uyluk
    yay(D["cizme"], arada(D["cizme"], {n for n in pan if n[1] > 240}), 4)
    for t, en in (("gomlek", 90), ("pantolon", 60), ("onluk", 30), ("kusak", 5), ("cizme", 8)):   # iğne deliği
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
    # ---- dış hat: siluetin kenarı koyu, iki piksel
    for t in ("kol", "uzak_kol", "cizme", "pantolon", "gomlek", "onluk", "kusak"):
        p = D[t]; al = {n for k in SIRA for n in D[k]}
        for n in [n for n in p if any((n[0] + a, n[1] + b) not in al for a, b in N4)]: p[n] = OUT
        for n in [n for n in p if p[n] != OUT and sum(p.get((n[0] + a, n[1] + b)) == OUT and (n[0] + 2 * a, n[1] + 2 * b) not in al for a, b in N4)]: p[n] = OUT
    I = {}
    for t, p in D.items():
        m = Image.new("RGBA", (W, H)); z = m.load(); seen = set()
        for n in p:                                                                        # kopuk kırıntı
            if n in seen: continue
            g = [n]; seen.add(n)
            for x, y in g:
                for a, b in N8:
                    k = (x + a, y + b)
                    if k in p and k not in seen: seen.add(k); g.append(k)
            if len(g) >= (60 if t in ("gomlek", "pantolon") else 25):
                for k in g: z[k] = p[k]
        I[t] = m
    # ---- duruştan gelen katı parçalar
    d = {t: Image.open(f"{K}/{t}.png").convert("RGBA") for t in ("bas", "yuz", "kilic", "kor")}; yb = d["yuz"].getbbox(); hx, hy = burun - 3 - yb[2] + 1, cene + 1 - yb[3] + 1
    I["bas"].alpha_composite(sac(d["bas"], SAC_X[i], SAC_Y[i]), (hx, hy)); I["yuz"].alpha_composite(d["yuz"], (hx, hy))
    I["kilic"].alpha_composite(d["kilic"], (90, bb - 148)); b = d["kor"].getbbox(); I["kor"].alpha_composite(d["kor"].crop(b), (kx - (b[2] - b[0]) // 2, ky - (b[3] - b[1]) // 2))
    z = I["kin"].load(); dx, dy_ = ux - gx, uy_ - gy
    for y in range(H):
        for x in range(50, 152):
            u = ((x - gx) * dx + (y - gy) * dy_) / n_; v = ((x - gx) * dy_ - (y - gy) * dx) / n_ * -1; w = 8 - 2.6 * max(0, u / n_) if u < n_ - 9 else math.sqrt(max(0, 1 - ((u - n_ + 9) / 9) ** 2)) * 5.5
            if 0 <= u <= n_ and abs(v) <= w:
                z[x, y] = OUT if abs(v) > w - 2 or u > n_ - 2 or n_ - 15 < u < n_ - 13 else SHEATH[3 if v < -w * .25 and u < n_ - 13 else 2 if v < w * .35 else 1] + (255,)
    kay = FOOT[1] - I["cizme"].getbbox()[3] if i in YERDE else 1; t = Image.new("RGBA", (W, H))
    for k in SIRA:
        j = Image.new("RGBA", (W, H)); j.paste(I[k], (0, kay)); j.save(f"{DST}/{k}/{i:02d}.png"); t.alpha_composite(j)
    t.save(f"{DST}/birlikte/{i:02d}.png"); return i, "kay", kay, "bas", (hx, hy + kay), t.getbbox(), "renk", len(t.getcolors(99999)) - 1


if __name__ == "__main__":
    for t in SIRA + ["birlikte"]: os.makedirs(f"{DST}/{t}", exist_ok=True)
    json.dump({"sira": SIRA, "video": "demirci_run_v2.mp4", "video_kareleri": VIDEO, "ms": MS, "ayak": FOOT}, open(f"{DST}/klip.json", "w"), indent=1)
    with Pool(8) as po: print(*po.map(kare, range(len(MS))), sep="\n")
