"""Elle asılıp çıkma klibi (ledge_climb, 2. hâl): asılı duruş resmi + zıplama videosunun 20 ve 22. kareleri + tutunma videosunun çıkış kareleri, 13 katman.

Kareler bütün hâlinde köşeye yerleştirilir; parça oynatılmaz, boyanmaz. Resmin renkleri dash'teki gibi parçanın bekleme ve koşudaki renklerine eşlenir.
Katmanlar üst üste gelince kare birebir aynıdır; denetlenir. Kök bütün karelerde aynı: köşe + (9,9, 0) birim.
Çıktı: demirci_ledge_climb_katman/, demirci_tutunma2_etiket.png. Eski klip: demirci_ledge_climb_katman_v1/
Çalıştır (anim klasöründe): python tools/demirci_tutunma2_katman.py
"""
import json, math, os
from PIL import Image, ImageDraw
import demirci_ortak as O
import demirci_jump_video_katman as JV
import demirci_dash_katman as DK
from demirci_ortak import sm, R2N
from demirci_tutunma2_resim import kaynak, S
from demirci_yesil_kare import A
SIRA = ["uzak_kol", "kin", "cizme", "pantolon", "bas", "yuz", "gomlek", "onluk", "kilic", "namlu", "kusak", "kor", "kol"]; Z = {t: i for i, t in enumerate(SIRA)}
W, H = 440, 900; KOSE, SON = (217, 503), (296, 503); D = f"{A}/demirci_ledge_climb_katman"
# (kaynak, kare, süre ms, karedeki köşe)
KARE = [("resim", 0, 60, (74, 18)), ("zip", 20, 45, (199, 50)), ("zip", 22, 35, (196, 84)),
        ("tut", 26, 40, KOSE), ("tut", 34, 30, KOSE), ("tut", 42, 30, KOSE), ("tut", 47, 25, KOSE), ("tut", 51, 30, KOSE), ("tut", 63, 25, KOSE), ("tut", 67, 25, KOSE), ("tut", 71, 20, KOSE)]
ASILI = {  # 130x400, demirci_tutunma2_asili_kare.png
 "kol": [[(88,24),(92,20),(104,19),(114,25),(113,30),(110,36),(112,44),(109,54),(109,80),(104,90),(99,124),(103,127),(102,132),(97,141),(94,160),(88,172),(84,185),(82,200),(78,210),(70,215),(66,210),(62,200),(62,190),(64,170),(67,153),(70,142),(74,133),(75,118),(80,116),(84,100),(84,80),(88,72),(92,45),(88,38)]],
 "kilic": [[(66,228),(84,228),(84,224),(94,224),(94,236),(84,240),(84,246),(74,246),(68,238)]],
 "uzak_kol": [[(55,8),(66,5),(79,11),(79,28),(76,34),(75,46),(74,70),(68,72),(67,90),(60,93),(60,82),(50,87),(50,70),(48,60),(55,46),(56,20)]],
 "bas": [[(0,78),(50,78),(62,80),(76,90),(77,108),(73,112),(73,140),(68,141),(60,142),(59,150),(54,154),(50,162),(46,168),(42,160),(40,150),(22,146),(10,140),(0,125)]],
 "kusak": [[(21,214),(73,218),(73,230),(60,236),(36,235),(36,286),(20,290),(21,250),(30,233),(20,230)], [(20,280),(20,301),(14,306),(2,301),(4,294)]],
 "cizme": [[(36,336),(57,330),(62,340),(71,365),(66,390),(56,397),(38,397),(38,380),(44,365),(40,345)], [(80,300),(106,296),(106,312),(118,322),(118,335),(108,338),(94,334),(80,316)]],
 "kin": [[(14,230),(22,229),(22,249),(13,249)], [(69,243),(84,246),(83,251),(70,255)], [(73,284),(82,284),(81,301),(73,301)]],
 "onluk": [[(27,188),(62,190),(64,202),(72,215),(72,221),(22,217),(25,200)], [(17,230),(24,232),(36,232),(62,234),(68,228),(69,255),(73,285),(77,300),(76,312),(60,316),(24,314),(20,305),(17,290)], [(40,152),(38,160),(34,188),(30,189),(30,172),(33,160)], [(60,150),(68,150),(62,190),(56,190),(58,168)]]}
