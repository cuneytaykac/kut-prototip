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
 "jump_rise": {"bel": 143,
  "kol": [[(112,60),(150,62),(162,66),(167,78),(167,90),(160,95),(140,95),(124,99),(122,110),(123,138),(116,147),(90,150),(90,80)]],
  "uzak_kol": [[(199,88),(212,100),(216,115),(240,100),(255,98),(270,110),(268,130),(230,152),(196,152),(184,130),(189,120),(196,110),(197,96)]],
  "bas": [[(150,10),(235,10),(235,85),(198,81),(193,83),(188,98),(184,88),(179,76),(172,72),(165,72),(150,60)]],
  "yuz": [[(192,52),(218,50),(220,82),(198,82),(192,66)]], "kilic": [[(170,151),(198,149),(198,164),(176,164),(171,163)]],
  "kin": [[(45,160),(100,160),(118,163),(118,178),(100,185),(45,195)]],
  "cizme": [[(95,246),(100,250),(106,256),(116,262),(116,275),(95,325),(55,325),(55,270),(85,255)], [(138,224),(180,221),(180,232),(184,241),(165,250),(168,275),(138,278)]],
  "kusak": [[(125,122),(176,140),(176,155),(158,152),(145,190),(118,203),(104,195),(118,178),(136,150),(125,138)]],
  "onluk": [[(132,141),(170,150),(180,164),(222,198),(222,214),(180,218),(148,227),(138,195),(138,170)]], "kuyruk": [[(136,138),(106,160),(112,164),(128,164),(136,152)]],
  "dolgu": {"gomlek": [(142,70),(168,68),(196,90),(196,110),(184,132),(172,142),(134,126),(140,96)], "onluk": [(136,124),(176,140),(172,168),(144,172),(134,142)],
            "pantolon": [(134,140),(170,150),(212,200),(216,212),(150,220),(120,200),(118,165)]}},
 "jump_fall": {"bel": 144,
  "kol": [[(80,70),(118,62),(130,68),(135,82),(132,95),(120,97),(108,100),(100,110),(88,118),(82,140),(82,162),(45,162),(45,130),(58,95)]],
  "uzak_kol": [[(172,66),(182,68),(198,84),(208,78),(205,56),(245,50),(245,80),(210,122),(190,122),(180,114),(176,113),(175,100),(173,80)]],
  "bas": [[(105,0),(185,0),(185,61),(161,61),(160,66),(163,72),(164,80),(160,80),(152,67),(144,62),(136,60),(105,60)]],
  "yuz": [[(150,33),(170,30),(178,38),(176,62),(156,62),(150,52)]], "kilic": [[(172,134),(186,142),(190,130),(203,130),(203,145),(188,152),(187,162),(180,162),(174,146)]],
  "kin": [[(48,165),(118,168),(122,170),(122,184),(116,188),(48,192)]],
  "cizme": [[(50,195),(90,200),(107,204),(107,232),(95,235),(75,252),(50,252)], [(160,268),(170,268),(184,262),(188,262),(194,295),(225,296),(225,312),(180,333),(170,333)]],
  "kusak": [[(126,128),(175,130),(175,145),(156,146),(153,175),(122,203),(106,203),(112,185),(140,155),(126,146)]],
  "onluk": [[(130,142),(172,143),(183,155),(184,185),(203,232),(203,245),(188,245),(184,238),(150,246),(146,246),(140,215),(136,190),(138,162)]], "kuyruk": [[(134,142),(112,160),(112,170),(124,170),(136,152)]],
  "dolgu": {"gomlek": [(122,68),(136,62),(172,70),(176,112),(172,130),(128,128),(120,100)], "onluk": [(128,124),(174,128),(174,160),(138,170),(130,146)],
            "pantolon": [(130,144),(172,146),(184,238),(152,242),(136,200),(122,186),(122,168)]}},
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
        json.dump({"sira": SIRA, "kaynak": "demirci_jump_resim_v2.png", "dizi": [0], "ms": [SURE[ad]], "ayak": ayar[ad]["ayak"]}, open(f"{D}/klip.json", "w"), indent=1)
        print(ad, {t: len(K[t]) for t in SIRA})
