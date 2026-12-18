"""Görselden gelen üç zıplama duruşunu 12 katmana ayırır. Katmanlar üst üste gelince kare birebir aynıdır (denetlenir).

Girdi : demirci_jump_resim_kare/ (demirci_resim_kare.py), demirci_jump_resim.json (ayak noktası)
Çıktı : demirci_jump_{rise,fall,land}_katman/<ad>/00.png, birlikte/00.png, klip.json
Üstteki katman çıkarılınca görünen yerler katmanın kendi orta rengiyle düz doldurulur; tam giyimde görünmez.
Çalıştır (anim klasöründe):  python tools/demirci_resim_katman.py
"""
import json, math, os
from PIL import Image
from demirci_ortak import poly, SIRA, Z, N4, N8, R2N, sm, kr, W, H
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SURE = {"jump_rise": 200, "jump_fall": 200, "jump_land": 240}        # iniş 1,6 kat hızla oynar: ekranda 150 ms
# Elle çizilen sınırlar. bel: gömleğin bittiği satır, kuyruk: gömleğin kuşak altındaki eteği, dolgu: üst katmanın örttüğü yerler
B = {
 "jump_rise": {"bel": 175,
  "kol": [[(55,11),(94,27),(97,40),(92,53),(93,71),(94,87),(98,92),(106,102),(109,112),(108,124),(104,140),(98,140),(87,127),(73,116),(55,90)]],
  "uzak_kol": [[(146,11),(181,11),(181,79),(177,98),(171,113),(158,128),(156,127),(154,116),(148,103),(144,92),(150,83),(152,74),(152,40),(146,32)]],
  "bas": [[(108,33),(134,33),(147,50),(147,73),(142,73),(142,94),(132,98),(132,108),(112,103),(105,100),(102,92),(97,91),(94,84),(94,71),(91,67),(91,53),(97,45)]],
  "yuz": [[(114,67),(139,61),(142,73),(141,94),(118,92),(112,79)]],
  "kilic": [[(163,175),(171,179),(184,166),(194,166),(194,178),(173,190),(163,184)]],
  "kin": [[(76,221),(114,201),(114,223),(93,238),(76,238)]],
  "cizme": [[(164,248),(194,257),(188,274),(181,284),(188,324),(147,324),(147,274),(162,274)], [(204,248),(221,248),(213,282),(225,298),(225,308),(210,308),(183,287),(187,270),(194,257)]],
  "kusak": [[(115,169),(163,167),(163,184),(144,186),(144,200),(135,239),(117,239),(117,224),(131,186),(115,192)]],
  "onluk": [[(124,138),(159,138),(164,166),(164,182),(179,190),(234,195),(234,216),(226,213),(202,213),(188,229),(142,212),(121,206),(121,187),(116,174)]],
  "kuyruk": [[(114,179),(127,179),(121,211),(118,223),(113,223)]],
  "dolgu": {"gomlek": [(105,103),(144,102),(154,116),(158,140),(163,166),(117,173),(100,140),(106,124)], "onluk": [(116,169),(163,167),(164,184),(142,195),(121,192)], "pantolon": [(117,182),(163,182),(223,207),(223,221),(166,240),(134,237),(118,221)]}},
 "jump_fall": {"bel": 168,
  "kol": [[(56,144),(80,139),(105,120),(112,108),(119,107),(127,106),(158,96),(160,107),(157,120),(144,127),(134,137),(122,138),(115,149),(91,168),(80,174),(56,174)]],
  "uzak_kol": [[(194,105),(202,107),(208,120),(212,130),(222,132),(222,108),(252,108),(252,130),(222,158),(213,165),(199,158),(194,146),(193,134),(195,120)]],
  "bas": [[(140,27),(214,27),(214,63),(207,70),(206,89),(188,89),(187,94),(182,99),(175,93),(168,89),(160,88),(149,88),(140,68)]],
  "yuz": [[(185,64),(201,60),(207,71),(202,89),(188,87),(180,75)]],
  "kilic": [[(180,172),(185,177),(197,169),(208,169),(208,181),(188,185),(187,191),(182,191)]],
  "kin": [[(81,219),(110,200),(134,191),(135,207),(99,230),(81,230)]],
  "cizme": [[(129,253),(147,265),(157,272),(160,276),(138,291),(139,321),(96,321),(96,277),(112,277)]],
  "kusak": [[(138,155),(181,163),(181,177),(166,176),(156,231),(140,231),(153,177),(137,169)], [(81,84),(103,84),(118,90),(130,103),(127,106),(118,107),(115,106),(81,106)]],
  "onluk": [[(169,133),(194,133),(189,164),(182,177),(197,253),(195,260),(149,255),(151,227),(150,191),(143,175),(143,169),(146,158),(160,149)]],
  "kuyruk": [[(138,168),(145,172),(146,182),(139,193),(125,193)]],
  "dolgu": {"gomlek": [(160,94),(189,91),(196,108),(194,134),(189,165),(140,156),(143,127),(156,103)], "onluk": [(143,156),(181,162),(182,180),(163,187),(147,189),(144,172)], "pantolon": [(139,168),(180,172),(191,253),(151,253),(137,230),(134,191)]}},
 "jump_land": {"bel": 236,
  "kol": [[(108,198),(120,186),(140,163),(151,160),(156,173),(155,187),(150,197),(138,207),(132,218),(121,222),(116,240),(112,275),(80,275),(80,215),(100,205)]],
  "uzak_kol": [[(190,163),(197,166),(205,185),(212,200),(224,215),(224,230),(216,232),(196,232),(189,222),(183,212),(188,202),(190,190)]],
  "bas": [[(135,90),(212,90),(212,158),(184,157),(180,166),(180,179),(177,179),(174,167),(165,157),(157,154),(135,156)]],
  "yuz": [[(182,133),(195,131),(203,141),(197,158),(182,158),(176,148)]], "kilic": [[(172,227),(176,228),(180,234),(186,229),(197,229),(197,233),(180,238),(175,238)]], "kin": [],
  "cizme": [[(87,278),(110,278),(117,281),(125,287),(131,284),(130,308),(112,302),(110,322),(86,322)], [(200,274),(213,274),(204,297),(223,306),(223,318),(177,318),(177,300),(185,286),(193,284)]],
  "kusak": [[(130,220),(173,225),(173,237),(156,239),(154,254),(140,272),(126,288),(115,284),(118,278),(128,264),(143,240),(129,236)]],
  "onluk": [[(133,235),(172,233),(216,231),(215,236),(204,267),(194,281),(174,293),(169,284),(152,263),(140,250)]], "kuyruk": [[(135,234),(128,234),(116,254),(122,257),(130,253),(139,245)]],
  "dolgu": {"gomlek": [(150,160),(160,156),(190,164),(190,200),(182,212),(172,226),(132,221),(138,207)], "onluk": [(133,216),(172,222),(172,238),(146,250),(132,236)],
            "pantolon": [(132,234),(172,234),(208,236),(198,268),(174,288),(164,290),(142,280),(124,268)]}},
}


