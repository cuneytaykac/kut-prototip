"""Tutunmanın üç klibinin (wall_catch, wall_hold, wall_kick) karelerini temizler ve 13 katmana ayırır. Katmanlar üst üste gelince temizlenmiş kare birebir aynıdır; denetlenir.

Temizlik yalnız tasarımda olmayan şeyler: alın bağından çıkan turuncu kurdele, kabza yanındaki beyaz lekeler ve kopuk kabza topakları, saçla kol arasındaki gri bulanıklık.
Gövdenin üstündeyse komşu renk, zeminin üstündeyse saydam; altına yeni çizgi uydurulmaz. Sayılar ekrana yazılır.
"UZAN" karesi yeniden ayrılmaz: demirci_wall_hold_katman'ın katmanları bütün hâlinde kaydırılıp kopyalanır, kılıç katmanları boş bırakılır.
Çıktı: demirci_wall_catch_katman/, demirci_wall_hold_v2_katman/, demirci_wall_kick_katman/ (<katman>/NN.png, birlikte/, klip.json), demirci_tutunma3_etiket.png.
Tek işlemle çalışır. Çalıştır (anim klasöründe):  python tools/demirci_tutunma3_katman.py [etiket: yalnız denetim resmi] [kare numaraları]
"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image, ImageDraw
import demirci_ortak as O
import demirci_kombo_video_katman as V
import demirci_tutunma3_klip as T
from demirci_ortak import N4, N8, sm, kr
from demirci_kombo_video_katman import A, SIRA, Z, poly
from demirci_tutunma3_sinir import sinir, KOR
W, H = T.W, T.H; O.W, O.H = W, H; KARE = f"{A}/demirci_tutunma3_kare"
turuncu = lambda c: c[0] > 1.75 * c[1] and c[0] > 60 and c[2] < .75 * c[0]              # kurdele ve koyu kırmızı kenarı; kolun kahverengisi 1,3-1,6
sac = lambda c: c[0] < 48 or c[0] - c[1] < 32 and sm(c) < 120
kumas = lambda c: kr(c) > .3 and sm(c) > 190 and c[0] < 170 and c[0] < 1.62 * c[1]      # kolun kendi kahverengisi
gri = lambda c: kr(c) < .3 and sm(c) > 110


def doldur(P, leke, verici):
    """Lekeyi kenarından içeri, komşu rengiyle kapatır."""
    n = len(leke)
    while leke:
        yeni = {}
        for x, y in leke:
            v = [P[(x + a, y + e)] for a, e in N8 if (x + a, y + e) in P and (x + a, y + e) not in leke and verici(P[(x + a, y + e)])]
            if v: yeni[(x, y)] = sorted(v, key=sm)[len(v) // 2]
        if not yeni: break
        P.update(yeni); leke -= set(yeni)
    return n


def temizle(b, P):
    s = {}
    k = {q for q in poly(b.get("kurdele")) if q in P and not sac(P[q])}
    for _ in range(2): k |= {(x + a, y + e) for x, y in k for a, e in N4 if (x + a, y + e) in P and P[(x + a, y + e)][0] > 2.3 * P[(x + a, y + e)][1] and not sac(P[(x + a, y + e)])}      # kurdelenin koyu kırmızı kenarı
    s["kurdele (kolun üstünde, boyandı)"] = doldur(P, k, kumas)
    k = {q for q in poly(b.get("leke")) if q in P and gri(P[q])}; s["gri bulanıklık (boyandı)"] = doldur(P, k, lambda c: not gri(c))
    k = {q for q in poly(b.get("boya")) if q in P and gri(P[q])}; s["beyaz leke (boyandı)"] = doldur(P, k, lambda c: not gri(c))
    n = 0
    for u in b.get("sil", []):
        q = O.poly(u); r = {t for t in q if t in P and (turuncu(P[t]) or kr(P[t]) > .3 and (sm(P[t]) < 330 or P[t][0] > 170 and P[t][0] > 1.45 * P[t][1]) or gri(P[t]))}
        for t in r: del P[t]
        n += len(r); cevre = {(x + i, y + j) for x, y in q for i in range(-2, 3) for j in range(-2, 3)}
        for _ in range(6):                                     # kesilen yerden kalan tek piksellik uçlar
            uc = [t for t in cevre if t in P and sum((t[0] + i, t[1] + j) in P for i, j in N8) <= 2]
            for t in uc: del P[t]
            n += len(uc)
    s["silinen (zeminin üstünde)"] = n
    return {a: v for a, v in s.items() if v}


def kare(n):
    b = sinir(n); q = Image.open(f"{KARE}/{n:03d}.png").convert("RGBA").load(); P = {(x, y): q[x, y][:3] for y in range(H) for x in range(W) if q[x, y][3]}
    leke = temizle(b, P); L, yuz = V.etiket(b, P, KOR[n], False)
    kus = poly(b["kusak"])
    for t in ("gomlek", "pantolon", "onluk"):
        for q in poly(b.get(t + "_")):
            if L.get(q) in ("gomlek", "pantolon", "onluk") or L.get(q) == "kusak" and q not in kus: L[q] = t      # kuşağın yanındaki koyu pantolon kuşağa yazılmasın
    for t in ("gomlek", "onluk", "pantolon"):                   # sınır çizgilerinde kalan kırıntılar komşusuna geçer
        kalan = {q for q, e in L.items() if e == t}
        while kalan:
            g = [kalan.pop()]
            for x, y in g:
                for a, e in N8:
                    if (x + a, y + e) in kalan: kalan.remove((x + a, y + e)); g.append((x + a, y + e))
            v = [L.get((x + a, y + e)) for x, y in g for a, e in N4]; v = [q for q in v if q and q not in (t, "kor", "kilic")]
            if len(g) < 25 and v: m = max(sorted(set(v)), key=v.count); L.update({q: m for q in g})
    K = {t: {} for t in SIRA}
    for q, t in L.items(): K[t][q] = P[q]
    K["yuz"] = {q: c for q, c in K["bas"].items() if q in yuz}
    for t in ("gomlek", "onluk", "pantolon"):                   # üst katmanın örttüğü yer: katmanın kendi orta rengi; tam giyimde görünmez
        c = sorted((c for c in K[t].values() if sm(c) > 76), key=sm); u = {q for q, e in L.items() if Z[e] > Z[t]}
        if c: K[t].update({q: c[len(c) // 2] for q in O.arada(K[t], u)})
    top = Image.new("RGBA", (W, H)); asil = Image.new("RGBA", (W, H)); z = asil.load(); im = {}
    for q, c in P.items(): z[q] = c + (255,)
    for t in SIRA:
        j = Image.new("RGBA", (W, H)); z = j.load()
        for q, c in K[t].items(): z[q] = c + (255,)
        im[t] = j; top.alpha_composite(j)
    assert top.tobytes() == asil.tobytes(), (n, "katmanlar kareyle aynı değil")
    return im | {"birlikte": top}, leke, L


def uzan():
    """Eski tek karenin katmanları, bütün hâlinde kaydırılmış; kılıç katmanları boş, kılıca değen yerde kalan tek piksellik uçlar silinmiş."""
    k = T.UZAN_KLASOR; x, y = json.load(open(f"{A}/{k}/klip.json"))["ayak"][:2]; im = {}; top = Image.new("RGBA", (W, H)); kilic = set()
    for t in SIRA:
        im[t] = Image.new("RGBA", (W, H)); f = f"{A}/{k}/{t}/00.png"
        if os.path.exists(f): im[t].paste(Image.open(f).convert("RGBA"), (T.KOK[0] - x + T.UZAN_KAY[0], T.KOK[1] - y + T.UZAN_KAY[1]))
        if t in ("kilic", "namlu"): z = im[t].load(); kilic |= {(i, j) for j in range(H) for i in range(W) if z[i, j][3]}; im[t] = Image.new("RGBA", (W, H))
    z = im["kol"].load(); g = {(i, j) for j in range(H) for i in range(W) if z[i, j][3]}; yakin = {(i + a, j + b) for i, j in kilic for a in (-2, -1, 0, 1, 2) for b in (-2, -1, 0, 1, 2)}; n = 0
    for _ in range(6):
        uc = [q for q in g & yakin if sum((q[0] + a, q[1] + b) in g for a, b in N8) <= 3]
        for q in uc: z[q] = (0, 0, 0, 0); g.discard(q)
        n += len(uc)
    for t in SIRA: top.alpha_composite(im[t])
    print("uzan temizlik", {"kılıçtan kalan uçlar (silindi)": n}); return im | {"birlikte": top}


RENK = {"uzak_kol": (90, 200, 255), "kin": (255, 140, 0), "cizme": (140, 90, 40), "pantolon": (100, 160, 60), "bas": (255, 220, 120), "gomlek": (200, 150, 255), "onluk": (110, 110, 110), "kilic": (255, 0, 255), "namlu": (255, 255, 255), "kusak": (220, 30, 30), "kor": (255, 255, 0), "kol": (0, 110, 255), "yuz": (255, 160, 170)}


def etiket_resmi(S, N, cikti, b=1, sut=10):
    """Üstte temizlenmiş kare, altta katman renkleri."""
    kut = [S[n][0]["birlikte"].getbbox() for n in N]; w = max(k[2] - k[0] for k in kut) + 8; h = max(k[3] - k[1] for k in kut) + 8; sat = -(-len(N) // sut); p = Image.new("RGB", (min(sut, len(N)) * w * b, sat * 2 * h * b), (90, 140, 150)); d = ImageDraw.Draw(p)
    for i, n in enumerate(N):
        e = Image.new("RGBA", (W, H)); z = e.load(); y = S[n][0]["yuz"].load()
        for q, t in S[n][2].items(): z[q] = RENK["yuz" if t == "bas" and y[q][3] else t] + (255,)
        for k, j in enumerate((S[n][0]["birlikte"], e)):
            j = j.crop(kut[i]).resize(((kut[i][2] - kut[i][0]) * b, (kut[i][3] - kut[i][1]) * b), Image.NEAREST); p.paste(j, ((i % sut * w + 4) * b, (i // sut * 2 * h + k * h + 4) * b), j)
        d.text((i % sut * w * b + 5, i // sut * 2 * h * b + 2), str(n), fill="white")
    p.save(cikti); print(cikti, p.size)


if __name__ == "__main__":
    sec = [int(a) for a in sys.argv[1:] if a.isdigit()]; N = list(dict.fromkeys(n for ad in T.KLIP for n in T.KLIP[ad][1] if n != T.UZAN))
    S = {}
    for n in sec or N: S[n] = kare(n); print(n, "temizlik", S[n][1], "boş katman", [t for t in SIRA if not S[n][0][t].getbbox()], flush=True)
    if sec: b = next((int(a[1:]) for a in sys.argv if a[0] == "x" and a[1:].isdigit()), 3); etiket_resmi(S, sec, sys.argv[-1] if sys.argv[-1].endswith(".png") else f"{A}/demirci_tutunma3_etiket_sinama.png", b, 4)
    elif "etiket" not in sys.argv:
        for ad in T.KLIP:
            k, v, d, ms, _ = T.dizi(ad); D = f"{A}/{k}"
            for i, n in enumerate(v):
                for t, j in (uzan() if n == T.UZAN else S[n][0]).items(): os.makedirs(f"{D}/{t}", exist_ok=True); T.yerlestir(j, i, ad).save(f"{D}/{t}/{i:02d}.png")
            x = {"sira": SIRA, "video": "demirci_tutunma3_v1.mp4", "video_kareleri": v, "dizi": d, "ms": ms, "ayak": T.KOK_KICK if ad == "wall_kick" else T.KOK}
            x["duvar_yuzu_x"] = x["ayak"][0] + (-7 if ad == "wall_kick" else 7) * T.B; x["dongu"] = T.KLIP[ad][4]
            if ad == "wall_catch": x["not"] = "0. çizim demirci_tutunma_v1.mp4'ün 16. karesi (demirci_wall_hold_katman), kılıç katmanları boş"
            json.dump(x, open(f"{D}/klip.json", "w", encoding="utf-8"), indent=1, ensure_ascii=False); print(ad, D, len(v), "çizim", sum(ms), "ms")
        etiket_resmi(S, N, f"{A}/demirci_tutunma3_etiket.png")
