"""Kombo videosunun önizlemesi (oyuna paketlemez): dört vuruştan seçme kareler, elle okunan kılıç boyu, beyaz izli kareler (PNG); videonun kendi hızında hareket (GIF).

Çalıştır (anim klasöründe):  python tools/demirci_kombo_video_onizleme.py
"""
import math
from PIL import Image, ImageDraw, ImageFont
from demirci_resim_kare import A
Z = (150, 151, 156); D = f"{A}/demirci_kombo_video_kare"
# kare: (ad, topuz, uç) tuval noktaları, oyun pikseli, elle okundu; None: ölçülmez
SEC = [(0, "başlangıç", (273, 390), (343, 271)), (12, "1. hazırlık", (128, 310), (244, 201)), (22, "1. VURUŞ", (350, 352), (501, 342)), (30, "2. VURUŞ (kaldırış)", (325, 350), (418, 237)), (34, "2. bitiş / 3. hazırlık", (144, 242), (305, 234)),
       (46, "3. VURUŞ", (303, 467), (421, 543)), (68, "AĞIR: kaldırma", (299, 329), (296, 178)), (80, "AĞIR: geriliş", (161, 237), (95, 372)), (92, "AĞIR: iniş", (334, 315), (247, 174)), (100, "AĞIR VURUŞ", (271, 461), (373, 544))]
IZ = [18, 19, 41, 42, 43, 93, 94]


def yazi(n): return ImageFont.truetype("arial.ttf", n)


def png():
    en, boy = 400, 440; p = Image.new("RGB", (en * 6, boy * 2 + 400), Z); d = ImageDraw.Draw(p); d.font = yazi(19)
    q = Image.open(f"{A}/demirci_idle_katman/birlikte/00.png").convert("RGBA"); q = q.crop(q.getbbox()); p.paste(q, (120, boy - 12 - q.height), q); d.text((8, 6), "oyundaki bekleme", fill="black")
    for i, (n, ad, a, b) in enumerate(SEC, 1):
        o = Image.open(f"{D}/{n:03d}.png"); X, Y = i % 6 * en, i // 6 * boy; sol = max(0, min(o.getbbox()[0] - 15, 600 - en)); dy = Y + boy - 12 - 547; k = o.crop((sol, 140, sol + en, 560)); p.paste(k, (X, dy + 140), k)
        d.text((X + 8, Y + 6), f"{ad} (kare {n})", fill="black"); d.text((X + 8, Y + 28), f"kılıç {math.dist(a, b):.0f} px", fill=(150, 0, 0)); u = math.dist(a, b); nx, ny = (b[1] - a[1]) / u * 14, -(b[0] - a[0]) / u * 14
        d.line([(X + a[0] - sol + nx, dy + a[1] + ny), (X + b[0] - sol + nx, dy + b[1] + ny)], fill=(200, 0, 0), width=2)
    Y = boy * 2; d.text((8, Y + 6), "Modelin çizdiği beyaz izli kareler (kullanılamaz; kaynak videodan):", fill="black")
    for i, n in enumerate(IZ): k = Image.open(f"{A}/demirci_kombo_v1_frames/{n:03d}.png").convert("RGB").crop((70, 200, 600, 640)).resize((336, 279), Image.LANCZOS); p.paste(k, (i * 342 + 4, Y + 60)); d.text((i * 342 + 8, Y + 34), f"kare {n}", fill="black")
    p.save(f"{A}/demirci_kombo_video_onizleme.png")


def gif():
    F = []; f = yazi(18); ADLAR = [(17, "1. hazırlık"), (28, "1. vuruş"), (39, "2. vuruş"), (59, "3. vuruş"), (66, "duruş"), (91, "ağır: hazırlık"), (106, "ağır vuruş"), (120, "dönüş")]
    for n in range(121):
        o = Image.open(f"{D}/{n:03d}.png"); z = Image.new("RGB", (460, 420), Z); k = o.crop((60, 140, 520, 560)); z.paste(k, (0, 0), k); ImageDraw.Draw(z).text((8, 6), next(a for s, a in ADLAR if n <= s), fill="black", font=f); F.append(z)
    pal = Image.new("RGB", (460 * 6, 420 * 4)); [pal.paste(F[i * 5], (i % 6 * 460, i // 6 * 420)) for i in range(24)]; pal = pal.quantize(255, dither=0); F = [x.quantize(palette=pal, dither=0) for x in F]
    F[0].save(f"{A}/demirci_kombo_video_onizleme.gif", save_all=True, append_images=F[1:], duration=40, loop=0, disposal=1)


if __name__ == "__main__": png(); gif(); print([(n, round(math.dist(a, b))) for n, _, a, b in SEC])