YUZ = [(50,104),(66,102),(73,112),(73,140),(60,142),(46,138),(46,120)]; KOR = (45, 177)
JV.B[20] = {"bel": (147,180,195,176), "boyun": (149,80,168,96), "diz": (200,290), "uc": [(142,204),(142,222),(139,260),(130,282),(114,276),(114,255),(132,212)],
 "kol": [(142,92),(152,100),(162,105),(166,98),(170,86),(176,78),(177,62),(179,50),(186,48),(199,54),(199,60),(194,62),(192,78),(188,92),(184,108),(180,113),(172,124),(169,129),(158,128),(158,134),(148,133),(131,124),(127,112),(128,100),(134,92)],
 "uzak_kol": [(187,90),(194,91),(209,89),(210,96),(210,72),(200,60),(197,48),(200,37),(222,41),(226,54),(236,88),(236,116),(222,124),(194,127),(190,118),(188,104)],
 "bas": [(115,15),(190,15),(190,49),(179,49),(177,62),(177,80),(171,84),(166,94),(158,90),(150,88),(140,86),(115,86)], "yuz": [(158,50),(178,50),(177,80),(170,84),(160,78),(152,68)],
 "kilic": [(198,176),(210,156),(222,158),(221,168),(206,182),(212,186),(210,192),(202,188),(200,180)], "kin": [(200,186),(211,188),(210,194),(201,200)],
 "arka": [(142,178),(152,178),(151,190),(147,204),(145,222),(146,252),(139,258),(139,215),(141,196)],
 "onluk": [(153,180),(199,178),(206,230),(206,274),(180,278),(154,275),(153,210)],
 "cizme": [(138,288),(150,294),(162,298),(172,290),(186,296),(196,294),(190,302),(178,330),(178,362),(120,362),(120,310)]}


def poly(v): return set().union(*map(O.poly, v))


