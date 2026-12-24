"""Kredisiz ön kanıt: oyun hızında (130 birim/sn) solda bugünkü koşu, sağda yeni videonun hareket örneği olan manken.

python -B tools/demirci_kosu3_hedef.py <ortak not klasörü>   → demirci_kosu3_hedef.gif
Sol taraf oyunun kendi kareleri ve kuralları (kosu.py, 1. hâl). Sağ taraf çırak DEĞİL, yalnız hareket hedefi.
"""
import math, os, sys
sys.dont_write_bytecode = True
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); NOT = sys.argv[1]
sys.path[:0] = [NOT + "/geri_bildirim", NOT + "/geri_bildirim_2", os.path.dirname(os.path.abspath(__file__))]
from PIL import Image, ImageDraw
import kosu as K0
from cirak import cirak, klip
from gif_yaz import gif_yaz
from kontrast import yazi
import demirci_kosu3_manken as M

K, DT, HIZ = 4, 1 / 60, 130.0; W, H, YER, BAS = 460, 262, 214, 44; ORTA = 215                # panel (piksel), taban çizgisi, çırağın ekrandaki yeri
K0.TUS = [(0.0, 0), (.5, 1), (3.3, 0)]; K0.SURE = 4.3; K0.SOL = 0.0
MS = 1000 / 60; DURAN = M.DUR


def hedef():
    """Aynı tuşlar ve aynı gövde hızı; görüntü: 3 ara kare kalkış → 38 karelik tur, kare gidilen yola bağlı (her fizik adımına bir kare) → fren kareleri → doğrulma"""
    iz, adim = K0.oynat(1); o = []; hal, p, t = "dur", 0.0, 0.0; ev = .13; once = 0.0
    for z, x, *_ in iz:
        v = (x - once) / DT; once = x; tus = [d for q, d in K0.TUS if q <= z + 1e-9][-1]
        if tus:
            if hal != "kos": hal, t, ev = ("kalk", 0.0, .13) if hal in ("dur", "fren") else (hal, t, ev)
            if hal == "kalk":
                t += DT * 1000
                if t >= 84: hal = "kos"
        elif hal in ("kos", "kalk"): hal, t = "fren", 0.0
        elif hal == "fren": t += DT * 1000
        if hal == "dur": poz = DURAN
        elif hal == "kalk": poz = M.kar(DURAN, M.kosu(ev), M.yumusak((int(t / 28) + 1) / 4))
        elif hal == "kos": ev += DT * v / HIZ / M.TC; poz = M.kosu(math.floor(ev * M.TUR + .5) / M.TUR)
        else: k = int(t / MS); a = M.F_TOPUK - 2; poz = M.poz(a + k, True) if a + k < M.KARE else M.yere(M.kar(M.poz(M.KARE - 1, True), DURAN, M.yumusak((a + k - M.KARE + 1) / 14)))
        o.append((z, x, poz))
    return iz, o


def zemin_ciz(d, x0):
    d.rectangle((0, 0, W, YER), fill=(226, 190, 128)); d.rectangle((0, YER - 34, W, YER), fill=(214, 172, 108)); d.rectangle((0, YER, W, H), fill=(92, 72, 58)); d.rectangle((0, YER, W, YER + 3), fill=(140, 108, 78))
    for i in range(int((x0 - 80) // 9), int((x0 + 140) // 9)):                            # taşlar ve otlar: hız duygusu
        s = (i * 7919) % 97; gx = round((i * 9 + s % 6 - x0) * K + ORTA); b = 2 + s % 4
        if s % 3: d.rectangle((gx, YER + 8 + s % 26, gx + b * 2, YER + 8 + s % 26 + b), fill=(120, 96, 76))
        else: [d.line((gx + q * 3, YER, gx + q * 4, YER - 6 - (s + q) % 6), fill=(150, 112, 62), width=2) for q in (-1, 0, 1)]


if __name__ == "__main__":
    iz, hd = hedef(); F = []; onb = {}; W2 = 2 * W + 12
    ic = Image.new("RGB", (W2, H + 2 * BAS), (22, 21, 26)); d = ImageDraw.Draw(ic)
    for i, (a, b) in enumerate((("Bugün", "dakikada 276 adım · adım 0,77 boy · gövde 3 piksel"), ("Hedef hareket (manken, çırak değil)", "dakikada 189 adım · adım 1,12 boy · gövde 8 piksel"))):
        x = i * (W + 12) + W // 2; d.text((x, BAS // 2), a, font=yazi(24), fill=(255, 214, 150), anchor="mm"); d.text((x, BAS + H + BAS // 2), b, font=yazi(17, False), fill=(236, 230, 220), anchor="mm")
    for n in range(round(K0.SURE * 50)):
        t = min(int(n / 50 / DT + 1e-6), len(iz) - 1); o = ic.copy()
        for i in (0, 1):
            p = Image.new("RGB", (W, H)); zemin_ciz(ImageDraw.Draw(p), iz[t][1])
            if i == 0:
                _, x, yon, clip, kare, _ = iz[t]; ad, j = ("run_start", 1 - kare) if clip == "run_stop" else (clip, kare); f, (a, b) = cirak(ad, j, yon < 0); p.paste(f, (ORTA - a, YER - b), f)
            else:
                z = hd[t][2]; an = repr(sorted(z.items()))
                if an not in onb: onb[an] = M.ciz(z, None, 260, 147, 230, 120, 4)
                p.paste(onb[an], (ORTA - 120, YER - 230), onb[an])
            o.paste(p, (i * (W + 12), BAS))
        F.append(o)
    gif_yaz(F, f"{A}/demirci_kosu3_hedef.gif", (10, 60, 120, 175), ((255, 214, 150), (236, 230, 220))); print(F[0].size, len(F), "kare", os.path.getsize(f"{A}/demirci_kosu3_hedef.gif") // 1024, "KB")
    s = Image.new("RGB", (4 * W2 // 2, 2 * (H + 2 * BAS) // 2 * 2 // 2)); [s.paste(F[k].resize((W2 // 2, (H + 2 * BAS) // 2), Image.LANCZOS), (j % 4 * (W2 // 2), j // 4 * ((H + 2 * BAS) // 2))) for j, k in enumerate((10, 27, 60, 64, 68, 72, 168, 176))]; s.save(sys.argv[2] if len(sys.argv) > 2 else f"{A}/_hedef.png")
