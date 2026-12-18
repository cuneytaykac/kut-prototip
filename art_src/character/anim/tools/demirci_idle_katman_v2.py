"""Demirci çırağının beklemesi: hareket demirci_idle_v1 videosundan ölçülür, çizim onaylı duruşun 11 katmanıdır.

Video bedeni izleyiciye çevirip ayakları yerinden oynattığı ve göğsü şişirdiği için pikselleri kullanılmaz; yalnız ağırlık
aktarma, nefes, baş, kol, kuşak ve etek yolları alınır. Ayaklar yerinde kalır. Katmanlar satır satır, tam piksel kayar.
Girdi : ../player_demirci/katman/<ad>.png, demirci_idle_v1_iz.json (demirci_izle.py; video pikseli)
Çıktı : demirci_idle_katman/<ad>/NN.png, birlikte/NN.png, klip.json; demirci_idle_katman.gif, demirci_idle_katman_denetim.png
Çalıştır (anim klasöründe):  python tools/demirci_idle_katman.py          Önceki, elle kaydırılan bekleme: demirci_idle_katman_v1.py
"""
import json, math, os
from PIL import Image, ImageDraw
from demirci_idle_katman_v1 import A, K, SIRA, esnet, parlat, delik
from demirci_ortak import sac
DST = os.path.join(A, "demirci_idle_katman"); SOL, UST = 16, 5; AYAK = (57 + SOL, 297 + UST)
ILK, SON, ADIM, SURE = 3, 84, 3, 125           # videonun döngüye giren kareleri; 24 fps'de 3 kare = 125 ms
KIRP = {20}                                    # göz kapalı kare (videoda 64. kare dolayı)
ONKOL = [(0, 8), (3, 8), (20, 35), (38, 8), (50, -3), (64, 30), (76, 30), (84, 18), (96, 8)]   # videoda elin dirseğe göre x'i
T = json.load(open(os.path.join(A, "demirci_idle_v1_iz.json")))


def onkol(k):
    for (a, p), (b, q) in zip(ONKOL, ONKOL[1:]):
        if a <= k <= b: return p + (q - p) * (.5 - .5 * math.cos(math.pi * (k - a) / (b - a)))


def yol(f):
    """Yumuşatılmış, 0'dan başlayıp 0'a dönen oyun pikseli dizisi."""
    n = range(ILK, SON, ADIM); w = [(j, math.exp(-j * j / 8)) for j in range(-5, 6)]; t = sum(v for _, v in w)
    g = lambda k: sum(f(min(96, max(0, k + j))) * v for j, v in w) / t
    return [(g(k) - g(ILK) - (g(SON) - g(ILK)) * (k - ILK) / (SON - ILK)) / 2.4 for k in n]


X = lambda a, b=None: yol(lambda k: T[a][k][0] - (T[b][k][0] if b else 0))
KALCA = [v * .8 for v in X("kemer")]; GOGUS = [h + v * .6 for h, v in zip(KALCA, X("yaka", "kemer"))]
BAS = [max(-3, min(3, v * .4)) for v in X("bas", "yaka")]; TEPE = [max(-2, min(2, v * .6)) for v in X("tepe", "bas")]
USTKOL = [v * .7 for v in X("dirsek", "omuz")]; ALTKOL = yol(onkol); ETEK = [v * .5 for v in X("etek", "kemer")]; UC = [v * .6 for v in X("uc", "kemer")]
_y = yol(lambda k: T["kor"][k][1]); NEFES = [(max(_y) - v) * .42 for v in _y]           # göğsün yükselişi, piksel
N = len(KALCA)


def kay(im, dx):
    """Her satırı dx(y) kadar, her pikseli gerekirse dx(y, x) kadar yana alır; geniş tuvale koyar."""
    o = Image.new("RGBA", (im.width + 2 * SOL, im.height + UST)); p, z = im.load(), o.load(); b = im.getbbox()
    for y in range(b[1], b[3]):
        for x in range(b[0] - 14, b[2] + 14):
            a = x - round(dx(y, x))
            if 0 <= a < im.width and p[a, y][3]: z[x + SOL, y + UST] = p[a, y]
    return o


def govde(i, sis=0):
    """Gövdenin yana kayması: ayak bileğinde 0, kalçada KALCA, yakada GOGUS; sis: nefesle öne açılan göğüs."""
    h, g = KALCA[i], GOGUS[i]
    def f(y, x):
        if y >= 246: return 0
        if y >= 140: return h * math.sin((246 - y) / 106 * math.pi / 2)
        s = h + (g - h) * min(1, (140 - y) / 78)
        if sis and 72 < y < 138 and x > 52: s += sis * math.sin((y - 72) / 66 * math.pi) * min(1, (x - 52) / 20)
        return s
    return f


