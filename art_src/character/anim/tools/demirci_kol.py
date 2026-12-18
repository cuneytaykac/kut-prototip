"""Koşan demircinin eklemli kolları: duruşun kol katmanı omuz ve dirsekten döndürülür, gevşek el ayrıca çizilir.

Kaynak önce 4 kat (2 x Scale2x) büyütülür, sonra tam pikselle örneklenir: yarı saydam piksel ve yeni renk çıkmaz.
Açılar derece, aşağı sarkan kol 0, öne doğru artı. demirci_run_katman.py kullanır.
"""
import math, os
from PIL import Image, ImageDraw
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "player_demirci", "katman")
OMUZ, DIRSEK, BOY, ON_BOY = (48, 84), (41, 131), 1.13, .94   # duruştaki eklemler; üst kolun ve ön kolun boy çarpanı
OUT = (18, 14, 13, 255); N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))
TEN = [(148, 89, 63), (180, 107, 78), (200, 125, 95), (212, 132, 91), (248, 171, 124)]; SARGI = [(54, 34, 29), (71, 32, 31), (82, 47, 40), (103, 60, 49), (118, 72, 55)]


def scale2x(im):
    w, h = im.size; p = im.load(); o = Image.new("RGBA", (w * 2, h * 2)); z = o.load(); g = lambda x, y: p[min(w - 1, max(0, x)), min(h - 1, max(0, y))]
    for y in range(h):
        for x in range(w):
            e, a, b, c, d = g(x, y), g(x, y - 1), g(x + 1, y), g(x - 1, y), g(x, y + 1)
            z[2 * x, 2 * y] = a if c == a and c != d and a != b else e; z[2 * x + 1, 2 * y] = b if a == b and a != c and b != d else e
            z[2 * x, 2 * y + 1] = c if d == c and d != b and c != a else e; z[2 * x + 1, 2 * y + 1] = d if b == d and b != a and d != c else e
    return o


def parcalar():
    """(üst kol, ön kol + el): ikisi de duruş koordinatında, 4 kat."""
    s = Image.open(f"{K}/kol.png").convert("RGBA"); u = Image.new("RGBA", s.size); f = Image.new("RGBA", s.size)
    u.paste(s.crop((0, 0, 111, 127)), (0, 0)); f.paste(s.crop((31, 127, 111, 176)), (31, 127))
    f = scale2x(scale2x(f)); d = ImageDraw.Draw(f); P = lambda *v: [(x * 4, y * 4) for x, y in v]
    # gevşek el: deri sargılı elin sırtı, içe kıvrılmış üç parmak, önde başparmak
    d.polygon(P((32, 172), (49, 172), (51, 178), (51, 184), (46, 188), (35, 188), (31, 182)), fill=SARGI[2])
    d.polygon(P((42, 173), (49, 173), (50, 183), (44, 186)), fill=SARGI[3]); d.polygon(P((33, 173), (37, 173), (36, 185), (32, 181)), fill=SARGI[1])
    d.polygon(P((34, 185), (49, 184), (52, 188), (50, 194), (43, 196), (36, 194), (33, 189)), fill=TEN[2])
    d.polygon(P((44, 185), (50, 185), (51, 189), (45, 191)), fill=TEN[4]); d.polygon(P((35, 190), (42, 192), (41, 195), (36, 193)), fill=TEN[1])
    for x in (39.5, 45): d.line(P((x, 188), (x - .5, 195)), fill=TEN[0], width=4)
    d.line(P((33, 186), (50, 185)), fill=OUT[:3], width=4)
    d.polygon(P((49, 176), (53, 179), (55, 185), (52, 187), (49, 183)), fill=TEN[3]); d.line(P((49, 177), (50, 184)), fill=OUT[:3], width=4)
    return scale2x(scale2x(u)), f


def dondur(src, boy, eksen, yer, aci, uzun=BOY, ince=None):
    """src'yi (4 kat) 'eksen' noktası 'yer'e gelecek biçimde döndürür; ince(v): eksenden v uzakta kalınlık çarpanı."""
    o = Image.new("RGBA", boy); p, z = src.load(), o.load(); t = math.radians(aci); c, s = math.cos(t), math.sin(t); W, H = src.size
    for y in range(max(0, int(yer[1] - 100)), min(boy[1], int(yer[1] + 100))):
        for x in range(max(0, int(yer[0] - 100)), min(boy[0], int(yer[0] + 100))):
            dx, dy = x - yer[0], y - yer[1]; v = (dx * s + dy * c) / uzun; u = (dx * c - dy * s) / (ince(v) if ince else uzun)
            a, b = int((eksen[0] + .5 + u) * 4), int((eksen[1] + .5 + v) * 4)
            if 0 <= a < W and 0 <= b < H and p[a, b][3]: z[x, y] = p[a, b]
    return o


