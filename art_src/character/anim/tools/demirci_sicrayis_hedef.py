"""Ağaçtan ve yaydan sıçrayışın hedef filmi, OYUN HIZINDA ve oyunun uzaklığında (çırak 147 piksel, 1 birim 4 piksel). Kredisiz.

Renkli çırak: oyundaki kareler (koşu, bugünkü sıçrayış, düşüş, iniş). Gri: yeni hareketin mankeni. Yol, nesnenin bükülmesi ve 35 ms'lik duraklama oyunun kendi sayılarıyla (player_leap.gd, leap_body.gd).
python -B tools/demirci_sicrayis_hedef.py <ortak not klasörü>   → demirci_sicrayis_{agac,yay}_hedef.gif (oyun hızı), _yavas.gif (4 kat yavaş), demirci_sicrayis_kareler.png
"""
import math, os, sys
sys.dont_write_bytecode = True
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); NOT = sys.argv[1]; KOK = os.path.join(A, "..", "..", "..")
sys.path[:0] = [NOT + "/geri_bildirim", NOT + "/geri_bildirim_2", os.path.dirname(os.path.abspath(__file__))]
from functools import lru_cache
from PIL import Image, ImageDraw
from gif_yaz import gif_yaz
from kontrast import yazi
from cirak import cirak, klip
import demirci_sicrayis_manken as S

K, SOL, SAG, UST, ALT = 4, -74, 214, 100, 12           # 1 birim 4 piksel; panelin kapsadığı yer (birim)
W, H = (SAG - SOL) * K, (UST + ALT) * K; DURAK = 2.1    # kopuş duraklaması: 35 ms = 2,1 ekran karesi
KOLR = ((236, 132, 52), (146, 58, 40)); KOSU = 24       # yaklaşma: kaç kare koşuyor
SALLAN = {"leap_tree": dict(push=15.0, bend=.05, hold=.05, drawn=.1, period=.44, time=1.15, calm=1.6), "leap_bow": dict(push=6.5, bend=.035, hold=0.0, drawn=.07, period=.15, time=.6, calm=1.8)}


@lru_cache(None)
def parca(ad, k): y = f"{KOK}/assets/scenery/steppe_dusk/{ad}_{k}"; return Image.open(y + ".png").convert("RGBA"), Image.open(y + "_cloth.png").convert("RGBA")


def nesne(ad, t, yon=1):
    """t: itileli beri (sn), None: duruyor. Sıra sıra kayar (leap_bend.gdshader); bez gövdeyle birlikte"""
    q = SALLAN[ad]; k, b = 1, 0.0
    if t is not None and t < q["time"]:
        k = 2 if t < q["drawn"] else 3; s = t - q["bend"] - q["hold"]; w = min(t / q["bend"], 1); b = -yon * q["push"] * (w * w * (3 - 2 * w) if s < 0 else math.cos(2 * math.pi * s / q["period"]) * max(0, 1 - s / (q["time"] - q["bend"] - q["hold"])) ** q["calm"])
    g, z = parca(ad, k); im = g.copy(); im.alpha_composite(z); w, h = im.size; pay = 72; o = Image.new("RGBA", (w + 2 * pay, h))
    for y in range(h): u = max(0.0, min(1.0, (304 - y) / 226)); o.paste(im.crop((0, y, w, y + 1)), (pay + round(b * 4 * u * u), y))
    return o, (120 + pay, 304)


def zemin():
    p = Image.new("RGB", (W, H), (226, 190, 128)); d = ImageDraw.Draw(p); y = UST * K; d.rectangle((0, y - 60, W, y), fill=(214, 172, 108)); d.rectangle((0, y, W, H), fill=(92, 72, 58)); d.rectangle((0, y, W, y + 4), fill=(140, 108, 78))
    for i in range(48): s = (i * 7919) % 97; x = (i * 24 + s % 13); d.rectangle((x, y + 10 + s % 26, x + 4 + s % 7, y + 13 + s % 26), fill=(120, 96, 76)); [d.line((x + t * 3, y, x + t * 4, y - 6 - (s + t) % 6), fill=(150, 112, 62), width=2) for t in (-1, 0, 1) if s % 3 == 0]
    return p


ZEMIN = zemin(); px = lambda x, y: (round((x - SOL) * K), round((UST - y) * K))


def klipte(ad, ms):
    m = klip(ad)["ms"]
    for i, v in enumerate(m):
        if ms < v: return i
        ms -= v
    return len(m) - 1


