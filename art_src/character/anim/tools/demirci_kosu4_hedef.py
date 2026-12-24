"""Kredisiz ön kanıt, OYUN HIZINDA (tur 633 ms, 130 birim/sn): üstte bugünkü koşu (oyundaki kareler), ortada yeni kol (ilk taslak), altta yeni kol + omuz ve göğüs (manken, çırak değil).

python -B tools/demirci_kosu4_hedef.py <ortak not klasörü>   → demirci_kosu4_hedef.gif (oyun hızı), _yavas.gif (4 kat yavaş), _kareler.png (kare sayfası)
Üç satır da aynı evrede ve aynı ayakla basar; çırak ekranda 147 piksel (oyunun kendi uzaklığı). Mankenin kolları yalnız burada boyalı. İki satırlı ilk hâli: demirci_kosu4_hedef_v1*.
"""
import os, sys
sys.dont_write_bytecode = True
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); NOT = sys.argv[1]
sys.path[:0] = [NOT + "/geri_bildirim", NOT + "/geri_bildirim_2", os.path.dirname(os.path.abspath(__file__))]
from PIL import Image, ImageDraw
from gif_yaz import gif_yaz
from kontrast import yazi
import demirci_kosu4_manken as Y
M = Y.M

W, H, YER, X0 = 470, 226, 192, 220; K = 4; TUR = 38; BIRIM = 130 / 60; POZ0 = 55       # panel, taban çizgisi, çırağın yeri; bir karede alınan yol (birim)
KOLR = ((236, 132, 52), (146, 58, 40)); ONLUK = (122, 84, 58); TURLAR = 3; OTEL = TURLAR * TUR * BIRIM           # film üç tur: yer de aynı yola tam oturur
TAS = [(OTEL / 27 * i + (i * 7919) % 97 % 6, i) for i in range(27)]


def zemin(p, x):
    d = ImageDraw.Draw(p); d.rectangle((0, 0, W, YER), fill=(226, 190, 128)); d.rectangle((0, YER - 34, W, YER), fill=(214, 172, 108)); d.rectangle((0, YER, W, H), fill=(92, 72, 58)); d.rectangle((0, YER, W, YER + 3), fill=(140, 108, 78))
    for b, i in TAS:
        s = (i * 7919) % 97; b = (b - x + 60) % OTEL - 60; g = round(b * K); q = 2 + s % 4
        if g > W + 20: continue
        if s % 3: d.rectangle((g, YER + 8 + s % 22, g + q * 2, YER + 8 + s % 22 + q), fill=(120, 96, 76))
        else: [d.line((g + t * 3, YER, g + t * 4, YER - 6 - (s + t) % 6), fill=(150, 112, 62), width=2) for t in (-1, 0, 1)]


CIRAK = [Image.open(f"{A}/demirci_kosu3_al2/birlikte/{i:02d}.png").convert("RGBA").convert("RGBa").resize((160, 165), Image.BOX).convert("RGBA") for i in range(TUR)]      # kök (158, 320) → (79, 160)
MANKEN = {k: [M.ciz(f(M.evre(POZ0 + i)), None, 280, 147, 250, 130, 4, kolr=KOLR, onluk=on) for i in range(TUR)] for k, f, on in (("yeni", Y.kosu, None), ("omuz", Y.kosu_omuz, ONLUK))}
AD = ("Bugün, oyunda", "Yeni kol (ilk taslak)", "Yeni kol + omuz ve göğüs")


def kare(t, ek=""):
    """t: fizik karesi (1/60 sn)"""
    i = int(t) % TUR; o = Image.new("RGB", (W, 3 * H + 12), (22, 21, 26))
    for s in range(3):
        p = Image.new("RGB", (W, H)); zemin(p, t * BIRIM); f, kok = (CIRAK[i], (79, 160)) if s == 0 else (MANKEN[("yeni", "omuz")[s - 1]][i], (130, 250)); p.paste(f, (X0 - kok[0], YER - kok[1]), f)
        ImageDraw.Draw(p).text((10, 6), AD[s] + ek, font=yazi(19), fill=(60, 34, 20)); o.paste(p, (0, s * (H + 6)))
    return o


if __name__ == "__main__":
    n = round(TURLAR * TUR / 60 * 50); F = [kare(int(j * 60 / 50 + 1e-6)) for j in range(n)]; y = f"{A}/demirci_kosu4_hedef"
    gif_yaz(F, y + ".gif", (3, 20, 41, 60), ((60, 34, 20), *KOLR, ONLUK), 20); print("oyun hizi", F[0].size, n, "kare", n * 20, "ms", os.path.getsize(y + ".gif") // 1024, "KB")
    F = [kare(j, " (4 kat yavaş)") for j in range(TURLAR * TUR)]
    gif_yaz(F, y + "_yavas.gif", (3, 20, 41, 60), ((60, 34, 20), *KOLR, ONLUK), 70); print("yavas", len(F), "kare", os.path.getsize(y + "_yavas.gif") // 1024, "KB")
    # kare sayfası: turun her ikinci karesi, üç satır: oyundaki çırak, ilk taslak, omuzlu taslak
    L = list(range(0, TUR, 2)); w, h, sut = 176, 178, 10; bas = 46; bl = 3 * h + 24; s = Image.new("RGB", (sut * w, bas + 2 * bl), (205, 172, 97)); d = ImageDraw.Draw(s)
    d.text((10, 8), "Bir tur, her ikinci kare. Üst: bugün, oyunda · orta: yeni kol (ilk taslak) · alt: yeni kol + omuz ve göğüs", font=yazi(24), fill=(50, 28, 16))
    for j, i in enumerate(L):
        for r, (f, kok) in enumerate(((CIRAK[i], (79, 160)), (MANKEN["yeni"][i], (130, 250)), (MANKEN["omuz"][i], (130, 250)))):
            x, yy = j % sut * w + 88, bas + j // sut * bl + r * h + 166; kes = f.crop((kok[0] - 88, kok[1] - 160, kok[0] + 88, kok[1] + 6)); s.paste(kes, (x - 88, yy - 160), kes); d.line((x - 88, yy + 2, x + 88, yy + 2), fill=(150, 118, 62))
            if r == 0: d.text((x - 84, yy - 160), str(i), font=yazi(15), fill=(90, 50, 20))
    s.save(y + "_kareler.png"); print(s.size)
