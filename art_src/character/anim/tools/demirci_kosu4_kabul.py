"""Yeni koşu videosu (demirci_kosu4_v1) kabul filmi, OYUN HIZINDA (tur 633 ms, 130 birim/sn): solda bugünkü oyun koşusu, sağda yeni videonun seçilen turu. Yalnız önizleme: katman, boya ve paket yok.

python -B tools/demirci_kosu4_kabul.py <ortak not klasörü>
  → demirci_kosu4_kabul.gif             bugün oyunda (al boyalı) | yeni video (kendi renginde)
    demirci_kosu4_kabul_ayni_renk.gif   ikisi de boyasız: yalnız hareket kıyaslanır
    demirci_kosu4_kabul_yavas.gif       aynısı, 4 kat yavaş
    demirci_kosu4_kabul_kareler.png     bir turun 38 karesi, üstte bugün, altta yeni
"""
import os, sys
sys.dont_write_bytecode = True
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); NOT = sys.argv[1]
sys.path[:0] = [NOT + "/geri_bildirim", NOT + "/geri_bildirim_2", os.path.dirname(os.path.abspath(__file__))]
from PIL import Image, ImageChops, ImageDraw
from gif_yaz import gif_yaz
from kontrast import yazi

TUR = 38; BIRIM = 130 / 60; K = 4; W, H, YER, X0 = 400, 226, 192, 190; TURLAR = 3; OTEL = TURLAR * TUR * BIRIM
TAS = [(OTEL / 27 * i + (i * 7919) % 97 % 6, i) for i in range(27)]
# oyun karesi → video karesi. 57, 61 ve 62'de uzak el bozuk (bulanık, yarı silik, hayalet leke); aynı evrenin ilk turdaki temiz eşi alındı
KARE = list(range(54, 85)) + list(range(47, 54)); KARE[3], KARE[7], KARE[8] = 20, 24, 25
S, TABAN, KALCA, KALCA_X, KOK = 1.6, 848 / 1.5 + 1.6, 492 / 1.5, 148, (158, 320)       # demirci_kosu3_kare.py ile aynı yerleştirme


def video(v):
    """Ham kare → 160×165 (ekran boyu, kök 79,160); yeşil zemin ve yer çizgisi silinir"""
    im = Image.open(f"{A}/demirci_kosu4_v1_frames/{v:03d}.png").convert("RGB"); r, g, b = im.split(); m = ImageChops.lighter(r, b)
    a = ImageChops.subtract(g, m).point(lambda k: 0 if k > 27 else 255); im = Image.merge("RGB", (r, ImageChops.darker(g, m.point(lambda k: min(255, k + 6))), b)); im.putalpha(a)
    x, y = KALCA - KALCA_X * S, TABAN - KOK[1] * S; return im.convert("RGBa").resize((160, 165), Image.BOX, box=(x, y, x + 320 * S, y + 330 * S)).convert("RGBA")


def oyun(kl): return [Image.open(f"{A}/{kl}/birlikte/{i:02d}.png").convert("RGBA").convert("RGBa").resize((160, 165), Image.BOX).convert("RGBA") for i in range(TUR)]


def zemin(p, x):
    d = ImageDraw.Draw(p); d.rectangle((0, 0, W, YER), fill=(226, 190, 128)); d.rectangle((0, YER - 34, W, YER), fill=(214, 172, 108)); d.rectangle((0, YER, W, H), fill=(92, 72, 58)); d.rectangle((0, YER, W, YER + 3), fill=(140, 108, 78))
    for b, i in TAS:
        s = (i * 7919) % 97; b = (b - x + 60) % OTEL - 60; g = round(b * K); q = 2 + s % 4
        if g > W + 20: continue
        if s % 3: d.rectangle((g, YER + 8 + s % 22, g + q * 2, YER + 8 + s % 22 + q), fill=(120, 96, 76))
        else: [d.line((g + t * 3, YER, g + t * 4, YER - 6 - (s + t) % 6), fill=(150, 112, 62), width=2) for t in (-1, 0, 1)]


def kare(sol, sag, adlar, t):
    """t: fizik karesi (1/60 sn)"""
    i = int(t) % TUR; o = Image.new("RGB", (2 * W + 8, H), (22, 21, 26))
    for s, f in enumerate((sol[i], sag[i])):
        p = Image.new("RGB", (W, H)); zemin(p, t * BIRIM); p.paste(f, (X0 - 79, YER - 160), f); ImageDraw.Draw(p).text((10, 6), adlar[s], font=yazi(19), fill=(60, 34, 20)); o.paste(p, (s * (W + 8), 0))
    return o


if __name__ == "__main__":
    YENI = [video(v) for v in KARE]; AL, HAM = oyun("demirci_kosu3_al2"), oyun("demirci_kosu3_katman"); n = round(TURLAR * TUR / 60 * 50); y = f"{A}/demirci_kosu4_kabul"; renk = ((60, 34, 20), (178, 44, 40), (236, 120, 40), (214, 150, 118))
    for ek, sol, adlar in (("", AL, ("Bugün, oyunda", "Yeni video (boyası sonra)")), ("_ayni_renk", HAM, ("Bugün (boyasız)", "Yeni video (boyasız)"))):
        F = [kare(sol, YENI, adlar, int(j * 60 / 50 + 1e-6)) for j in range(n)]; gif_yaz(F, f"{y}{ek}.gif", (3, 20, 41, 60), renk, 20); print(ek or "oyun hizi", F[0].size, n, "kare", n * 20, "ms", os.path.getsize(f"{y}{ek}.gif") // 1024, "KB")
    F = [kare(HAM, YENI, ("Bugün (4 kat yavaş)", "Yeni video (4 kat yavaş)"), j) for j in range(TURLAR * TUR)]; gif_yaz(F, y + "_yavas.gif", (3, 20, 41, 60), renk, 70); print("yavas", len(F), "kare", os.path.getsize(y + "_yavas.gif") // 1024, "KB")
    w, h, sut, bas = 176, 172, 10, 44; bl = 2 * h + 14; s = Image.new("RGB", (sut * w, bas + 4 * bl), (205, 172, 97)); d = ImageDraw.Draw(s); d.text((10, 8), "Bir turun 38 karesi. Üst: bugün (boyasız) · alt: yeni video. Sayı = oyundaki kare / videodaki kare", font=yazi(24), fill=(50, 28, 16))
    for i in range(TUR):
        for r, f in enumerate((HAM[i], YENI[i])):
            x, yy = i % sut * w + 88, bas + i // sut * bl + r * h + 164; s.paste(f, (x - 79, yy - 160), f); d.line((x - 88, yy + 1, x + 88, yy + 1), fill=(150, 118, 62))
        d.text((i % sut * w + 4, bas + i // sut * bl), f"{i} / {KARE[i]}", font=yazi(15), fill=(90, 50, 20))
    s.save(y + "_kareler.png"); print(s.size)
