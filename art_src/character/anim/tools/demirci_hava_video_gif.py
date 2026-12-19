"""Katmanlardan birleştirilmiş hava vuruşları, oyunun zıplama fiziğiyle: demirci_hava_video_aday.gif ve 4 kat yavaşı. İsabet noktalarını da yazar. OYUNA PAKETLENMEZ.

Fizik scripts/player/player_movement.gd'nin sayılarıyla: yükseklik 48, tepeye 0,36 sn, inişte yerçekimi 1,6 kat. VARSAYIM (kodda yok): aşağı vuruşta asılı kalırken hız 0, düşüş 500 birim/sn.
Boy: 1 kaynak pikseli = 1 GIF pikseli, yani oyundaki ekran boyunun 2 katı. Çalıştır (anim klasöründe):  python tools/demirci_hava_video_gif.py
"""
import json, math, os
from PIL import Image, ImageDraw, ImageFont
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); Z = (214, 216, 221); ADIM = 20; HIZ, G = 2 * 48 / .36, 2 * 48 / .36 ** 2; TUS = 240; DALIS = 500
K = {}
def klip(ad):
    if ad not in K:
        D = f"{A}/demirci_{ad}_katman".replace("_v1_katman", "_katman_v1"); j = json.load(open(f"{D}/klip.json")); R = []
        for i in range(max(j["dizi"]) + 1):
            o = None
            for t in j["sira"]:
                q = Image.open(f"{D}/{t}/{i:02d}.png").convert("RGBA"); o = o or Image.new("RGBA", q.size); o.alpha_composite(q)
            R.append(o)
        K[ad] = (R, j["dizi"], j["ms"], j["ayak"])
    return K[ad]


def an(ad, t):
    R, d, ms, a = klip(ad); i = 0
    while i < len(ms) - 1 and t >= ms[i]: t -= ms[i]; i += 1
    return R[d[i]], a


def yuk(t): return HIZ * t - G * t * t / 2 if t < .36 else 48 - 1.6 * G * (t - .36) ** 2 / 2


def sahne():
    F = []; top = lambda ad: sum(klip(ad)[2]); inis = 360 + 1000 * math.sqrt(2 * 48 / (1.6 * G)); v = top("air_attack"); t = 0
    ekle = lambda ad, ta, h, y: F.append((*an(ad, ta), h, y))
    for q in range(0, 300, ADIM): ekle("idle", q, 0, "bekleme")
    while t < inis:
        if t < TUS: ekle("jump_rise", t, yuk(t / 1000), "zıplama: yükseliş")
        elif t < TUS + v: ekle("air_attack", t - TUS, yuk(t / 1000), "HAVADA VURUŞ")
        else: ekle("jump_fall", t - TUS - v, yuk(t / 1000), "düşme")
        t += ADIM
    for q in range(0, top("jump_land"), ADIM): ekle("jump_land", q, 0, "iniş")
    for q in range(0, 400, ADIM): ekle("idle", q, 0, "bekleme")
    for q in range(0, TUS, ADIM): ekle("jump_rise", q, yuk(q / 1000), "zıplama: yükseliş")
    h0 = yuk(TUS / 1000); u = sum(klip("down_attack")[2][:3])
    for q in range(0, u, ADIM): ekle("down_attack", q, h0, "AŞAĞI VURUŞ: kaldırış, asılı")
    q = 0
    while h0 - DALIS * q / 1000 > 0: ekle("down_attack", u + q, h0 - DALIS * q / 1000, "AŞAĞI VURUŞ: düşüş"); q += ADIM
    for q in range(0, top("down_land"), ADIM): ekle("down_land", q, 0, "YERE ÇARPIŞ" if q < klip("down_land")[2][0] else "çömelik")
    for q in range(0, 300, ADIM): ekle("idle", q, 0, "bekleme")
    return F


def noktalar():
    for ad, i in (("air_attack", 2), ("air_attack", 3), ("down_attack", 3), ("down_land", 0)):
        D = f"{A}/demirci_{ad}_katman"; a = json.load(open(f"{D}/klip.json"))["ayak"]; pk = lambda t: [(x, y) for im in [Image.open(f"{D}/{t}/{i:02d}.png")] for p in [im.load()] for y in range(im.height) for x in range(im.width) if p[x, y][3]]
        n, k = pk("namlu"), pk("kilic"); ko = (sum(x for x, _ in n) / len(n), sum(y for _, y in n) / len(n)); uz = max(n, key=lambda q: min(math.dist(q, w) for w in k[::7])); s = min(n, key=lambda q: math.dist(q, uz) * -1); f = lambda q: (q[0] - a[0], q[1] - a[1])
        print(ad, "kare", i, "uç", f(uz), "siper (namlu dibi)", f(s), "namlu boyu %.0f" % math.dist(uz, s), "kutu", f((min(x for x, _ in n), min(y for _, y in n))), f((max(x for x, _ in n), max(y for _, y in n))))


if __name__ == "__main__":
    F = sahne(); W, H, X, Y = 640, 800, 250, 780; f = ImageFont.truetype("arial.ttf", 22); R = []
    for o, a, h, y in F:
        z = Image.new("RGB", (W, H), Z); d = ImageDraw.Draw(z); d.line([(0, Y + 1), (W, Y + 1)], fill=(150, 152, 158), width=2); p = (round(X - a[0]), round(Y - a[1] - h * 8)); z.paste(o, p, o); d.text((10, 8), y, font=f, fill=(30, 30, 34)); R.append(z)
    b = Image.new("RGB", (W * 6, H * 5)); s = [R[i * len(R) // 30] for i in range(30)]
    for i, z in enumerate(s): b.paste(z, (i % 6 * W, i // 6 * H))
    b.save(os.path.join(os.environ.get("TEMP", "."), "hava_gif_sayfa.png")); q = b.quantize(255, dither=0); Q = [z.quantize(palette=q, dither=0) for z in R]
    for ad, ms in (("aday", ADIM), ("aday_yavas", ADIM * 4)): Q[0].save(f"{A}/demirci_hava_video_{ad}.gif", save_all=True, append_images=Q[1:], duration=ms, loop=0, disposal=1); print(ad, len(Q), "kare", len(Q) * ms, "ms", os.path.getsize(f"{A}/demirci_hava_video_{ad}.gif") // 1024, "KB")
    noktalar()
