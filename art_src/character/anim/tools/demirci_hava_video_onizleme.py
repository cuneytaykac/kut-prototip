"""Hava vuruşu videosunun önizlemesi (oyuna paketlemez). Kareler olduğu gibidir: yapıştırma, kaydırma, düzeltme yok.

PNG: seçilen kareler 147 px ekran boyunda (renkli ve siluet) ve çizildiği boyda; altta kullanılamaz kareler. GIF'i demirci_hava_video_gif.py yapar.
Çalıştır (anim klasöründe):  python tools/demirci_hava_video_onizleme.py
"""
from PIL import Image, ImageDraw, ImageFont
from demirci_resim_kare import A
Z = (150, 151, 156); D = f"{A}/demirci_hava_video_kare"; K = lambda n: Image.open(f"{D}/{n:03d}.png"); F = lambda n, b="": ImageFont.truetype(f"arial{b}.ttf", n)
HAVA = [(10, 40, "geriliş"), (13, 30, "geriliş sonu"), (20, 70, "İSABET"), (21, 50, "isabet sonu"), (22, 50, "toparlanma"), (24, 70, "toparlanma")]
DALIS = [(38, 40, "kaldırış"), (45, 110, "tepede asılı"), (57, 40, "asılı sonu"), (58, 30, "iniş başı"), (59, 30, "iniş (yüz bulanık)"), (60, 30, "iniş (uç kadraj dışı)")]
CARPIS = [(67, 110, "ÇARPIŞ"), (70, 60, "çömelik"), (75, 60, "çömelik"), (80, 60, "çömelik"), (86, 80, "çömelik"), (96, 120, "çömelik son")]
KOTU = [(7, "bulanık"), (9, "kılıç bulanık"), (15, "kılıç eğik"), (16, "beyaz iz"), (17, "beyaz iz"), (18, "beyaz iz"), (19, "beyaz iz"), (25, "gövde bulanık"), (33, "yüz silik"), (34, "bulanık"), (35, "bulanık"), (37, "eller bulanık"), (61, "İKİ NAMLU"), (64, "yerde kırıntı")]


def siluet(o): s = Image.new("RGBA", o.size, (22, 22, 24, 255)); s.putalpha(o.getchannel("A")); return s


def png():
    w, h1, h2 = 400, 530, 270; kh = 250; p = Image.new("RGB", (w * 6, 3 * (h1 + h2 + 40) + 2 * kh + 60), Z); d = ImageDraw.Draw(p); Y = 0
    for ad, L in (("HAVADA VURUŞ: iyi. 13 ile 20 arasındaki kareler izli, araya kare konmadı", HAVA), ("AŞAĞI DALIŞ: istenen olmadı. Kılıç aşağı çevrilmiyor, baş üstünden iniyor", DALIS), ("YERE ÇARPIŞ: iyi. Kılıç yere saplı, iki el kabzada", CARPIS)):
        d.rectangle([0, Y, w * 6, Y + 32], fill=(52, 54, 60)); d.text((10, Y + 4), ad, font=F(21, "bd"), fill="white"); Y += 36
        for i, (n, ms, t) in enumerate(L):
            o = K(n); o = o.crop(o.getbbox()); s = o.resize((o.width // 2, o.height // 2), 0); X = i * w; d.text((X + 8, Y + 4), f"kare {n}, {ms} ms: {t}", font=F(18), fill=(20, 20, 20))
            p.paste(o, (X + (w - o.width) // 2, Y + h1 - 6 - o.height), o); p.paste(s, (X + 100 - s.width // 2, Y + h1 + h2 - 12 - s.height), s); q = siluet(s); p.paste(q, (X + 300 - s.width // 2, Y + h1 + h2 - 12 - s.height), q)
        Y += h1 + h2 + 4
    d.rectangle([0, Y, w * 6, Y + 32], fill=(130, 30, 30)); d.text((10, Y + 4), "KULLANILAMAZ KARELER (147 px ekran boyunda)", font=F(21, "bd"), fill="white"); Y += 36; c = w * 6 // 7
    for i, (n, t) in enumerate(KOTU):
        o = K(n); o = o.crop(o.getbbox()); s = o.resize((o.width // 2, o.height // 2), 0); X, y = i % 7 * c, Y + i // 7 * kh; d.text((X + 8, y + 2), f"{n}: {t}", font=F(17), fill=(120, 0, 0)); p.paste(s, (X + (c - s.width) // 2, y + kh - 4 - s.height), s)
    p.save(f"{A}/demirci_hava_video_onizleme.png")


if __name__ == "__main__": png()
