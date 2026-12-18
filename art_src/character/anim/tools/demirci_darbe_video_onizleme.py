"""Darbe ve ölüm videosunun önizlemesi ve GIF'leri (oyuna paketlemez). Kareler olduğu gibidir: yapıştırma, kaydırma, düzeltme yok.

demirci_darbe_olum_onizleme.png: seçilen kareler çizildiği boyda, 147 px ekran boyunda ve siluet; altta kullanılamaz kareler.
demirci_darbe_olum_aday.gif ve 4 kat yavaşı: 1 kaynak pikseli = 1 GIF pikseli (oyundaki boyun 2 katı). Darbede savrulma oyunun sayılarıyla (player.gd: 0,25 sn, hız 150/-150;
player_movement.gd: yerçekimi, havada yavaşlama 700, darbede 0,3 katı). VARSAYIM: ölüm yerinde gösterilir; oyunda şimdi ölünce de aynı savrulma var.
Çalıştır (anim klasöründe):  python tools/demirci_darbe_video_onizleme.py
"""
import json, os
from PIL import Image, ImageDraw, ImageFont
from demirci_resim_kare import A
Z = (150, 151, 156); ZG = (214, 216, 221); D = f"{A}/demirci_darbe_video_kare"; KOK = (312, 542); K = lambda n: Image.open(f"{D}/{n:03d}.png").convert("RGBA"); F = lambda n, b="": ImageFont.truetype(f"arial{b}.ttf", n)
DARBE = [(6, 30, "darbe"), (7, 70, "EN UÇ"), (9, 50, "geri savrulma"), (10, 50, "ayak iniyor"), (12, 50, "tutunma")]
OLUM = [(43, 90, "AĞIR DARBE"), (46, 50, "kılıç yerde"), (48, 50, "dizler çözülür"), (50, 50, "çöküş"), (51, 60, "diz üstü"), (56, 150, "diz üstü bekler"), (64, 50, "devrilme başı"), (66, 50, "devrilme"), (68, 50, "sırt yerde"), (70, 60, "baş yerde"), (96, 640, "HAREKETSİZ")]
OLUM_KISA = [(43, 70), (46, 40), (50, 40), (51, 60), (64, 40), (66, 40), (68, 40), (70, 40), (96, 230)]
DONUS = [(24, "alçak duruş"), (28, "kılıç öne"), (30, "duruş"), (32, "duruş")]
KOTU = [(3, "saldıran kılıç izi"), (4, "kılıç izi"), (5, "bulanık"), (25, "kılıç eğik"), (26, "bulanık"), (27, "eller bulanık"), (29, "kılıç eğik"), (39, "kılıç izi"), (40, "iz artığı"), (41, "kabza silik"), (49, "eller silik"), (65, "yüz silik"), (67, "yüz silik"), (69, "bulanık")]


def siluet(o): s = Image.new("RGBA", o.size, (22, 22, 24, 255)); s.putalpha(o.getchannel("A")); return s