def oyuncu(ad, n):
    """n: tuşa basıştan sonraki oyun karesi (duraklama sayılmaz; eksi: koşuyor) → resim, kök, yer (birim)"""
    if n < 0: x = (n + 1) * 130 / 60 - 0; f, k = cirak("run_v3", (n - 9) % 38); return f, k, (x, 0)
    if n < S.KARE:
        yer = S.kok(n)
        if ad == "bugun": f, k = cirak("dash", 0) if n < 10 else cirak("jump_fall", klipte("jump_fall", (n - 10) * 1000 / 60)); return f, k, yer
        f, k = S.resim(ad, n, kolr=KOLR); return f, k, yer
    ms = (n - S.KARE) * 1000 / 60 * 1.6; f, k = cirak("jump_land", klipte("jump_land", ms)) if ms < sum(klip("jump_land")["ms"]) else cirak("idle", 0); return f, k, (S.YOL, 0)      # iniş oyunda 1,6 kat hızlı oynar


resimler = lru_cache(None)(oyuncu)
def an(e): return e if e < 0 else 0 if e < 1 + DURAK else e - DURAK      # ekran karesi → oyun karesi (basışta duraklar)


def panel(ad, nes, e, yazisi):
    n = math.floor(an(e) + 1e-6); p = ZEMIN.copy(); g, (gx, gy) = nesne(nes, None if n < 0 else max(0, an(e)) / 60); x, y = px(0, 0); p.paste(g, (x - gx, y - gy), g)
    f, k, (bx, by) = resimler(ad, n); x, y = px(bx, by); p.paste(f, (x - k[0], y - k[1]), f); ImageDraw.Draw(p).text((12, 8), yazisi, font=yazi(24), fill=(60, 34, 20)); return p


def film(nes, satirlar, yol, ek=""):
    son = S.KARE + 16 + DURAK; R = [(ad, y) for ad, y in satirlar]
    def kare(e): o = Image.new("RGB", (W, len(R) * H + 6 * (len(R) - 1)), (22, 21, 26)); [o.paste(panel(ad, nes, e, y), (0, i * (H + 6))) for i, (ad, y) in enumerate(R)]; return o
    n = round((KOSU + son) / 60 * 50); F = [kare(-KOSU + j * 1.2) for j in range(n)]; F += [F[-1]] * 20; gif_yaz(F, yol + ".gif", (2, n // 2, n // 2 + 8, n - 6), ((60, 34, 20), *KOLR, (222, 223, 226), (118, 120, 126)), 20); print(yol, F[0].size, n * 20, "ms + 400 ms bekleme", os.path.getsize(yol + ".gif") // 1024, "KB")
    F = [kare(-6 + j) for j in range(round(son) + 6)]; F += [F[-1]] * 8; gif_yaz(F, yol + "_yavas.gif", (2, 14, 24, 40), ((60, 34, 20), *KOLR, (222, 223, 226), (118, 120, 126)), 70); print("  yavas", os.path.getsize(yol + "_yavas.gif") // 1024, "KB")


def serit(satirlar, yol, kareler=(0, 2, 5, 9, 14, 19, 25, 33)):
    """Bütün uçuş tek resimde: seçilen kareler oyundaki yerlerinde"""
    o = Image.new("RGB", (W, len(satirlar) * H + 6 * (len(satirlar) - 1)), (22, 21, 26))
    for i, (ad, nes, y) in enumerate(satirlar):
        p = ZEMIN.copy(); g, (gx, gy) = nesne(nes, 0.0); a, b = px(0, 0); p.paste(g, (a - gx, b - gy), g)
        for n in kareler: f, k, (bx, by) = resimler(ad, n); a, b = px(bx, by); p.paste(f, (a - k[0], b - k[1]), f); ImageDraw.Draw(p).text((a - 14, H - 26), f"{n}", font=yazi(18), fill=(236, 214, 170))
        ImageDraw.Draw(p).text((12, 8), y, font=yazi(24), fill=(60, 34, 20)); o.paste(p, (0, i * (H + 6)))
    o.save(yol); print(yol, o.size)


if __name__ == "__main__":
    serit((("bugun", "leap_tree", "Bugün (ağaçta da yayda da aynı)"), ("agac", "leap_tree", "Yeni, ağaç"), ("yay", "leap_bow", "Yeni, yay (toplanıp açılır)"), ("takla", "leap_bow", "Yeni, yay (öne takla)")), f"{A}/demirci_sicrayis_kareler.png")
    film("leap_tree", (("bugun", "Bugün, ağaç"), ("agac", "Yeni, ağaç")), f"{A}/demirci_sicrayis_agac_hedef")
    film("leap_bow", (("yay", "Yeni, yay (toplanıp açılır)"), ("takla", "Yeni, yay (öne takla)")), f"{A}/demirci_sicrayis_yay_hedef")
