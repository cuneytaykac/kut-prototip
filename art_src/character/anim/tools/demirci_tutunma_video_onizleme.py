"""Tutunup çıkma önizlemesi ve GIF'leri: demirci_tutunma_onizleme.png, demirci_tutunma_aday.gif, demirci_tutunma_aday_yavas.gif (4 kat yavaş). Kareler olduğu gibidir.

GIF: 1 kaynak pikseli = 1 GIF pikseli (oyundaki boyun 2 katı). Zıplama oyunun sayılarıyla (48 birim, tepeye 0,36 sn). VARSAYIM: blok 52 birim yüksek; ilk kare boyunca (40 ms) karakter bulunduğu yerden klibin yerine kaydırılır.
Çalıştır (anim klasöründe):  python tools/demirci_tutunma_video_onizleme.py
"""
import os
from PIL import Image, ImageDraw
from demirci_darbe_video_onizleme import F, siluet
from demirci_hava_video_gif import klip, an, yuk
from demirci_resim_kare import A
from demirci_tutunma_video_katman import KARE, MS, KOSE, SON
Z, ZG, BLOK = (150, 151, 156), (214, 216, 221), (104, 112, 128); R0 = klip("ledge_climb_v1")[0]; AD = "uzanış|kenara varış|TUTUNMA|çekiş|kollar düz|diz atma|diz üstte|kılıcı kaldırır|doğrulma|ayakta".split("|")
KOTU = [(13, "bulanık, kılıç izi"), (23, "çift kılıç, bulanık"), (24, "el dağınık, kılıç saydam"), (33, "yüz bulanık"), (39, "yanakta sarı leke"), (49, "hafif bulanık"), (62, "yüz bulanık"), (65, "yüz bulanık"), (69, "hafif bulanık")]


def png():
    w, y0, y1 = 450, 180, 720; h = y1 - y0; s2 = h // 2; p = Image.new("RGB", (w * 5, 2 * (h + s2 + 40) + 250), Z); d = ImageDraw.Draw(p)
    for i, o in enumerate(R0):
        X, Y = i % 5 * w, i // 5 * (h + s2 + 40); d.text((X + 8, Y + 4), f"kare {KARE[i]}, {MS[i]} ms: {AD[i]}", font=F(19, "bd"), fill=(20, 20, 20)); z = Image.new("RGB", (440, 770), Z); ImageDraw.Draw(z).rectangle([KOSE[0], KOSE[1], 440, 770], fill=BLOK); u = z.copy(); z.paste(o, (0, 0), o); p.paste(z.crop((0, y0, 440, y1)), (X + 4, Y + 30))
        for k, q in enumerate((o, siluet(o))): v = u.copy(); v.paste(q, (0, 0), q); v = v.crop((0, y0, 440, y1)); v = v.resize((220, s2), 0); p.paste(v, (X + 4 + k * 222, Y + 34 + h))
    Y = 2 * (h + s2 + 40); d.rectangle([0, Y, p.width, Y + 30], fill=(130, 30, 30)); d.text((10, Y + 4), "KULLANILAMAZ KARELER (147 px ekran boyunda)", font=F(20, "bd"), fill="white"); c = p.width // 9
    for i, (n, t) in enumerate(KOTU): o = Image.open(f"{A}/demirci_tutunma_video_kare/{n:03d}.png"); o = o.crop(o.getbbox()); o = o.resize((o.width // 2, o.height // 2), 0); d.text((i * c + 6, Y + 34), f"{n}: {t}", font=F(16), fill=(120, 0, 0)); p.paste(o, (i * c + (c - o.width) // 2, Y + 246 - o.height), o)
    p.save(f"{A}/demirci_tutunma_onizleme.png")


def gif():
    W, H, X, Y, B = 900, 800, 400, 780, 52; R = []; KX, KY = (SON[0] - KOSE[0]) / 8, 0
    def ekle(o, a, x, h, y): z = Image.new("RGB", (W, H), ZG); d = ImageDraw.Draw(z); d.rectangle([0, Y, W, H], fill=BLOK); d.rectangle([X, Y - B * 8, W, H], fill=BLOK); z.paste(o, (round(X + x * 8 - a[0]), round(Y - h * 8 - a[1])), o); d.text((10, 8), y, font=F(22), fill=(30, 30, 34)); R.append(z)
    for kos in (False, True):
        for q in range(0, 400, 20): ekle(*an("idle", q), -22, 0, "bekleme")
        t = 0
        while yuk(t / 1000) < B - 15.7: x = min(-7, -22 + 130 * t / 1000); ekle(*an("jump_rise", t), x, yuk(t / 1000), "zıplama"); t += 20
        h = yuk(t / 1000); gx, gy = x + 2.6, h - (B - 15.7); n = sum(MS)
        for q in range(0, n, 20): e = max(0, 1 - q / 40); ekle(*an("ledge_climb_v1", q), KX + gx * e, B + gy * e, "TUTUNUP ÇIKMA (300 ms)")
        for q in range(0, 400 if kos else 600, 20): ekle(*an("run" if kos else "idle", q % sum(klip("run")[2]) if kos else q), KX + (130 * q / 1000 if kos else 0), B, "koşu" if kos else "bekleme")
    s = Image.new("RGB", (W, H * 2)); s.paste(R[25], (0, 0)); s.paste(R[42], (0, H)); p = s.quantize(255, dither=0); Q = [z.quantize(palette=p, dither=0) for z in R]
    for ad, ms in (("aday", 20), ("aday_yavas", 80)): Q[0].save(f"{A}/demirci_tutunma_{ad}.gif", save_all=True, append_images=Q[1:], duration=ms, loop=0, disposal=1); print(ad, len(Q), len(Q) * ms, "ms")
    L = [z for z in R[20:62]]; s = Image.new("RGB", (7 * 450, 4 * 400)); [s.paste(z.resize((450, 400)), (i % 7 * 450, i // 7 * 400)) for i, z in enumerate(L[:28])]; s.save(os.path.join(os.environ["TEMP"], "tut_gif.png"))


if __name__ == "__main__": png(); gif()