def png():
    w, h1, h2, kh = 430, 300, 160, 170; B = [("DARBE: 250 ms (koddaki sersemleme süresi)", DARBE), ("ÖLÜM 1: ağır darbe, çöküş", OLUM[:6]), ("ÖLÜM 2: devrilme, yerde", OLUM[6:]), ("DURUŞA DÖNÜŞ: kullanılabilir, oyunda gerekmiyor (kılıç elde biter)", [(n, 0, t) for n, t in DONUS])]
    p = Image.new("RGB", (w * 6, len(B) * (h1 + h2 + 66) + 2 * kh + 40), Z); d = ImageDraw.Draw(p); Y = 0
    for ad, L in B:
        d.rectangle([0, Y, w * 6, Y + 32], fill=(52, 54, 60)); d.text((10, Y + 4), ad, font=F(21, "bd"), fill="white"); Y += 36
        for i, (n, ms, t) in enumerate(L):
            o = K(n); o = o.crop(o.getbbox()); s = o.resize((o.width // 2, o.height // 2), 0); X = i * w; d.text((X + 8, Y + 4), f"kare {n}" + (f", {ms} ms" if ms else "") + f": {t}", font=F(18), fill=(20, 20, 20))
            p.paste(o, (X + (w - o.width) // 2, Y + h1 + 20 - o.height), o); p.paste(s, (X + 108 - s.width // 2, Y + h1 + h2 + 20 - s.height), s); q = siluet(s); p.paste(q, (X + 322 - s.width // 2, Y + h1 + h2 + 20 - s.height), q)
        Y += h1 + h2 + 30
    d.rectangle([0, Y, w * 6, Y + 32], fill=(130, 30, 30)); d.text((10, Y + 4), "KULLANILAMAZ KARELER (147 px ekran boyunda)", font=F(21, "bd"), fill="white"); Y += 36; c = w * 6 // 7
    for i, (n, t) in enumerate(KOTU):
        o = K(n); o = o.crop(o.getbbox()); s = o.resize((o.width // 2, o.height // 2), 0); X, y = i % 7 * c, Y + i // 7 * kh; d.text((X + 8, y + 2), f"{n}: {t}", font=F(17), fill=(120, 0, 0)); p.paste(s, (X + (c - s.width) // 2, y + kh - 4 - s.height), s)
    p.crop((0, 0, p.width, Y + 2 * kh + 4)).save(f"{A}/demirci_darbe_olum_onizleme.png")


def bekleme():
    D = f"{A}/demirci_idle_katman"; j = json.load(open(f"{D}/klip.json")); o = None
    for t in j["sira"]: q = Image.open(f"{D}/{t}/00.png").convert("RGBA"); o = o or Image.new("RGBA", q.size); o.alpha_composite(q)
    return o, j["ayak"]


def gif():
    b = bekleme(); R = []; X, Y, W, H, dt = 470, 440, 720, 480, .02; top = 0
    def ekle(o, a, x, h, y): z = Image.new("RGB", (W, H), ZG); d = ImageDraw.Draw(z); d.line([(0, Y + 1), (W, Y + 1)], fill=(150, 152, 158), width=2); z.paste(o, (round(X + x * 8 - a[0]), round(Y - h * 8 - a[1])), o); d.text((10, 8), y, font=F(22), fill=(30, 30, 34)); R.append(z)
    def dur(ms, x=0): [ekle(*b, x, 0, "bekleme") for _ in range(ms // 20)]
    dur(400); t = x = h = 0; vx, vy = -150, 150; G = 2 * 48 / .36 ** 2
    while t < .25 or h > 0:                                     # darbe: oyunun savrulması; 250 ms'den sonra yere inene dek son kare
        q, n = t * 1000, 0
        while n < len(DARBE) - 1 and q >= DARBE[n][1]: q -= DARBE[n][1]; n += 1
        ekle(K(DARBE[n][0]), KOK, x, h, "DARBE" if t < .25 else "DARBE (yere iniş)"); x += vx * dt; h = max(0, h + vy * dt); vy -= G * (1 if vy > 0 else 1.6) * dt; vx = min(0, vx + 700 * (.3 if t < .25 else 1) * dt); t += dt
    dur(500, x)
    for L, y in ((OLUM_KISA, "ÖLÜM: koddaki 0,6 sn"), ([a[:2] for a in OLUM], "ÖLÜM: önerilen 1,3 sn")):
        dur(400); g = 0
        for n, ms in L: [ekle(K(n), KOK, 0, 0, y) for _ in range((g + ms) // 20 - g // 20)]; g += ms
    dur(400); s = Image.new("RGB", (W * 4, H * 4)); [s.paste(R[i * len(R) // 16], (i % 4 * W, i // 4 * H)) for i in range(16)]; p = s.quantize(255, dither=0); Q = [z.quantize(palette=p, dither=0) for z in R]
    for ad, ms in (("aday", 20), ("aday_yavas", 80)): Q[0].save(f"{A}/demirci_darbe_olum_{ad}.gif", save_all=True, append_images=Q[1:], duration=ms, loop=0, disposal=1); print(ad, len(Q) * ms, "ms", os.path.getsize(f"{A}/demirci_darbe_olum_{ad}.gif") // 1024, "KB")
    s.save(os.path.join(os.environ.get("TEMP", "."), "darbe_gif.png")); print("savrulma", round(x, 1), "birim, havada", round(t, 2), "sn")


if __name__ == "__main__": png(); gif()
