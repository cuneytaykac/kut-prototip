"""Üretilen dash duruşunu (demirci_dash_v1.png) oyun boyuna indirir ve önizleme yapar. Oyuna paketlenmez.

Ölçek: baş boyu koşu karesiyle eşit (saç tepesinden çeneye). Çıktı: demirci_dash_kare.png, demirci_dash_onizleme.png. Çalıştır (anim klasöründe):  python tools/demirci_dash_onizleme.py
"""
import math
from PIL import Image, ImageDraw, ImageFont
from demirci_yesil_kare import A, maske, parcalar, indir, paletler
W, H = 300, 330; TEPE, CENE, KOR = 400, 893, (1747, 1127)      # kaynakta elle okundu: saç tepesi, çene, Kor'un ortası
kosu = lambda n, t="birlikte": Image.open(f"{A}/demirci_run_katman/{t}/{n:02d}.png").convert("RGBA")

if __name__ == "__main__":
    im = Image.open(f"{A}/demirci_dash_v1.png").convert("RGB"); w, h = im.size; ob = parcalar(maske(im), 400); t = bytearray(b"\xff" * (w * h))
    for n in ob[0]: t[n] = 0
    m = Image.frombytes("L", (w, h), bytes(t)); x0, y0, x1, y1 = m.point(lambda v: 255 - v).getbbox()
    by = kosu(1, "bas").getbbox(); S = (CENE - TEPE) / (by[3] - by[1]); sol, ust = (x0 + x1) / 2 - W / 2 * S, y1 - 325 * S
    o = indir(im, m, S, sol, ust, W, H, ((KOR[0] - sol) / S, (KOR[1] - ust) / S), *paletler()); o.save(f"{A}/demirci_dash_kare.png"); b = o.getbbox()
    print("parça", [len(q) for q in ob[:4]], "ölçek %.2f" % S, "kare", b[2] - b[0], "x", b[3] - b[1], "koşu başı", by)
    p = Image.new("RGB", (2060, 800), (150, 151, 156)); d = ImageDraw.Draw(p); f = ImageFont.truetype("arial.ttf", 22); yer = 740
    q = im.crop((x0 - 60, y0 - 60, x1 + 60, y1 + 60)); k = 680 / q.height; q = q.resize((round(q.width * k), 680), Image.LANCZOS); p.paste(q, (10, yer - 680 + round(60 * k))); X = q.width + 30
    for ad, j in ((f"oyun boyu ({b[2] - b[0]}x{b[3] - b[1]}), 2 kat", o), ("şimdiki dash (koşu 1), 2 kat", kosu(1)), ("koşu 14, 2 kat", kosu(14))):
        j = j.crop(j.getbbox()); j = j.resize((j.width * 2, j.height * 2), 0); p.paste(j, (X, yer - j.height), j); d.text((X, 14), ad, font=f, fill=(20, 20, 20)); X += j.width + 30
    d.text((14, 14), "üretilen (demirci_dash_v1)", font=f, fill=(20, 20, 20)); p = p.crop((0, 0, X, 800)); p.save(f"{A}/demirci_dash_onizleme.png"); print(p.size)
