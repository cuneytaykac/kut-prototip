"""Elle asılıp çıkma önizlemesi, GIF'leri ve ölçüleri: demirci_tutunma2_onizleme.png, demirci_tutunma2_aday.gif, _aday_yavas.gif (4 kat yavaş). Kareler olduğu gibidir.

GIF: 1 kaynak pikseli = 1 GIF pikseli (oyundaki boyun 2 katı); zıplama oyunun sayılarıyla. VARSAYIM: blok 84 birim; ilk kare boyunca karakter bulunduğu yerden klibin yerine kaydırılır (oyundaki blend gibi).
Çalıştır (anim klasöründe): python tools/demirci_tutunma2_onizleme.py
"""
import os
from PIL import Image, ImageDraw
from demirci_darbe_video_onizleme import F, siluet
from demirci_hava_video_gif import klip, an, yuk
from demirci_resim_kare import A
from demirci_tutunma2_katman import KARE, KOSE, SON
Z, ZG, BLOK = (150, 151, 156), (214, 216, 221), (104, 112, 128); R0 = klip("ledge_climb")[0]; MS = [k[2] for k in KARE]
AD = "ASILI (resim)|çekiş (zıplama 20)|çene kenarda (zıplama 22)|göğüs kenarda (26)|itiş (34)|kollar düz (42)|diz atma (47)|diz üstte (51)|kılıcı kaldırır (63)|doğrulma (67)|ayakta (71)".split("|")


def kutu(t, i): return Image.open(f"{A}/demirci_ledge_climb_katman/{t}/{i:02d}.png")
def orta(m): a = m.getchannel("A"); p = a.load(); q = [(x, y) for y in range(m.height) for x in range(m.width) if p[x, y]]; return sum(x for x, _ in q) / len(q), sum(y for _, y in q) / len(q), len(q)


def olc():
    """Gövde kökü: başın ortasından (asılı karede baş kalkık, kuşağın üst kenarından) hesaplanan, ayakta olsa ayağının geleceği yer."""
    I = lambda t: Image.open(f"{A}/demirci_idle_katman/{t}/00.png").convert("RGBA"); bx, by, bn = orta(I("bas")); bel = I("kusak").crop((0, 150, 320, 172)); kx = orta(bel)[0]; ust = 156; O = []
    for i in range(len(KARE)):
        if i == 0: m = kutu("kusak", 0).crop((0, 695, 440, 717)); x, y = orta(m)[0] - (kx - 154), kutu("kusak", 0).getbbox()[1] + 324 - ust
        else: cx, cy, n = orta(kutu("bas", i)); x, y = cx - (bx - 154), cy + 324 - by
        c = kutu("cizme", i).getbbox(); b = orta(kutu("bas", i))[2]; O.append(((x - KOSE[0]) / 8, (y - KOSE[1]) / 8)); print(i, AD[i], "gövde kökü %.1f %.1f" % O[-1], "kayma %.1f %.1f" % ((O[-1][0] - O[-2][0], O[-1][1] - O[-2][1]) if i else (0, 0)), "ayak altı %.1f" % ((c[3] - KOSE[1]) / 8), "sağ uç %.1f" % ((R0[i].getbbox()[2] - KOSE[0]) / 8), "baş %%%+.0f" % (100 * ((b / bn) ** .5 - 1)))
    return O


