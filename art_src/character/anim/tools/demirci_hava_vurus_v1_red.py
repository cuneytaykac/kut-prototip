"""Havada vuruş ve aşağı vuruş duruşlarını (Seedream, birer görsel) oyun boyuna indirir, 13 katmana ayırır, önizler. OYUNA PAKETLENMEZ.

Ölçek: baş boyu koşu karesiyle eşit. Renk: her katman yalnız kendi parçasının oyundaki renklerine eşlenir. Katmanlar üst üste gelince kare birebir aynıdır; denetlenir.
Kök (ayak) noktası: Kor, zıplamadaki Kor'la aynı yere gelir. Havada vuruşun belindeki ikinci kabza "kin" katmanındadır (silinmedi).
Çıktı: demirci_{air,down}_attack_katman_v1_red/, demirci_hava_vurus_onizleme_red.png. Çalıştır (anim klasöründe):  python tools/demirci_hava_vurus_v1_red.py
"""
import glob, json, math, os, re
from PIL import Image, ImageDraw, ImageFont
import demirci_ortak as O
from demirci_ortak import N4, R2N, sm
from demirci_yesil_kare import A, maske, parcalar
SIRA = ["uzak_kol", "kin", "cizme", "pantolon", "bas", "yuz", "gomlek", "onluk", "kilic", "namlu", "kusak", "kor", "kol"]; Z = {t: i for i, t in enumerate(SIRA)}
D = {"air": dict(ad="demirci_hava_vurus_v1_red", tepe=133, cene=637, WH=(320, 330), kor=(161, 107), bel=150, zip=("jump_rise", 5),
  kol=[[(80,76),(100,76),(120,72),(134,76),(139,95),(128,104),(112,106),(106,112),(90,113),(90,145),(92,160),(84,170),(60,168),(58,105),(68,86)]],
  uzak_kol=[[(178,114),(188,120),(200,114),(222,102),(232,106),(235,118),(234,126),(218,131),(200,140),(192,148),(180,154),(166,149),(158,135),(162,124),(172,117)]],
  kilic=[[(229,94),(238,93),(240,108),(243,124),(246,134),(236,134),(231,112)],[(198,119),(206,117),(218,113),(219,121),(206,127),(199,127)]], namlu=[[(239,106),(290,94),(303,99),(294,111),(241,121)]],
  bas=[[(120,4),(198,4),(198,50),(190,54),(188,60),(182,72),(170,73),(165,71),(160,82),(148,71),(138,66),(118,60)]], yuz=[[(150,42),(170,42),(184,42),(190,56),(182,73),(168,71),(158,62),(150,56)]],
  kusak=[[(104,139),(148,151),(146,164),(130,163),(128,176),(110,196),(92,220),(76,210),(94,190),(112,172),(118,160),(100,152)]], kabza2=[[(145,159),(150,162),(170,157),(173,170),(152,175),(148,177),(144,168)]],
  kin=[[(32,208),(60,192),(91,180),(91,197),(74,203),(50,216),(32,213)],[(100,153),(108,158),(107,170),(98,180),(82,180),(84,172)]],
  cizme=[[(16,238),(40,238),(66,233),(74,258),(44,270),(34,294),(16,294)],[(138,243),(156,262),(136,276),(138,310),(120,312),(108,290),(100,272),(112,260),(122,258)]],
  onluk=[[(139,116),(164,120),(160,138),(150,152),(120,143),(128,134)],[(134,72),(142,78),(148,95),(149,118),(141,118),(141,95)],[(130,163),(146,164),(152,175),(158,182),(200,219),(196,233),(182,231),(160,242),(150,240),(140,215),(124,190),(122,184),(130,172)],[(107,158),(118,160),(112,172),(108,174)]]),
 "down": dict(ad="demirci_asagi_vurus_v1_red", tepe=145, cene=582, WH=(280, 350), kor=(158, 118), bel=155, zip=("jump_fall", 2),
  kol=[[(112,98),(124,92),(140,95),(150,108),(153,122),(166,128),(172,131),(198,133),(209,130),(222,129),(229,134),(226,152),(205,152),(178,154),(150,151),(138,136),(122,120),(114,108)]],
  uzak_kol=[[(176,121),(187,128),(200,122),(204,106),(224,104),(229,114),(228,130),(209,131),(198,134),(172,131),(167,129)],[(178,151),(192,151),(190,158),(181,158)]],
  kilic=[[(208,90),(226,90),(226,104),(220,106),(212,106),(208,102)],[(211,123),(222,123),(222,129),(213,129)],[(192,152),(242,152),(242,164),(224,164),(224,160),(210,160),(210,164),(192,164)]], namlu=[[(209,160),(225,160),(225,316),(218,328),(209,314)]],
  bas=[[(136,32),(210,32),(210,90),(190,92),(186,102),(170,102),(165,95),(157,100),(149,90),(138,86)]], yuz=[[(155,68),(188,70),(192,90),(180,102),(168,98),(162,86),(156,82)]],
  kusak=[[(97,147),(140,161),(138,172),(114,171),(114,186),(90,224),(72,224),(82,200),(102,172),(90,160)]], kabza2=[], kin=[[(38,212),(60,196),(85,183),(85,201),(66,211),(52,222),(38,222)],[(90,159),(97,164),(96,174),(88,182),(80,184),(82,172)]],
  cizme=[[(71,258),(92,272),(76,296),(77,331),(48,332),(48,288),(60,280)],[(160,224),(182,238),(158,252),(168,276),(160,285),(148,280),(138,264),(126,254),(134,244),(150,234)]],
  onluk=[[(130,132),(152,148),(146,158),(138,162),(98,150),(116,143)],[(126,90),(140,91),(152,108),(155,118),(148,110),(138,97)],[(113,171),(140,166),(150,176),(180,183),(205,200),(170,214),(144,239),(132,228),(118,232),(119,212),(109,196),(113,186)],[(96,164),(103,172),(98,180)]])}