def kare(i, L):
    d = round(NEFES[i]); sis = NEFES[i] * .55; B = govde(i); S = govde(i, sis); h = KALCA[i]; F = {}
    yuk = lambda im: (lambda o: (o.paste(im, (0, -d)), o)[1])(Image.new("RGBA", im.size))
    bas = round(GOGUS[i] + BAS[i]); F["bas"] = kay(yuk(sac(L["bas"], round(TEPE[i]), 0)), lambda y, x: bas)
    yuz = L["yuz"].copy()
    if i in KIRP:
        q = yuz.load(); ten = q[71, 42]; koyu = q[67, 39]
        for x in range(67, 71): q[x, 39] = q[x, 40] = ten; q[x, 41] = koyu
    F["yuz"] = kay(yuk(yuz), lambda y, x: bas)
    F["gomlek"] = kay(esnet(L["gomlek"], d), S)
    e = h + ETEK[i]; F["onluk"] = kay(esnet(L["onluk"], d), lambda y, x: S(y, x) if y < 148 else h + (e - h) * ((y - 148) / 97) ** 1.4)
    P = lambda y, x=0: B(y, x) + (-h * .35 * math.sin((y - 160) / 86 * math.pi) if 160 < y < 246 else 0); F["pantolon"] = kay(L["pantolon"], P)
    F["cizme"] = kay(L["cizme"], lambda y, x: 0); r = round(h)
    k = round(P(206)); F["kin"] = kay(L["kin"], lambda y, x: k)      # kın bacağın arkasında: görünen ucu pantolonla gider
    F["kilic"] = kay(L["kilic"], lambda y, x: r)
    F["kusak"] = kay(L["kusak"], lambda y, x: r if y < 150 else h + UC[i] * ((y - 150) / 66) ** 1.3)
    kx = round(S(91, 79)); F["kor"] = kay(parlat(yuk(L["kor"]), min(2, round(NEFES[i] * .7))), lambda y, x: kx)
    om = GOGUS[i]; F["kol"] = kay(yuk(L["kol"]), lambda y, x: om + USTKOL[i] * max(0, y + d - 78) / 56 + (ALTKOL[i] - USTKOL[i] * .4) * max(0, y + d - 134) / 48)
    q = Image.new("RGBA", F["kol"].size)
    for t in SIRA: q.alpha_composite(F[t])
    m = Image.new("L", (q.width + 2, q.height + 2)); m.paste(q.getchannel("A"), (1, 1)); ImageDraw.floodfill(m, (0, 0), 128); p = m.load()
    for y in range(q.height):                                  # katmanlar ayrı kayınca açılan iğne deliği
        for x in range(q.width):
            if p[x + 1, y + 1] == 0: F["bas" if y < 75 else "pantolon"].putpixel((x, y), (18, 14, 13, 255))
    return F


def main():
    L = {t: Image.open(f"{K}/katman/{t}.png").convert("RGBA") for t in SIRA}; H = []; renk = set(); kotu = []
    for t in SIRA + ("birlikte",):
        os.makedirs(f"{DST}/{t}", exist_ok=True)
    for i in range(N):
        F = kare(i, L); q = Image.new("RGBA", F["kol"].size)
        for t in SIRA: F[t].save(f"{DST}/{t}/{i:02d}.png"); q.alpha_composite(F[t])
        q.save(f"{DST}/birlikte/{i:02d}.png"); H.append(q); renk |= {c for _, c in q.getcolors(99999)}
        assert all(v in (0, 255) for v in q.getchannel("A").tobytes()), "yarı saydam piksel"
        for yok in (None, "kol", "onluk", "kusak"):
            c = Image.new("RGBA", q.size); e = Image.new("RGBA", L["kol"].size)
            for t in SIRA:
                if t != yok: c.alpha_composite(F[t]); e.alpha_composite(L[t])
            if delik(c) > delik(e): kotu.append((i, yok, delik(c), delik(e)))
        b = q.getbbox(); assert b[0] > 0 and b[1] > 0 and b[2] < q.width, "tuvalden taşma"
    for t, v in (("kalça", KALCA), ("göğüs", GOGUS), ("baş", BAS), ("nefes", NEFES), ("üst kol", USTKOL), ("ön kol", ALTKOL), ("etek", ETEK), ("kuşak ucu", UC)): print(f"{t:10}", " ".join(f"{a:.0f}" for a in v))
    print(N, "kare, süre", N * SURE, "| renk", len(renk), "| duruştan fazla delik", kotu)
    json.dump({"sira": list(SIRA), "video": "demirci_idle_v1.mp4", "ms": [SURE] * N, "ayak": AYAK}, open(f"{DST}/klip.json", "w"), indent=1)
    Z = (54, 66, 62); G = []; w, h = H[0].size
    for q in H:                                                # solda 3 kat, sağda oyundaki boy
        g = Image.new("RGB", (w * 3 + 90, h * 3), Z); z = q.resize((w * 3, h * 3), 0); g.paste(z, (0, 0), z); k = q.resize((w // 2, h // 2), Image.BOX); g.paste(k, (w * 3 + 8, h * 3 - h // 2), k); G.append(g)
    G[0].save(DST + ".gif", save_all=True, append_images=G[1:], duration=SURE, loop=0)
    s = Image.new("RGB", (9 * w * 2, -(-N // 9) * (h * 2 + 18)), Z); c = ImageDraw.Draw(s)
    for i, q in enumerate(H):
        x, y = i % 9 * w * 2, i // 9 * (h * 2 + 18); z = q.resize((w * 2, h * 2), 0); s.paste(z, (x, y + 18), z); c.text((x + 6, y + 4), f"{i}  video {ILK + i * ADIM}", fill=(255, 230, 120))
    s.save(DST + "_denetim.png")


if __name__ == "__main__":
    main()
