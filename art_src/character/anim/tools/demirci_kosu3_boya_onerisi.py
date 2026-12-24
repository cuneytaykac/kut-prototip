"""ÖNERİ, uygulanmadı: al boyadaki lekelerin (kolda bej, eldivende kırmızı, boyunda benek) çaresi altı karede gösterilir. boya.py'ye ve oyuna dokunmaz. Kredisiz.

Neden: cirak_kat kolu PİKSEL PİKSEL ayırıyor (parlaklık ve doygunluk). Gömleğin açık kıvrımı ten sayılıp boyanmıyor (bej leke); 7 piksellik bulanık çoğunluk sınırda ve gölgede şaşıyor (kolda haki, bilekte kırmızı); baş kuralı boynun ve kulağın kızıl gölgesini alın bağı sanıyor.
Çare: karar BÖLGE BÖLGE. Koyu çizgilerin ayırdığı her bölge tek malzemedir; malzemeyi koldaki yeri söyler: omuzdan dirseğe kumaş, dirsekten ele deri, dirsekte ve parmakta ten renginde bölge ten. Başta kırmızı yalnız alın bağının şeridinde.
Yeni koşuda eklemler belli. Öteki kliplerde eklem yok: orada dirsekteki çıplak ten bölgesi sınır olur (omuz yanı kumaş, el yanı deri); denenmedi.
python -B tools/demirci_kosu3_boya_onerisi.py <ortak not klasörü>   → demirci_kosu3_boya_onerisi.png
"""
import colorsys, os, sys
sys.dont_write_bytecode = True
NOT = sys.argv[1]; T_ = os.path.dirname(os.path.abspath(__file__)); A = T_ + "/.."; sys.argv = ["x", "1"]; sys.path[:0] = [T_, f"{A}/../../../design/ui/preview/kul_bozkiri/gorunus_2/1/araclar", NOT + "/geri_bildirim"]
from PIL import Image, ImageDraw
from boya import CIRAK, rampa, cirak_kat
import demirci_kosu3_katman as K
from demirci_kosu3_boya import AD, SIRA
from kontrast import yazi
T = {k: [rampa(Image.new("RGBA", (1, 1), (v, v, v, 255)), CIRAK[k]).getpixel((0, 0))[:3] for v in range(256)] for k in ("al", "deri")}
N4 = ((1, 0), (-1, 0), (0, 1), (0, -1)); orta = lambda v: sorted(v)[len(v) // 2]; L_ = lambda c: round(.299 * c[0] + .587 * c[1] + .114 * c[2])


def kol(im, j):
    im = im.copy(); p = im.load(); k = im.getbbox()
    if not k: return im
    P = {(x, y): p[x, y][:3] for y in range(k[1], k[3]) for x in range(k[0], k[2]) if p[x, y][3] > 7}; H = {n: colorsys.rgb_to_hsv(*(v / 255 for v in c)) for n, c in P.items()}; kal = {n for n in P if H[n][2] > .20}; L = {}

    def yer(n):                                                 # 0 omuz, 1 dirsek, 2 el
        a, u = K.parca(n, j["omuz"], j["dirsek"]); b, w = K.parca(n, j["dirsek"], j["el"]); return min(1, max(0, u)) if a < b else 1 + max(0, w)
    while kal:
        g = [kal.pop()]
        for x, y in g:
            for a, e in N4:
                n = (x + a, y + e)
                if n in kal and sum(abs(u - v) for u, v in zip(P[n], P[(x, y)])) < 26: kal.remove(n); g.append(n)
        s = orta([yer(n) for n in g]); v, d = orta([H[n][2] for n in g]), orta([H[n][1] for n in g]); ten = v > .58 and d < .62 and (.7 < s < 1.35 or s > 1.55)
        if len(g) >= (5 if ten and s > 1.55 else 30): L.update(dict.fromkeys(g, "ten" if ten else "al" if s < .93 else "deri"))
    q = list(L)
    for x, y in q:                                              # çizgiler ve kırıntılar yanındaki bölgenin
        for a, e in N4:
            n = (x + a, y + e)
            if n in P and n not in L: L[n] = L[(x, y)]; q.append(n)
    for n, t in L.items():
        if t != "ten": p[n] = (T["deri"][min(255, round(L_(P[n]) * 1.35))] if t == "deri" else T["al"][L_(P[n])]) + (255,)
    return im


def bas(im, j):
    b = cirak_kat("head", im); a = im.copy(); y = round(j["bas"][1] + 1); a.paste(b.crop((0, 0, b.width, y)), (0, 0)); return a


if __name__ == "__main__":
    N = (19, 36, 2, 9, 14, 29); kat = 2; kut = (48, 24, 262, 232); w, h = (kut[2] - kut[0]) * kat, (kut[3] - kut[1]) * kat; o = Image.new("RGB", (len(N) * w, 2 * (h + 44)), (22, 21, 26)); d = ImageDraw.Draw(o)
    for q, t in enumerate(("Bugünkü boya (oyundaki kural)", "Öneri: bölge bölge boya (yalnız bu altı karede denendi, oyuna girmedi)")): d.text((16, q * (h + 44) + 22), t, font=yazi(24), fill=(255, 214, 150), anchor="lm")
    for i, n in enumerate(N):
        J = K.eklem(n); r = [Image.new("RGBA", (K.W, K.H)) for _ in "ab"]
        for t in SIRA:
            im = Image.open(f"{A}/demirci_kosu3_katman/{t}/{n:02d}.png").convert("RGBA"); a = cirak_kat(AD[t], im) if t in AD else im; b = kol(im, J["y" if t == "kol" else "u"]) if t in ("kol", "uzak_kol") else bas(im, J) if t == "bas" else a; r[0].alpha_composite(a); r[1].alpha_composite(b)
        for q, a in enumerate(r): p = Image.new("RGB", (w, h), (205, 172, 97)); a = a.crop(kut).resize((w, h), Image.NEAREST); p.paste(a, (0, 0), a); o.paste(p, (i * w, q * (h + 44) + 44))
    o.save(f"{A}/demirci_kosu3_boya_onerisi.png"); print(o.size)