def ham(d):
    """Hücrenin orta rengi, palet olmadan (demirci_yesil_kare.indir ile aynı seçim)."""
    W, H = d["WH"]; im = Image.open(f"{A}/{d['ad']}.png").convert("RGB"); w, h = im.size; p = im.load(); ic = bytearray(w * h); P = {}
    for n in parcalar(maske(im), 400)[0]: ic[n] = 1
    x0, y0, x1, y1 = Image.frombytes("L", (w, h), bytes(255 * v for v in ic)).getbbox(); b = Image.open(f"{A}/demirci_run_katman/bas/01.png").getbbox(); S = (d["cene"] - d["tepe"]) / (b[3] - b[1]); sol, ust = (x0 + x1) / 2 - W / 2 * S, y1 - (H - 20) * S
    for y in range(H):
        for x in range(W):
            a = [(e, j) for j in range(max(0, int(ust + y * S)), min(h, math.ceil(ust + (y + 1) * S))) for e in range(max(0, int(sol + x * S)), min(w, math.ceil(sol + (x + 1) * S)))]; v = [p[q] for q in a if ic[q[1] * w + q[0]]]
            if not a or len(v) < .5 * len(a): continue
            v = [c for c in v if c[1] <= max(c[0], c[2]) + 4] or [(c[0], max(c[0], c[2]), c[2]) for c in v]; dk = [c for c in v if sum(c) < 130]; u = dk if len(dk) >= .5 * len(v) else [c for c in v if sum(c) >= 130] or v
            P[(x, y)] = tuple(sorted(c[t] for c in u)[len(u) // 2] for t in range(3))
    return P


def etiket(d, P):
    R = {t: set().union(*map(O.poly, d[t])) if d[t] else set() for t in ("kol", "uzak_kol", "kilic", "namlu", "bas", "yuz", "kusak", "kabza2", "kin", "cizme", "onluk")}; L = {}
    for n, c in P.items():
        r = math.dist(n, d["kor"])
        if r < 5 or r < 7 and c[0] > 200 and c[0] > 1.6 * c[1] and c[2] < 60: L[n] = "kor"; continue
        for t in ("namlu", "kilic", "kol", "uzak_kol", "bas", "kusak", "cizme", "kabza2", "kin", "onluk"):
            if n in R[t]: L[n] = "kin" if t == "kabza2" else t; break
        else: L[n] = "gomlek" if n[1] < d["bel"] else "pantolon"
    sabit = ("kor", "kilic", "namlu")
    for _ in range(3):
        for n, t in list(L.items()):
            v = [L.get((n[0] + a, n[1] + e)) for a, e in R2N]; v = [q for q in v if q]; m = max(sorted(set(v)), key=v.count)
            if t not in sabit and m not in sabit and n not in R["kabza2"] and m != t and v.count(m) >= 2 * v.count(t) + 4: L[n] = m
    return L, R["yuz"], R["kabza2"]


def palet():
    P = {}
    for t in SIRA:
        s = {}
        for f in [f for k in ("idle", "run", "attack_1", "attack_2", "attack_3") for f in glob.glob(f"{A}/demirci_{k}_katman/{t}/*.png")]:
            for k, c in Image.open(f).convert("RGBA").getcolors(99999):
                if c[3]: s[c[:3]] = s.get(c[:3], 0) + k
        top = sum(s.values()); P[t] = [c for c, k in s.items() if k > top * .0008 and not (t in ("kol", "uzak_kol", "gomlek") and c[0] > 85 and c[0] > 2.1 * c[1])]      # kol ve gömlekte kırmızı yok
    return P


def en(c, pal): return min(pal, key=lambda v: 2 * (v[0] - c[0]) ** 2 + 4 * (v[1] - c[1]) ** 2 + 3 * (v[2] - c[2]) ** 2 + (sum(v) - sum(c)) ** 2 / 9)


def kur(ad, PAL):
    d = D[ad]; W, H = O.W, O.H = d["WH"]; P = ham(d); L, yuz, k2 = etiket(d, P); K = {t: {} for t in SIRA}; bag = lambda c: c[0] > 130 and c[1] < .62 * c[0] and c[2] < .48 * c[0]
    for n, t in L.items(): K[t][n] = en(P[n], [v for v in PAL["yuz"] if not bag(v)] if t == "bas" and n in yuz else PAL["kilic"] if n in k2 else PAL[t])
    C = {n: K[t][n] for n, t in L.items()}; K["yuz"] = {n: c for n, c in K["bas"].items() if n in yuz}
    for t in ("gomlek", "onluk", "pantolon"):                  # üst katmanın örttüğü yer: katmanın kendi orta rengi; tam giyimde görünmez
        c = sorted((c for c in K[t].values() if sm(c) > 76), key=sm); u = {q for q, e in L.items() if Z[e] > Z[t]}; K[t].update({q: c[len(c) // 2] for q in O.arada(K[t], u)})
    top = Image.new("RGBA", (W, H)); asil = Image.new("RGBA", (W, H)); z = asil.load(); V = f"{A}/demirci_{ad}_attack_katman_v1_red"
    for n, c in C.items(): z[n] = c + (255,)
    for t in SIRA:
        j = Image.new("RGBA", (W, H)); z = j.load()
        for n, c in K[t].items(): z[n] = c + (255,)
        os.makedirs(f"{V}/{t}", exist_ok=True); j.save(f"{V}/{t}/00.png"); top.alpha_composite(j)
    assert top.tobytes() == asil.tobytes(), "katmanlar kareyle aynı değil"; os.makedirs(f"{V}/birlikte", exist_ok=True); top.save(f"{V}/birlikte/00.png")
    k, i = d["zip"]; a = json.load(open(f"{A}/demirci_{k}_katman/klip.json"))["ayak"]; b = Image.open(f"{A}/demirci_{k}_katman/kor/{i:02d}.png").getbbox(); q = Image.open(f"{V}/kor/00.png").getbbox(); ayak = [round((q[0] + q[2] - b[0] - b[2]) / 2 + a[0]), round((q[1] + q[3] - b[1] - b[3]) / 2 + a[1])]
    json.dump({"sira": SIRA, "kaynak": d["ad"] + ".png", "dizi": [0], "ms": [100], "ayak": ayak}, open(f"{V}/klip.json", "w"), indent=1)
    s = [n for n, t in L.items() if t in ("kilic", "namlu")]; n = [n for n, t in L.items() if t == "namlu"]; u = max(s, key=lambda a: math.dist(a, s[0])); v = max(s, key=lambda a: math.dist(a, u)); f = lambda q: "%.1f" % q; bx = [f((min(x for x, _ in n) - ayak[0]) / 8), f((max(x for x, _ in n) - ayak[0]) / 8), f((min(y for _, y in n) - ayak[1]) / 8), f((max(y for _, y in n) - ayak[1]) / 8)]
    print(ad, {t: len(K[t]) for t in SIRA}, "kılıç boyu", round(math.dist(u, v)), "px; ayak", ayak, "namlu kutusu (dünya birimi x0 x1 y0 y1)", bx); e = Image.new("RGBA", (W, H)); z = e.load()
    RK = {"uzak_kol": (90, 200, 255), "kin": (255, 140, 0), "cizme": (140, 90, 40), "pantolon": (100, 160, 60), "bas": (255, 220, 120), "gomlek": (200, 150, 255), "onluk": (110, 110, 110), "kilic": (255, 0, 255), "namlu": (255, 255, 255), "kusak": (220, 30, 30), "kor": (255, 255, 0), "kol": (0, 110, 255)}
    for q, t in L.items(): z[q] = RK[t] + (255,)
    return top, ayak, e, n


if __name__ == "__main__":
    PAL = palet(); R = {ad: kur(ad, PAL) for ad in D}; al = open(f"{A}/../../../data/player_combo.tres", encoding="utf-8").read().split('id="Step_1"')[1].split("[sub_resource")[0]; g = lambda k: [float(x) for x in re.search(k + r" = Vector2\((.*?)\)", al)[1].split(",")]; (bw, bh), (ox, oy) = g("hitbox_size"), g("hitbox_offset"); box = [(ox - bw / 2) * 8, (oy - bh / 2) * 8, (ox + bw / 2) * 8, (oy + bh / 2) * 8]
    n = R["air"][3]; a = R["air"][1]; print("havada vuruş: namlunun alan içindeki payı %%%d" % (100 * sum(box[0] <= x - a[0] < box[2] and box[1] <= y - a[1] < box[3] for x, y in n) / len(n)))
    zp = lambda k, i: (Image.open(f"{A}/demirci_{k}_katman/birlikte/{i:02d}.png").convert("RGBA"), json.load(open(f"{A}/demirci_{k}_katman/klip.json"))["ayak"])
    SUT = [("yükselme", *zp("jump_rise", 5), None), ("HAVADA VURUŞ", R["air"][0], R["air"][1], box), ("şimdi oyunda: 1. vuruş", *zp("attack_1", 2), box), ("düşme", *zp("jump_fall", 2), None), ("AŞAĞI VURUŞ", R["down"][0], R["down"][1], None)]
    f, fb = ImageFont.truetype("arial.ttf", 17), ImageFont.truetype("arialbd.ttf", 19); w = 400; P = Image.new("RGB", (w * 5, 30 + 225 + 420 + 60), (150, 151, 156)); d = ImageDraw.Draw(P)
    for i, (ad, im, ay, kutu) in enumerate(SUT):
        X = i * w; d.text((X + 10, 6), ad, font=fb, fill=(20, 20, 20))
        for s, ty in ((.5, 225), (1, 225 + 415)):                # üstte oyundaki ekran boyu (147 px), altta çizildiği boy
            j = im.resize((round(im.width * s), round(im.height * s)), Image.NEAREST); cx = X + 165; P.paste(j, (round(cx - ay[0] * s), round(ty - ay[1] * s)), j); d.line([(X + 20, ty), (X + w - 20, ty)], fill=(110, 112, 118))
            if kutu: d.rectangle([cx + kutu[0] * s, ty + kutu[1] * s, cx + kutu[2] * s, ty + kutu[3] * s], outline=(225, 30, 30), width=2)
    d.text((10, P.height - 48), "Üst sıra oyundaki ekran boyu, alt sıra 2 katı. Çizgi: karakterin kökü (ayak tabanı). Kırmızı: kodun havada da kullandığı 1. vuruş alanı. Kodda ayrı havada vuruş ve aşağı vuruş alanı YOK.", font=f, fill=(20, 20, 20))
    P.save(f"{A}/demirci_hava_vurus_onizleme_red.png"); e = Image.new("RGB", (640, 350), (40, 60, 50)); e.paste(R["air"][2], (0, 0), R["air"][2]); e.paste(R["down"][2], (340, 0), R["down"][2]); e.resize((1280, 700), 0).save(f"{A}/demirci_hava_vurus_etiket_red.png")