def etiket(b, P, kor):
    R = {t: set().union(*[poly(q) for q in b[t]]) if b[t] else set() for t in ("kol", "uzak_kol", "bas", "yuz", "kilic", "kin", "cizme", "kusak", "onluk", "kuyruk")}; L = {}; koyu = []
    for n, c in P.items():
        l = sm(c); r = math.hypot(n[0] - kor[0], n[1] - kor[1])
        if r < 5 or r < 9 and c[0] > 130 and c[0] > 1.5 * c[1]: L[n] = "kor"
        elif n in R["bas"]: L[n] = "bas"
        elif n in R["kol"]: L[n] = "kol"
        elif n in R["uzak_kol"]: L[n] = "uzak_kol"
        elif n in R["kusak"] and c[0] > 1.6 * c[1] and c[0] > 84: L[n] = "kusak"
        elif n in R["kilic"]: L[n] = "kilic"
        elif n in R["kin"]: L[n] = "kin"
        elif l < 76: koyu.append(n)
        elif n in R["onluk"] and kr(c) <= .3: L[n] = "onluk"
        elif n in R["cizme"]: L[n] = "cizme"
        elif n[1] <= b["bel"] and n not in R["kuyruk"]: L[n] = "gomlek" if kr(c) > .25 else "onluk"
        else: L[n] = "gomlek" if n in R["kuyruk"] and l > 100 else "pantolon"
    sabit = ("kol", "uzak_kol", "bas", "kor", "kilic", "kin")
    for _ in range(4):
        for (x, y), t in list(L.items()):
            if t in sabit: continue
            v = [L.get((x + a, y + b_)) for a, b_ in R2N]; v = [q for q in v if q and q not in sabit]
            if v:
                m = max(sorted(set(v)), key=v.count)
                if m != t and v.count(m) >= 2 * v.count(t) + 3: L[(x, y)] = m
    while koyu:                                                # koyu çizgi: yanındaki en öndeki parçanın
        new = {}
        for x, y in koyu:
            v = [L[(x + a, y + b_)] for a, b_ in R2N if (x + a, y + b_) in L]
            if v: new[(x, y)] = max(v, key=Z.get)
        if not new: L.update({n: "pantolon" for n in koyu}); break
        L.update(new); koyu = [n for n in koyu if n not in new]
    for t, kal, en in (("pantolon", 2, 260), ("onluk", 2, 80), ("cizme", 2, 400), ("gomlek", 2, 60), ("kusak", 1, 40), ("kin", 1, 60), ("uzak_kol", 1, 40), ("kol", 1, 40)):
        kalan = {n for n, q in L.items() if q == t}; ob = []
        while kalan:
            g = [kalan.pop()]
            for x, y in g:
                for a, b_ in N8:
                    if (x + a, y + b_) in kalan: kalan.remove((x + a, y + b_)); g.append((x + a, y + b_))
            ob.append(g)
        for g in sorted(ob, key=len, reverse=True)[kal:]:
            v = [L.get((x + a, y + b_)) for x, y in g for a, b_ in N4]; v = [q for q in v if q and q != t]
            if len(g) < en and v: m = max(sorted(set(v)), key=v.count); L.update({n: m for n in g})
    return L, R["yuz"]


