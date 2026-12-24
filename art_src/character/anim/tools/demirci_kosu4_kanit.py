"""Koşu 4'ün (run_v3) boyalı hâlinin kanıtı, OYUN HIZINDA (tur 633 ms, 130 birim/sn) ve oyun boyunda (147 px).

python -B tools/demirci_kosu4_kanit.py <ortak not klasörü>
  → demirci_kosu4_oyunda.gif             bugün oyundaki koşu (run_v2) | yeni koşu (run_v3), ikisi de boyalı
    demirci_kosu4_oyunda_yavas.gif       aynısı, 4 kat yavaş
    demirci_kosu4_kaynak.gif             kaynak video | oyundaki hâli
    demirci_kosu4_kaynak_kareler.png     38 kare: üstte video, altta oyun; en altta siluet farkı
    demirci_kosu4_kucuk_bolgeler.png     askı ve boyun, iki bileklik, kor, kuşak ucu: 38 karede yan yana, büyütülmüş
"""
import json, os, sys
sys.dont_write_bytecode = True; NOT = sys.argv[1]
import demirci_kosu4_kabul as KB
from demirci_kosu4_kabul import A, Image, ImageChops, ImageDraw, KARE, TUR, TURLAR, gif_yaz, kare, oyun, video, yazi
RENK = ((60, 34, 20), (178, 44, 40), (236, 120, 40), (214, 150, 118), (46, 54, 66))


def gifler():
    E, Y, V = oyun("demirci_kosu3_al2"), oyun("demirci_kosu4_al2"), [video(v) for v in KARE]; n = round(TURLAR * TUR / 60 * 50); k = json.load(open(f"{A}/demirci_kosu4_kilit.json", encoding="utf-8"))
    for ad, sol, yazilar in (("oyunda", E, ("Bugün, oyunda", "Yeni koşu, oyundaki hâli")), ("kaynak", V, ("Kaynak video", "Oyundaki hâli (boyalı)"))):
        F = [kare(sol, Y, yazilar, int(j * 60 / 50 + 1e-6)) for j in range(n)]; gif_yaz(F, f"{A}/demirci_kosu4_{ad}.gif", (3, 20, 41, 60), RENK, 20); print(ad, F[0].size, n * 20, "ms", os.path.getsize(f"{A}/demirci_kosu4_{ad}.gif") // 1024, "KB")
    F = [kare(E, Y, ("Bugün (4 kat yavaş)", "Yeni koşu (4 kat yavaş)"), j) for j in range(TURLAR * TUR)]; gif_yaz(F, f"{A}/demirci_kosu4_oyunda_yavas.gif", (3, 20, 41, 60), RENK, 70); return V, Y


def kaynak_sayfasi(V, Y):
    """Siluet farkı: iki maske en iyi oturduğu yerde (ayak kilidinin kaydırması çıkar) üst üste konur; fark, figür alanına oranla"""
    w, h, sut, bas = 176, 172, 10, 44; bl = 2 * h + 14; s = Image.new("RGB", (sut * w, bas + 4 * bl), (205, 172, 97)); d = ImageDraw.Draw(s); O = []
    d.text((10, 8), "Bir turun 38 karesi. Üst: kaynak video · alt: oyundaki hâli (boyalı). Sayı = oyundaki kare / videodaki kare", font=yazi(24), fill=(50, 28, 16)); M = lambda f: f.getchannel("A").point(lambda v: 255 if v > 127 else 0)
    for i in range(TUR):
        a, b = M(V[i]), M(Y[i]); O.append(min((sum(ImageChops.difference(ImageChops.offset(a, x, y), b).histogram()[128:]) / sum(b.histogram()[128:]) * 100, x, y) for x in range(-3, 4) for y in range(-3, 4)))
        for r, f in enumerate((V[i], Y[i])):
            x, yy = i % sut * w + 88, bas + i // sut * bl + r * h + 164; s.paste(f, (x - 79, yy - 160), f); d.line((x - 88, yy + 1, x + 88, yy + 1), fill=(150, 118, 62))
        d.text((i % sut * w + 4, bas + i // sut * bl), f"{i} / {KARE[i]}", font=yazi(15), fill=(90, 50, 20))
    s.save(f"{A}/demirci_kosu4_kaynak_kareler.png"); print("video ile oyun, 147 px boyda siluet farkı: ortalama %%%.1f, en çok %%%.1f (kare %d); kaydırma en çok %d px" % (sum(o[0] for o in O) / TUR, max(O)[0], O.index(max(O)), max(max(abs(o[1]), abs(o[2])) for o in O)))


def bolgeler():
    import demirci_kosu4_katman as Q
    KL, H = f"{A}/demirci_kosu4_al2", 132; kutu = lambda ad, i: Image.open(f"{KL}/{ad}/{i:02d}.png").getchannel("A").getbbox(); kor = {i: ((k[0] + k[2]) / 2, (k[1] + k[3]) / 2) for i in range(TUR) for k in [kutu("kor", i)] if k}
    def merkez(ad, i):
        J = Q.eklem(i)
        if ad == "aski": return J["omuz"][0] + 6, J["omuz"][1] + 2
        if ad == "yakin": return [(p + q) / 2 for p, q in zip(J["y"]["dirsek"], J["y"]["el"])]
        if ad == "uzak": return [(p + q) / 2 for p, q in zip(J["u"]["dirsek"], J["u"]["el"])]
        if ad == "kor": q = min(kor, key=lambda k: min((k - i) % TUR, (i - k) % TUR)); return kor[q]
        k = kutu("kusak", i); return k[0] + 26, k[3] - 24
    sat = (("aski", "Omuz askısı ve boyun", 2), ("yakin", "Yakın bileklik", 2), ("uzak", "Uzak bileklik (gövdenin arkasındayken gövde görünür)", 2), ("kor", "Göğüsteki kor (kol önündeyken kol görünür)", 3), ("kusak", "Kuşağın ucu", 2)); w = 19 * H + 8
    s = Image.new("RGB", (w, len(sat) * (2 * H + 40) + 6), (46, 42, 48)); d = ImageDraw.Draw(s)
    for r, (ad, yz, z) in enumerate(sat):
        y0 = r * (2 * H + 40) + 6; d.text((6, y0), yz, font=yazi(22), fill=(240, 220, 190)); g = (H - 2) // z
        for i in range(TUR):
            f = Image.open(f"{KL}/birlikte/{i:02d}.png").convert("RGBA"); b = Image.new("RGBA", f.size, (150, 175, 180, 255)); b.alpha_composite(f); x, y = merkez(ad, i); x, y = round(x - g / 2), round(y - g / 2); c = b.convert("RGB").crop((x, y, x + g, y + g)).resize((g * z, g * z), 0)
            X, Y = 4 + i % 19 * H, y0 + 30 + i // 19 * H; s.paste(c, (X, Y)); d.text((X + 3, Y + 1), str(i), font=yazi(15), fill=(20, 20, 60))
    s.save(f"{A}/demirci_kosu4_kucuk_bolgeler.png"); print("küçük bölgeler", s.size)


if __name__ == "__main__": kaynak_sayfasi(*gifler()); bolgeler()
