# Hareketli deneme için bekleme kareleri: python dusman_dur.py [renk ...] → ../katman/dur/<renk>_<kim>_<n>.png ve dur.json
import json, os, sys
os.environ.setdefault("KUT_NO", "3")
import dusman as D
from dusman import kare, RENK, CIK, boya_kormos, boya_domuz, BOLGE, GOGUS, UYLUK, ck, cirak_kat
O = CIK + "dur/"; os.makedirs(O, exist_ok=True); J = {}; M = 8
kay = lambda P, x, y: [[(a + x, b + y) for a, b in p] for p in P]
KA = {"idle": ("kormos/idle", 4, 3, (-202, -344), 12), "okcu": ("kormos_archer/idle", 4, 2, (-266, -344), 8), "domuz": ("domuz/body", 8, 9, (-230, -343), 8)}
YUZ = [(41, 92), (54, 87), (68, 94), (72, 115), (58, 123), (37, 117), (30, 128), (26, 124), (38, 104)]  # bekleyen domuzun yüzlüğü, tam karede
EK = {n: dict(getattr(D, n)) for n in ("KUKULA", "KOL", "KOLTUK", "YUZ_K", "GOZ")}
for r in sys.argv[1:] or RENK:
    for hal, (y, a, b, k, n) in KA.items():
        b0 = None
        for i in range(n):
            im, kok = kare(f"assets/character/{y}.png", a, b, i, k, False); q = im.getbbox()
            if b0 is None: b0 = q; B, G, U = BOLGE.get(hal), GOGUS.get(hal), UYLUK.get(hal)
            f = im.crop((b0[0] - M, b0[1] - M, b0[2] + M, b0[3] + M)); d = q[1] - b0[1]
            if hal == "domuz": D.YUZLUK = [(x - b0[0] + M, v - b0[1] + M + d * .7) for x, v in YUZ]; D.GOZ["domuz"] = [(x - b0[0] + M, v - b0[1] + M + d * .7) for x, v in ((57, 110), (58, 110), (58, 111), (59, 111))]; f = boya_domuz(f, D.renk_(r, hal))
            else:
                BOLGE[hal] = {**B, "demir": kay(B["demir"], M, M + d * .9), "deri": kay(B["deri"], M, M + d * .9)}; GOGUS[hal] = kay(G, M, M + d * .8); UYLUK[hal] = kay(U, M, M + d * .2); 
                for n in ("KUKULA", "KOL", "KOLTUK", "YUZ_K"):
                    if hal in EK[n]: getattr(D, n)[hal] = kay(EK[n][hal], M, M + d * .9)
                D.GOZ[hal] = [(x + M, v + M + d * .9) for x, v in EK["GOZ"][hal]]; f = boya_kormos(f, hal, D.renk_(r, hal))
            f.save(f"{O}{r}_{hal}_{i}.png"); J[f"dur/{r}_{hal}_{i}"] = (kok[0] - b0[0] + M, kok[1] - b0[1] + M)
        if hal != "domuz": BOLGE[hal], GOGUS[hal], UYLUK[hal] = B, G, U
for i in range(18):
    q, k = ck.cirak("idle", i, False, None, cirak_kat); q.save(f"{O}cirak_{i}.png"); J[f"dur/cirak_{i}"] = k
json.dump(J, open(CIK + "dur.json", "w")); print(len(J))
