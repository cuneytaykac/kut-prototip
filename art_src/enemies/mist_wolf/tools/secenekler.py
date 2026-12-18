"""Sis kurdu görünüş seçenekleri: concepts/secenekler.png. Yalnız karşılaştırma; oyuna paketlenmez.

Boy kodun kurdundan: gövde kutusu 26x14 birim (scenes/mist_wolf.tscn). Kurdun SIRT yüksekliği 14 birim = çizimde 112 px, ekranda 56 px; baş, kulak ve kuyruk taşabilir.
Çırak 294 px çizilir, ekranda 147 px. Yeşil zemin silinir, hücrenin orta rengi alınır, 40 + 12 (parlak) renge indirilir; başka düzeltme yok.
Çalıştır (proje kökünden):  python art_src/enemies/mist_wolf/tools/secenekler.py [olc]
"""
import os, sys
from multiprocessing import Pool
from PIL import Image, ImageDraw, ImageFilter, ImageFont
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "concepts"); KOK = os.path.join(K, "..", "..", "..", ".."); Z = (150, 151, 156); SIRT = 112
# görsel, harf, ad, fikir, sırtın ve ayağın kaynak görseldeki y'si (elle okunur)
S = [("a_sis_kurdu_v1.png", "A", "SİS KURDU", "Önü katı, arkası dağılan soğuk duman; aç bir yeraltı ruhu.", 470, 1765),
     ("b_demir_dag_kurdu_v1.png", "B", "DEMİR DAĞIN KURDU", "Postu cüruf plakası, çatlaklarında sönmekte olan kor.", 512, 1795),
     ("c_erlik_bekcisi_v1.png", "C", "ERLİK'İN BEKÇİSİ", "Kafatası yüzlü aç kurt; boynunda Erlik'in demir tasması.", 567, 1810)]
F = lambda n, b="": ImageFont.truetype(f"arial{b}.ttf", n)


def ac(ad):
    """Yeşil zemini saydam yapar (kapalı boşluklar dahil)."""
    im = Image.open(f"{K}/{ad}").convert("RGB"); r, g, b = im.split(); z = im.getpixel((8, 8)); p = im.load(); m = Image.new("L", im.size); q = m.load()
    for y in range(im.height):
        for x in range(im.width):
            c = p[x, y]; q[x, y] = 0 if c[1] - max(c[0], c[2]) > 24 and max(abs(c[i] - z[i]) for i in range(3)) < 60 else 255
    m = m.filter(ImageFilter.MedianFilter(3)); im.putalpha(m); return im


def indir(im, s):
    """Kutu içi ortanca renk; s kaynak pikseli = 1 çizim pikseli."""
    x0, y0, x1, y1 = im.getbbox(); w, h = int((x1 - x0) / s) + 1, int((y1 - y0) / s) + 1; p = im.load(); o = Image.new("RGBA", (w, h)); q = o.load()
    for y in range(h):
        for x in range(w):
            v = [p[e, f] for f in range(int(y0 + y * s), min(y1, int(y0 + (y + 1) * s) + 1)) for e in range(int(x0 + x * s), min(x1, int(x0 + (x + 1) * s) + 1))]; d = sorted((c[:3] for c in v if c[3]), key=sum)
            if v and len(d) >= len(v) / 2: c = d[len(d) // 2]; q[x, y] = (c[0], min(c[1], max(c[0], c[2]) + 14), c[2], 255)     # kenara bulaşan yeşil kısılır
    grup = [[(x, y) for y in range(h) for x in range(w) if q[x, y][3] and (max(q[x, y][:3]) - min(q[x, y][:3]) > 95) == parlak] for parlak in (False, True)]
    for g, n in zip(grup, (40, 12)):                                  # az yer tutan parlak renkler (göz, kor) ayrı palette; yoksa griye karışır
        if not g: continue
        b = Image.new("RGB", (len(g), 1)); b.putdata([q[e][:3] for e in g]); b = b.quantize(n, dither=0).convert("RGB").load()
        for i, e in enumerate(g): q[e] = b[i, 0] + (255,)
    return o


def hazirla(t): im = ac(t[0]); return indir(im, (t[5] - t[4]) / SIRT) if t[5] else im.getbbox()


def siluet(o): s = Image.new("RGBA", o.size, (22, 22, 24, 255)); s.putalpha(o.getchannel("A")); return s


if __name__ == "__main__":
    with Pool(3) as po: R = po.map(hazirla, S)
    if sys.argv[1:] == ["olc"]: print(*R, sep="\n"); sys.exit()
    c = Image.open(f"{KOK}/art_src/character/anim/demirci_idle_katman/birlikte/00.png").convert("RGBA"); c = c.crop(c.getbbox()); w = 720; h1, h2, h3 = 330, 180, 180; KOYU = (34, 33, 42)
    p = Image.new("RGB", (w * 3, 560 + h1 + h2 * 2 + h3 + 170), Z); d = ImageDraw.Draw(p); y2 = lambda o: o.resize((o.width // 2, o.height // 2), 0)
    for i, (t, o) in enumerate(zip(S, R)):
        X = i * w; g = Image.open(f"{K}/{t[0]}").convert("RGB"); g = g.resize((w - 16, (w - 16) * g.height // g.width)); p.paste(g, (X + 8, 8)); Y = 560; print(t[1], "çizim", o.size, "ekranda", o.width // 2, o.height // 2)
        d.text((X + 10, Y), f"{t[1]}: {t[2]}", font=F(34, "bd"), fill=(15, 15, 18)); d.text((X + 10, Y + 42), t[3], font=F(22), fill=(15, 15, 18)); Y += 80
        for k, (f, e, hh, yazi) in enumerate(((lambda a: a, 1, h1, "Çizim boyu (çırak 294 px)"), (y2, 2, h2, "Oyundaki ekran boyu (çırak 147 px)"), (y2, 2, h2, "Koyu mağarada, ekran boyu"), (lambda a: siluet(y2(a)), 2, h3, "Siluet"))):
            if k == 2: d.rectangle([X, Y - 6, X + w, Y + hh + 6], fill=KOYU)
            d.text((X + 10, Y), yazi, font=F(17), fill=(170, 170, 178) if k == 2 else (60, 60, 66)); a, b = f(c), f(o); T = Y + hh - 8; d.line([(X + 10, T), (X + w - 10, T)], fill=(100, 102, 108), width=2); ax = X + 60 // e + (0 if e == 1 else 120); p.paste(a, (ax, T - a.height), a); b = b.transpose(0); p.paste(b, (ax + a.width + 60 // e, T - b.height), b); Y += hh + 20
        if i: d.line([(X, 0), (X, p.height)], fill=(90, 92, 98), width=2)
    p.save(f"{K}/secenekler.png"); print(p.size)