if __name__ == "__main__":
    bilgi = json.load(open(f"{A}/demirci_jump_resim_kare/klip.json")); ayar = {a["ad"]: a for a in json.load(open(f"{A}/demirci_jump_resim.json"))}
    for i, v in enumerate(bilgi):
        ad = v["ad"]; T = Image.open(f"{A}/demirci_jump_resim_kare/{i:02d}.png").convert("RGBA"); p = T.load(); P = {(x, y): p[x, y][:3] for y in range(H) for x in range(W) if p[x, y][3]}
        L, yuz = etiket(B[ad], P, v["kor"]); K = {t: {} for t in SIRA}
        for n, t in L.items(): K[t][n] = P[n]
        K["yuz"] = {n: c for n, c in K["bas"].items() if n in yuz}
        for t, q in B[ad]["dolgu"].items():
            hed = poly(q); c = sorted((c for c in K[t].values() if sm(c) > 76), key=sm); orta = c[len(c) // 2]; ust = {n for n, e in L.items() if Z[e] > Z[t]}
            for n in hed & ust: K[t][n] = orta
        D = f"{A}/demirci_{ad}_katman"; t_ = Image.new("RGBA", (W, H))
        for t in SIRA:
            j = Image.new("RGBA", (W, H)); z = j.load()
            for n, c in K[t].items(): z[n] = c + (255,)
            os.makedirs(f"{D}/{t}", exist_ok=True); j.save(f"{D}/{t}/00.png"); t_.alpha_composite(j)
        assert t_.tobytes() == T.tobytes(), (ad, "katmanlar kareyle aynı değil")
        os.makedirs(f"{D}/birlikte", exist_ok=True); t_.save(f"{D}/birlikte/00.png")
        json.dump({"sira": SIRA, "kaynak": ayar[ad]["gorsel"], "dizi": [0], "ms": [SURE[ad]], "ayak": ayar[ad]["ayak"]}, open(f"{D}/klip.json", "w"), indent=1)
        print(ad, {t: len(K[t]) for t in SIRA})