def temizle(im):
    """Dikenleri siler, çentikleri kapatır, dış kenarı iki piksel koyu hatla çizer."""
    p = im.load(); D = {(x, y): p[x, y] for y in range(im.height) for x in range(im.width) if p[x, y][3]}; N8 = [(a, b) for a in (-1, 0, 1) for b in (-1, 0, 1) if a or b]
    say = lambda n: sum((n[0] + a, n[1] + b) in D for a, b in N8)
    D = {n: c for n, c in D.items() if say(n) >= 4}
    for n in {(x + a, y + b) for x, y in D for a, b in N4} - D.keys():
        if say(n) >= 6: D[n] = OUT
    k1 = {n for n in D if any((n[0] + a, n[1] + b) not in D for a, b in N4)}; k2 = {n for n in D if n not in k1 and any((n[0] + a, n[1] + b) in k1 for a, b in N4)}
    for n in D:                                                  # tek kalmış koyu nokta: komşusunun rengi
        if n not in k1 and n not in k2 and sum(D[n][:3]) < 90:
            v = [D[(n[0] + a, n[1] + b)] for a, b in N8 if (n[0] + a, n[1] + b) in D]; a_ = [c for c in v if sum(c[:3]) >= 90]
            if len(a_) >= 7: D[n] = max(a_, key=a_.count)
    for n in k1: D[n] = OUT
    for n in k2:
        if sum(D[n][:3]) < 330: D[n] = OUT
    o = Image.new("RGBA", im.size); z = o.load()
    for n, c in D.items():
        if 0 <= n[0] < im.width and 0 <= n[1] < im.height: z[n] = c
    return o


U4, F4 = parcalar(); PAL = sorted({c[:3] for _, c in Image.open(f"{K}/kol.png").convert("RGBA").getcolors(99999) if c[3]} | set(TEN) | set(SARGI))


def eklem(omuz, ust, on):
    """Dirseğin ve elin yeri."""
    L = math.hypot(DIRSEK[0] - OMUZ[0], DIRSEK[1] - OMUZ[1]) * BOY; a, b = math.radians(ust), math.radians(on)
    d = (omuz[0] + L * math.sin(a), omuz[1] + L * math.cos(a)); return d, (d[0] + 56 * ON_BOY * math.sin(b), d[1] + 56 * ON_BOY * math.cos(b))


def ciz(boy, omuz, ust, on, uzak=False):
    """omuz: yer; ust, on: üst kolun ve ön kolun dikeyle açısı."""
    d, _ = eklem(omuz, ust, on); egik = math.degrees(math.atan2(DIRSEK[0] - OMUZ[0], DIRSEK[1] - OMUZ[1]))
    f = dondur(F4, boy, DIRSEK, d, on, ON_BOY, lambda v: 1.1 - .24 * max(0, min(1, v / 40)) + (.1 if v > 44 else 0)); disk = Image.new("RGBA", boy); z = disk.load(); r = 10.5
    for y in range(int(d[1] - r), int(d[1] + r) + 1):
        for x in range(int(d[0] - r), int(d[0] + r) + 1):
            q = math.hypot(x - d[0], y - d[1])
            if q <= r: z[x, y] = TEN[4 if (x - d[0]) - (y - d[1]) > 3 else 3 if (x - d[0]) - (y - d[1]) > -7 else 2] + (255,)
    disk.alpha_composite(f); on_ = temizle(disk); u = temizle(dondur(U4, boy, OMUZ, omuz, ust - egik)); on_.alpha_composite(u)
    if uzak:
        p = on_.load()
        for y in range(boy[1]):
            for x in range(boy[0]):
                c = p[x, y]
                if c[3] and c != OUT: t = [v * .74 for v in c[:3]]; p[x, y] = min(PAL, key=lambda k: sum((k[i] - t[i]) ** 2 for i in range(3))) + (255,)
    return on_
