"""Demirci katman betiklerinin ortak parçaları: duruşun renk basamakları, çokgen, dolgu, saç bükme, kumaş dokusu."""
import math, os, sys
from PIL import Image, ImageDraw
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); K = os.path.join(A, "..", "player_demirci", "katman")
sys.path.insert(0, os.path.join(A, "..", "player_demirci"))
from durus import LINEN, WOOL, LEATHER, REDS, SHEATH, OUT
W, H = 320, 330; FOOT = (158, 320)
SIRA = ["uzak_kol", "kin", "cizme", "pantolon", "bas", "yuz", "gomlek", "onluk", "kilic", "kusak", "kor", "kol"]
Z = {t: i for i, t in enumerate(SIRA)}
BOOT = [(54, 34, 29), (71, 32, 31), (82, 47, 40), (103, 60, 49), (118, 72, 55), (148, 89, 64)]
SKIN = [(148, 89, 63), (180, 107, 78), (200, 125, 95), (212, 132, 91), (248, 141, 91), (248, 171, 124)]
BRACER = [(61, 22, 23), (71, 32, 31), (98, 43, 39), (103, 60, 49), (118, 72, 55)]
RAMP = {"gomlek": (LINEN, 120, 345), "pantolon": (WOOL, 84, 165), "cizme": (BOOT, 84, 215), "onluk": (LEATHER, 84, 232), "kusak": (REDS, 70, 270),
        "ten": (SKIN, 230, 560), "bilek": (BRACER, 70, 200)}

sm = lambda c: c[0] + c[1] + c[2]
kr = lambda c: (max(c[:3]) - min(c[:3])) / max(1, max(c[:3]))
N4 = ((1, 0), (-1, 0), (0, 1), (0, -1)); N8 = [(a, b) for a in (-1, 0, 1) for b in (-1, 0, 1) if a or b]
R2N = [(a, b) for a in range(-2, 3) for b in range(-2, 3) if a or b]


def poly(pts):
    m = Image.new("L", (W, H)); ImageDraw.Draw(m).polygon([tuple(p) for p in pts], fill=255, outline=255); p = m.load()
    b = m.getbbox(); return {(x, y) for y in range(b[1], b[3]) for x in range(b[0], b[2]) if p[x, y]}


def ton(t, s):
    r, lo, hi = RAMP[t]; return r[int(max(0, min(.999, (s - lo) / (hi - lo))) * len(r))] + (255,)


def yay(p, hedef, sinir):
    """hedef pikselleri, katmanın kendi renginden (koyu hat hariç) komşudan komşuya yayarak doldurur."""
    todo = {n for n in hedef if n not in p}; front = [n for n in p if p[n] != OUT]; 
    while todo and front and sinir:
        sinir -= 1; new = {}
        for (x, y) in front:
            for a, b in N4:
                n = (x + a, y + b)
                if n in todo and n not in new: new[n] = p[(x, y)]
        p.update(new); todo -= set(new); front = list(new)


def arada(p, kapali):
    """Kapalı piksellerden, aynı satırda ya da sütunda iki yanında bu katman olanlar."""
    o = set(); rows, cols = {}, {}
    for x, y in p: rows.setdefault(y, []).append(x); cols.setdefault(x, []).append(y)
    for x, y in kapali:
        r = rows.get(y); c = cols.get(x)
        if (r and min(r) < x < max(r)) or (c and min(c) < y < max(c)): o.add((x, y))
    return o


def sac(im, dx, dy):
    """Duruşun saçını tam piksel büker: yüz ve alın bağının önü yerinde kalır, tepe ve ense uçları oynar."""
    o = Image.new("RGBA", im.size); p, z = im.load(), o.load()
    for y in range(im.height):
        for x in range(im.width):
            ax = round(dx * max(0, 23 - y) / 20) if y < 23 else 0
            ay = round(dy * max(0, 46 - x) / 22) if y > 18 else 0
            if y > 23 and x < 46: ax = round(dx * .5 * (46 - x) / 22)
            a, b = x - ax, y - ay
            if 0 <= a < im.width and 0 <= b < im.height and p[a, b][3]: z[x, y] = p[a, b]
    for y in range(1, im.height - 1):                         # bükülünce açılan tek piksellik aralıklar
        for x in range(1, im.width - 1):
            if not z[x, y][3] and p[x, y][3] and sum(z[x + a, y + b][3] > 0 for a, b in N4) >= 3: z[x, y] = p[x, y]
    return o


def doku(t, x, y):
    """Kumaşın duruştaki gibi benekli görünmesi için parlaklık oynaması; kaba ve ince iki ızgara."""
    f = lambda g, k: ((int(x // g) * 73856093 ^ int(y // g) * 19349663 ^ k) >> 3) % 101 / 50 - 1
    return (f(5, 7) * .6 + f(2.5, 91) * .4) * {"gomlek": 34, "onluk": 26, "kol": 30, "pantolon": 12}.get(t, 0)
