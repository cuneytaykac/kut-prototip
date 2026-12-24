"""Kuru dere yatağının üst kenarı: kurumuş çamur plakaları. python -B dere.py → oyunun kopyasındaki ground_cracked.png
Toprağın kendisi ground_top'tan gelir; ot satırı çamura döner, çatlaklar öbekli, dallı ve incelerek biter."""
import os, random
from PIL import Image
D = os.environ.get("KUT_OYUN", "C:/Users/User/AppData/Local/Temp/kut_ses/gorunus_1") + "/assets/scenery/steppe_dusk/"
KOYU, IC, KENAR = (40, 26, 30), (58, 38, 34), (176, 128, 90)
ISIK, KABUK, KABUK2, GOVDE = (246, 214, 164), (190, 146, 106), (164, 118, 84), (138, 97, 70)


def ciz():
    im = Image.open(D + "ground_top.png").convert("RGBA"); p = im.load(); W, H = im.size; r = random.Random(41)
    # plakalar: eni eşit değil; geniş plakanın yanında küçük kırıklar öbeklenir. Son plaka başa bağlanır
    kes, x = [], 0
    while x < W - 40:
        kes.append(x); x += r.choice((r.randint(14, 30), r.randint(48, 84), r.randint(96, 168)))
    ust = [0] * W
    for i, a in enumerate(kes):
        b = kes[i + 1] if i + 1 < len(kes) else W; n = b - a; kabar = r.choice((0, 1, 1, 2)) if n > 40 else r.choice((1, 2, 3))
        for x in range(a, b):                       # kuruyan plakanın iki ucu kalkar
            u = min(x - a, b - 1 - x) / max(1, n / 2); ust[x] = 3 + kabar - round(kabar * (1 - u) ** 2) + (1 if n < 40 else 0)
    for x in range(W):
        u = ust[x]
        for y in range(0, 18):
            if y < u: p[x, y] = (0, 0, 0, 0); continue
            d = y - u; g = p[x, y] if p[x, y][3] else GOVDE
            sari = g[0] - g[2] > 62 or max(g[:3]) > 200 or max(g[:3]) < 60 or g[2] > g[0] - 24
            if d == 0: q = ISIK
            elif d == 1: q = KABUK
            elif d < 5 + (x * 7 // 23 + x // 41) % 3: q = KABUK2 if (x // 9 + y) % 5 else KABUK
            elif sari: q = GOVDE if (x // 13 + y // 3) % 4 else (113, 77, 55)
            else: q = g[:3]
            p[x, y] = (*q, 255)
    def catlak(x, y, boy, en, yon, dal):
        fx = float(x)
        for k in range(boy):
            if k % r.randint(3, 6) == 0: yon = max(-.8, min(.8, yon + r.uniform(-.7, .7)))
            fx += yon; e = max(1, round(en * (1 - k / boy) ** 1.4))
            for j in range(e):
                q = (int(fx) - e // 2 + j) % W
                if y + k < H and p[q, y + k][3]: p[q, y + k] = (*(KOYU if e > 1 or k < boy * .7 else IC), 255)
            q = (int(fx) + (e + 1) // 2 + (0 if e % 2 else 0)) % W
            if 2 < k < boy * .55 and y + k < H and p[q, y + k][3] and k % 7 < 5: p[q, y + k] = (*KENAR, 255)     # ışık alan iç kenar
            if dal and k == dal: catlak(int(fx), y + k, r.randint(7, 15), 1, r.choice((-1, 1)) * r.uniform(.7, 1.2), 0)
    for i, a in enumerate(kes):
        n = min(((kes[i + 1] if i + 1 < len(kes) else W) - a), a - kes[i - 1] if i else 60); boy = r.randint(26, 46) if n > 44 else r.randint(9, 20)
        catlak(a, ust[a], boy, 5 if n > 44 else 3, r.uniform(-.4, .4), r.randint(7, 16) if boy > 24 and r.random() < .6 else 0)
    im.save(D + "ground_cracked.png", optimize=True); return im


if __name__ == "__main__":
    im = ciz(); o = Image.new("RGB", (1440, 280), (217, 165, 78))
    for k in range(2): q = im.crop((k * 720, 0, k * 720 + 720, 64)).resize((1440, 128), 0); o.paste(q, (0, 6 + k * 136), q)
    o.save("C:/Users/User/AppData/Local/Temp/claude/s/359103352833/scratchpad/bak/yakin.png")