def asili():
    """Resim: hücrenin orta rengi (dash ile aynı seçim), sonra parçanın kendi renkleri."""
    O.W, O.H = 130, 400; im, m = kaynak(); w, h = im.size; p, z = im.load(), m.load(); k = Image.eval(m, lambda v: 255 - v).getbbox(); x0, y0 = k[0] - 4 * S, k[1] - 6 * S; P = {}
    for y in range(400):
        for x in range(130):
            alan = [(e, j) for j in range(max(0, int(y0 + y * S)), min(h, math.ceil(y0 + (y + 1) * S))) for e in range(max(0, int(x0 + x * S)), min(w, math.ceil(x0 + (x + 1) * S)))]; v = [p[q] for q in alan if not z[q]]
            if not alan or len(v) < .5 * len(alan): continue
            dk = [c for c in v if sm(c) < 130]; u = dk if len(dk) >= .5 * len(v) else [c for c in v if sm(c) >= 130] or v; P[x, y] = tuple(sorted(c[t] for c in u)[len(u) // 2] for t in range(3))
    R = {t: poly(v) for t, v in ASILI.items()}; L = {}; yuz = O.poly(YUZ)
    for n, c in P.items():
        r = math.dist(n, KOR)
        if r < 5 or r < 9 and c[0] > 130 and c[0] > 1.5 * c[1]: L[n] = "kor"; continue
        for t in ("kol", "kilic", "uzak_kol", "bas", "kusak", "cizme", "kin", "onluk"):
            if n in R[t]: L[n] = t; break
        else: L[n] = "gomlek" if n[1] < 215 else "pantolon"
    for _ in range(3):
        for n, t in list(L.items()):
            v = [q for q in (L.get((n[0] + a, n[1] + e)) for a, e in R2N) if q]; e = max(sorted(set(v)), key=v.count)
            if t != "kor" and e != "kor" and e != t and v.count(e) >= 2 * v.count(t) + 4: L[n] = e
    PAL = DK.palet(); bag = lambda c: c[0] > 130 and c[1] < .62 * c[0] and c[2] < .48 * c[0]; K = {t: {} for t in SIRA}
    for n, t in L.items(): K[t][n] = DK.en(P[n], [v for v in PAL["yuz"] if not bag(v)] if t == "bas" and n in yuz else PAL[t])
    C = {n: K[t][n] for n, t in L.items()}; K["yuz"] = {n: c for n, c in K["bas"].items() if n in yuz}
    for t in ("gomlek", "onluk", "pantolon"):
        c = sorted((c for c in K[t].values() if sm(c) > 76), key=sm); ust = {q for q, e in L.items() if Z[e] > Z[t]}; K[t].update({q: c[len(c) // 2] for q in O.arada(K[t], ust)})
    return C, K, L


def zip20():
    O.W, O.H = 320, 400; b = JV.B[20]; p = Image.open(f"{A}/demirci_jump_video_kare/020.png").convert("RGBA").load(); P = {(x, y): p[x, y][:3] for y in range(400) for x in range(320) if p[x, y][3]}
    leke = JV.temizle(b, P); print("zıplama 20: silinen zemin artığı", leke); L, yuz = JV.etiket(b, P, (-99, -99)); K = {t: {} for t in SIRA}
    for q, t in L.items(): K[t][q] = P[q]
    K["yuz"] = {q: c for q, c in K["bas"].items() if q in yuz}
    for t in ("gomlek", "onluk", "pantolon"):
        c = sorted((c for c in K[t].values() if sm(c) > 76), key=sm); ust = {q for q, e in L.items() if Z[e] > Z[t]}; K[t].update({q: c[len(c) // 2] for q in O.arada(K[t], ust)})
    return P, K, L


def hazir(klasor, i, dy=0):
    """Daha önce ayrılmış katmanlar, olduğu gibi."""
    K = {}; C = {}; L = {}
    for t in SIRA:
        f = f"{A}/{klasor}/{t}/{i:02d}.png"; K[t] = {}
        if os.path.exists(f): m = Image.open(f).convert("RGBA"); q = m.load(); K[t] = {(x, y + dy): q[x, y][:3] for y in range(m.height) for x in range(m.width) if q[x, y][3]}
        C.update(K[t]); L.update({n: t if t != "yuz" else "bas" for n in K[t]})
    return C, K, L


if __name__ == "__main__":
    eski = json.load(open(f"{A}/demirci_ledge_climb_katman_v1/klip.json"))["video_kareleri"]; T = []
    for i, (tur, n, ms, (kx, ky)) in enumerate(KARE):
        C, K, L = asili() if tur == "resim" else zip20() if n == 20 else hazir("demirci_jump_rise_katman", 0, -30) if n == 22 else hazir("demirci_ledge_climb_katman_v1", eski.index(n)); dx, dy = KOSE[0] - kx, KOSE[1] - ky
        top = Image.new("RGBA", (W, H)); asil = Image.new("RGBA", (W, H)); z = asil.load(); e = Image.new("RGBA", (W, H)); ez = e.load()
        RK = {"uzak_kol": (90, 200, 255), "kin": (255, 140, 0), "cizme": (140, 90, 40), "pantolon": (100, 160, 60), "bas": (255, 220, 120), "gomlek": (200, 150, 255), "onluk": (110, 110, 110), "kilic": (255, 0, 255), "namlu": (255, 255, 255), "kusak": (220, 30, 30), "kor": (255, 255, 0), "kol": (0, 110, 255)}
        for (x, y), c in C.items(): z[x + dx, y + dy] = c + (255,); ez[x + dx, y + dy] = RK[L[x, y]] + (255,)
        for t in SIRA:
            j = Image.new("RGBA", (W, H)); q = j.load()
            for (x, y), c in K[t].items(): q[x + dx, y + dy] = c + (255,)
            os.makedirs(f"{D}/{t}", exist_ok=True); j.save(f"{D}/{t}/{i:02d}.png"); top.alpha_composite(j)
        assert top.tobytes() == asil.tobytes(), (tur, n, "katmanlar kareyle aynı değil")
        os.makedirs(f"{D}/birlikte", exist_ok=True); top.save(f"{D}/birlikte/{i:02d}.png"); T.append((f"{tur} {n}", top, e)); print(i, tur, n, "boş katman:", [t for t in SIRA if not K[t]])
    json.dump({"sira": SIRA, "kaynaklar": [f"{t} {n}" for t, n, *_ in KARE], "kaynak_dosyalari": {"resim": "demirci_tutunma2_asili_v1.png", "zip": "demirci_jump_v1.mp4", "tut": "demirci_tutunma_v1.mp4"}, "dizi": list(range(len(KARE))), "ms": [k[2] for k in KARE], "ayak": SON, "blok_kosesi": KOSE}, open(f"{D}/klip.json", "w"), indent=1, ensure_ascii=False)
    p = Image.new("RGB", (6 * 300, 810), (40, 60, 50)); d = ImageDraw.Draw(p); X = 0
    for ad, a, e in T[:3]:
        for j in (a, e): j = j.crop(a.getbbox()); j = j.resize((j.width * 2, j.height * 2), 0); p.paste(j, (X + 10, 20), j); d.text((X + 5, 2), ad, fill="white"); X += 300
    p.save(f"{A}/demirci_tutunma2_etiket.png"); print("toplam", sum(k[2] for k in KARE), "ms")
