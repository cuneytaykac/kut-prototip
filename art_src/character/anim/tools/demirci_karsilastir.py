"""Eski çırak ile demircinin koşusu yan yana, ikisi de oyundaki hızında (130 birim/sn); altta kayan zemin çizgileri.
Çalıştır (anim klasöründe): python tools/demirci_karsilastir.py"""
import json
from PIL import Image, ImageDraw, ImageFont
HIZ = 130; F = ImageFont.truetype("arial.ttf", 20); B = (54, 66, 62)
eski = ("run_katman", [80, 80, 84, 102, 80, 80, 80, 54, 94, 66, 80], (162, 321), 62.5, "eski çırak")
j = json.load(open("demirci_run_katman/klip.json")); yeni = ("demirci_run_katman", j["ms"], j["ayak"], 68, "demirci (yeni)")
def yukle(k):
    d, ms, (fx, fy), ref, ad = k; o = []
    for i in range(len(ms)):
        q = Image.open(f"{d}/birlikte/{i:02d}.png").convert("RGBA"); z = Image.new("RGBA", (230, 330)); z.paste(q, (115 - fx, 310 - fy)); o.append(z.resize((460, 660), 0))
    return o, [m * ref / HIZ for m in ms], ad
def an(ms, t):
    t %= sum(ms)
    for i, m in enumerate(ms):
        if t < m: return i
        t -= m
    return len(ms) - 1
P = [yukle(eski), yukle(yeni)]; G = []; ADIM = 20; N = 233                # 233 x 20 ms: eski 11 tur, yeni 11 tur
for n in range(N):
    g = Image.new("RGB", (920, 700), B); d = ImageDraw.Draw(g); d.rectangle((0, 620, 920, 700), fill=(92, 98, 104))
    for k, (im, ms, ad) in enumerate(P):
        kay = n * ADIM * HIZ / 1000 * 8 * 2
        for x in range(-1, 4):
            X = k * 460 + (x * 160 - kay) % 640 - 90
            if k * 460 <= X < k * 460 + 452: d.rectangle((X, 622, X + 8, 640), fill=(150, 158, 160))
        q = im[an(ms, n * ADIM)]; g.paste(q, (k * 460, 0), q); d.text((k * 460 + 12, 664), ad, font=F, fill=(255, 230, 120))
    G.append(g)
pal = Image.new("RGB", (920 * 4, 700)); [pal.paste(G[i * 50], (i * 920, 0)) for i in range(4)]; pal = pal.quantize(255, dither=0)
G = [g.quantize(palette=pal, dither=0) for g in G]; G[0].save("demirci_run_karsilastirma.gif", save_all=True, append_images=G[1:], duration=ADIM, loop=0, disposal=1)
print(len(G), "kare; tur ms", [round(sum(p[1])) for p in P])
