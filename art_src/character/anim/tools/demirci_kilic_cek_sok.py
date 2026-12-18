"""Kılıcı çekme ve kınına sokma için kombo videosunda ne var: ÇEKİŞ DE SOKUŞ DA YOK, kılıç 0–120 arası her karede elde.

GIF, uydurma yapmadan olabilecek en yakın akışı gösterir: bekleme → (kesme) → 1. vuruş → toparlanma → kılıç elde bekleyiş (113, 115, 118) → (kesme) → bekleme.
Katman klasörü üretilmez. Çıktı: demirci_kilic_cek_sok.gif. Çalıştır (anim klasöründe):  python tools/demirci_kilic_cek_sok.py
"""
import json, os
from PIL import Image, ImageDraw, ImageFont
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); FX, FY = 232, 542; KIR = (60, 130, 540, 556)
kat = lambda ad: [(Image.open(f"{A}/demirci_{ad}_katman/birlikte/{i:02d}.png").convert("RGBA"), ms, v) for i, (ms, v) in enumerate(zip(*[json.load(open(f"{A}/demirci_{ad}_katman/klip.json"))[k] for k in ("ms", "video_kareleri")]))]
vid = lambda n: Image.open(f"{A}/demirci_kombo_video_kare/{n:03d}.png").convert("RGBA")
bek = Image.new("RGBA", (600, 560)); bek.alpha_composite(Image.open(f"{A}/demirci_idle_katman/birlikte/00.png").convert("RGBA"), (FX - 154, FY - 324))
D = [(bek, 700, "bekleme, kılıç kında", "")] + [(i, m, f"1. vuruş, video {v}", "ÇEKİŞ YOK: kılıç birden elde" if v == 16 else "") for i, m, v in kat("attack_1")] + [(i, m, f"toparlanma, video {v}", "") for i, m, v in kat("attack_1_rec")]
D += [(vid(n), m, f"kılıç elde, video {n}", "") for n, m in ((113, 60), (115, 80), (118, 160))] + [(bek, 900, "bekleme, kılıç kında", "SOKUŞ YOK: kılıç birden kında")]
f, b = ImageFont.truetype("arial.ttf", 18), ImageFont.truetype("arialbd.ttf", 18); G, S = [], []; k = 0
for im, ms, ad, uyari in D:
    c = im.crop(KIR); g = Image.new("RGB", c.size, (150, 151, 156)); g.paste(c, (0, 0), c); d = ImageDraw.Draw(g); d.text((8, 6), f"{ad}, {ms} ms", font=f, fill=(20, 20, 20)); d.text((8, 28), uyari, font=b, fill=(190, 20, 20)); v = int((ms + k) / 10 + .5) * 10; k += ms - v; G.append(g); S.append(v)
p = Image.new("RGB", (G[0].width, G[0].height * 3)); [p.paste(G[j], (0, q * G[0].height)) for q, j in enumerate((0, 1, 8))]; p = p.quantize(255)
G = [g.quantize(palette=p, dither=0) for g in G]; G[0].save(f"{A}/demirci_kilic_cek_sok.gif", save_all=True, append_images=G[1:], duration=S, loop=0, disposal=1); print(len(G), S)