def png(O):
    w, y0, y1 = 345, 190, 890; h = y1 - y0; s2 = h // 2; p = Image.new("RGB", (w * 6, 2 * (h + s2 + 62)), Z); d = ImageDraw.Draw(p); t = 0
    for i, o in enumerate(R0):
        X, Y = i % 6 * w, i // 6 * (h + s2 + 62); d.text((X + 6, Y + 4), f"{i}. {AD[i]}", font=F(19, "bd"), fill=(20, 20, 20)); d.text((X + 6, Y + 27), f"{MS[i]} ms, başlangıç {t}; gövde {-O[i][1]:+.0f} birim".replace("-", "−"), font=F(17), fill=(40, 40, 40)); t += MS[i]
        z = Image.new("RGB", (440, 900), Z); q = ImageDraw.Draw(z); q.rectangle([KOSE[0], KOSE[1], 440, 900], fill=BLOK); u = z.copy(); z.paste(o, (0, 0), o); ImageDraw.Draw(z).line([(100, KOSE[1]), (440, KOSE[1])], fill=(220, 60, 40)); p.paste(z.crop((100, y0, 440, y1)), (X + 2, Y + 52))
        for k, g in enumerate((o, siluet(o))): v = u.copy(); v.paste(g, (0, 0), g); v = v.crop((100, y0, 440, y1)).resize((170, s2), 0); p.paste(v, (X + 2 + k * 171, Y + 56 + h))
    X, Y = 5 * w + 12, h + s2 + 62; d.multiline_text((X, Y + 30), "Kırmızı çizgi: köşe\nAlt sıra: ekran boyu\nve siyah gölge\n\nYeni kareler: 0, 1, 2\nEski klipten: 3–10\n\nBilinen kopukluk:\n2 → 3 arasında kılıç\nkından ele geçer,\nbaş öne 14 birim atlar", font=F(21), fill=(20, 20, 20), spacing=8); p.save(f"{A}/demirci_tutunma2_onizleme.png")


def gif(O):
    W, H, X, Y, B = 900, 1080, 400, 1060, 84; R = []; KX = (SON[0] - KOSE[0]) / 8; px, py = O[0]
    def ekle(o, a, x, h, y): z = Image.new("RGB", (W, H), ZG); d = ImageDraw.Draw(z); d.rectangle([0, Y, W, H], fill=BLOK); d.rectangle([X, Y - B * 8, W, H], fill=BLOK); z.paste(o, (round(X + x * 8 - a[0]), round(Y - h * 8 - a[1])), o); d.text((10, 8), y, font=F(22), fill=(30, 30, 34)); R.append(z)
    for kos in (False, True):
        for q in range(0, 400, 20): ekle(*an("idle", q), -22, 0, "bekleme")
        t = 0
        while B - yuk(t / 1000) > 46: ekle(*an("jump_rise", t), min(-7, -22 + 130 * t / 1000), yuk(t / 1000), "zıplama"); t += 20
        h = yuk(t / 1000); gx, gy = min(-7, -22 + 130 * t / 1000) - px, h - (B - py); n = sum(MS); print("yakalama", t, "ms, ayak", round(h, 1), "köşe ayağın", round(B - h, 1), "üstünde, kaydırma", round(gx, 1), round(gy, 1)); b0 = len(R)
        for q in range(0, n, 20): e = max(0, 1 - q / 60); ekle(*an("ledge_climb", q), KX + gx * e, B + gy * e, f"ASILIP ÇIKMA ({n} ms)")
        for q in range(0, 400 if kos else 600, 20): ekle(*an("run" if kos else "idle", q % sum(klip("run")[2]) if kos else q), KX + (130 * q / 1000 if kos else 0), B, "koşu" if kos else "bekleme")
    s = Image.new("RGB", (W, H * 2)); s.paste(R[b0 + 1], (0, 0)); s.paste(R[b0 + 12], (0, H)); p = s.quantize(255, dither=0); Q = [z.quantize(palette=p, dither=0) for z in R]
    for ad, ms in (("aday", 20), ("aday_yavas", 80)): f = f"{A}/demirci_tutunma2_{ad}.gif"; Q[0].save(f, save_all=True, append_images=Q[1:], duration=ms, loop=0, disposal=1); print(ad, len(Q), len(Q) * ms, "ms", os.path.getsize(f) // 1024, "KB")
    L = R[b0 - 3:b0 + 21]; s = Image.new("RGB", (8 * 300, 3 * 360)); [s.paste(z.resize((300, 360)), (i % 8 * 300, i // 8 * 360)) for i, z in enumerate(L)]; s.save(os.path.join(os.environ["TEMP"], "tut2_gif.png"))


if __name__ == "__main__": O = olc(); png(O); gif(O)
