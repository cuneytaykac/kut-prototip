"""Kombo başlangıç resmi v2'yi ve temizlenmişini denetler: yeşil zemin ayıklanınca namlu kalıyor mu, kılıç kaç piksel. Çıktı: demirci_kombo_baslangic_v2_onizleme.png"""
import math
from PIL import Image, ImageDraw, ImageFont
from demirci_yesil_kare import A, maske, parcalar, indir, paletler
S0 = 7.833; W, H = 420, 340; KABZA = (1566, 1250); DIP, UC = (1712, 955), (2128, 280)       # v1 ile aynı ölçek (baş boyu); noktalar elle okundu
L = math.dist(DIP, UC); E = ((UC[0] - DIP[0]) / L, (UC[1] - DIP[1]) / L)


def olc(im):
    """Kılıç ekseni boyunca en uzak figür pikseli ile kabza ucu arası (oyun pikseli)."""
    m = maske(im); p = m.load(); son = 0
    for t in range(0, 1100):
        x, y = DIP[0] + E[0] * t, DIP[1] + E[1] * t
        if any(not p[round(x - E[1] * n), round(y + E[0] * n)] for n in range(-40, 41, 4)): son = t
    return (math.dist(KABZA, DIP) + son) / S0, son / S0


if __name__ == "__main__":
    g, k = paletler(); out = []
    for ad in ("v2", "v2_temiz"):
        im = Image.open(f"{A}/demirci_kombo_baslangic_{ad}.png").convert("RGB");
        m = maske(im); ob = parcalar(m, 400); w, h = im.size; t = bytearray(b"\xff" * (w * h))
        for n in ob[0]: t[n] = 0
        m = Image.frombytes("L", (w, h), bytes(t)); x0, y0, x1, y1 = m.point(lambda v: 255 - v).getbbox(); sol, ust = 1390 - 210 * S0, 2404 - 325 * S0
        o = indir(im, m, S0, sol, ust, W, H, ((1320 - sol) / S0, (880 - ust) / S0), g, k); b = o.getbbox(); kil = olc(im)
        ic = [o.getpixel((round((DIP[0] + E[0] * L * f - sol) / S0), round((DIP[1] + E[1] * L * f - ust) / S0)))[3] > 0 for f in [i / 40 for i in range(2, 30)]]
        print(ad, "boy", b[3] - b[1], "kılıç %.0f namlu %.0f" % kil, "namlu dolu", sum(ic), "/", len(ic), "parça", [len(q) for q in ob[:4]]); out.append((ad, o, kil[0]))
    p = Image.new("RGB", (1680 + 300, 720), (150, 151, 156)); d = ImageDraw.Draw(p); d.font = ImageFont.truetype("arial.ttf", 20)
    for i, (ad, o, n) in enumerate(out): q = o.resize((840, 680), 0); p.paste(q, (i * 840, 36), q); d.text((i * 840 + 10, 8), ("üretilen v2" if ad == "v2" else "bel temizlenmiş") + f": kılıç {n:.0f} px", fill=(20, 20, 20))
    q = Image.open(f"{A}/demirci_idle_katman/birlikte/00.png"); q = q.crop(q.getbbox()); q = q.resize((q.width * 2, q.height * 2), 0); p.paste(q, (1710, 36 + 650 - q.height), q); d.text((1700, 8), "oyundaki bekleme", fill=(20, 20, 20)); p.save(f"{A}/demirci_kombo_baslangic_v2_onizleme.png")
