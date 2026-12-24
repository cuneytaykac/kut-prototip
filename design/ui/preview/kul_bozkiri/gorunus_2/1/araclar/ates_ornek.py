"""Ateş Damgası'nın hilali bu görünüşte: oyundaki flame_crescent.gdshader hesabı, solda bugünkü, sağda dışında koyu köz hattı olan öneri. python -B ates_ornek.py <png>"""
import math, sys
from PIL import Image, ImageChops, ImageFilter
CIK = sys.argv[1]; sys.argv = ["canli.py"]
import canli, sahne as sh, cirak as ck
from kur import IZ, cirak_kat
from renk import lab
K, W, H = sh.K, sh.W, sh.H; F = math.floor; fr = lambda v: v - F(v); mix = lambda a, b, t: a + (b - a) * t
RENK = [(.8, (255, 242, 168)), (.52, (255, 196, 66)), (.31, (255, 122, 23)), (.15, (212, 56, 13)), (.03, (110, 18, 13))]
def ss(a, b, v): t = max(0, min(1, (v - a) / (b - a))); return t * t * (3 - 2 * t)
def noise(x, y, sd):
    def h(a, b): a, b = fr(a * .1031 + sd * .013), fr(b * .1137 + sd * .013); d = a * (b + 33.33) + b * (a + 33.33); a += d; b += d; return fr((a + b) * a * 7.13)
    i, j = F(x), F(y); u, v = x - i, y - j; u = u * u * (3 - 2 * u); v = v * v * (3 - 2 * v); return mix(mix(h(i, j), h(i + 1, j), u), mix(h(i, j + 1), h(i + 1, j + 1), u), v)
def egri(P, n=420):
    o = []
    for s in range(n + 1):
        a = s / n * (len(P) - 1); i = min(int(a), len(P) - 2); f = a - i; q = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]
        o.append(tuple(.5 * (2 * q[1][k] + (q[2][k] - q[0][k]) * f + (2 * q[0][k] - 5 * q[1][k] + 4 * q[2][k] - q[3][k]) * f * f + (3 * q[1][k] - q[0][k] - 3 * q[2][k] + q[3][k]) * f ** 3) for k in (0, 1)))
    return o
def hilal(on, age=.16, clock=.06, seed=11):
    """512x400 kare; oyuncunun ayağı (220, 330)"""
    P = egri([(IZ[0][0][i] * .5, IZ[0][0][i + 1] * .5) for i in range(0, len(IZ[0][0]), 2)]); Q = egri([(IZ[0][1][i] * .5, IZ[0][1][i + 1] * .5) for i in range(0, len(IZ[0][1]), 2)]); L = [0]
    for a, b in zip(P, P[1:]): L.append(L[-1] + math.dist(a, b) / 4)
    yol = L[-1]; ic = 9 * (.45 if on else 1); lick = 15 * (.30 if on else 1); tone = 1 if on else .8; im = Image.new("RGBA", (512, 400)); p = im.load(); G = [(P[i], L[i], (P[i][0] - Q[i][0], P[i][1] - Q[i][1])) for i in range(0, len(P), 3)]
    for y in range(400):
        for x in range(512):
            X, Y = x - 220, y - 330; e, l, n = min(G, key=lambda g: (g[0][0] - X) ** 2 + (g[0][1] - Y) ** 2); d = math.dist(e, (X, Y)) / 4
            if d > 20: continue
            v = d if (X - e[0]) * n[0] + (Y - e[1]) * n[1] > 0 else -d; pay = l / yol
            if (pay < .001 or pay > .999) and d > 1.2: continue
            full = mix(.3, 1, pay ** .7) * (1 - .8 * ss(.72, 1, pay + max(v, 0) / yol * .9)); al = l + max(v, 0) * 1.1; torn = noise(al * .16 + clock * 16, v * .12, seed) * .6 + noise(al * .42 + clock * 26, v * .3, seed) * .4
            if v > 0: heat = 1.05 - v / (lick * full * (.35 + 1.1 * noise(al * .21 + clock * 10, clock * 5, seed))) + (torn - .5) * .7
            else: dp = -v / (ic * full); heat = 1.1 - dp * .95 + (torn - .5) * (.25 + .9 * dp)
            heat -= ss(0, 1, age) * (1.25 - .55 * pay) + (1 - torn) * age * .9
            if heat > .03: heat = heat * tone + ((x + y) % 2 - .5) * .05
            for esik, r in RENK:
                if heat > esik: p[x, y] = r + (255,); break
    return im
def koz_hatti(a):
    """Bütün alevin dışında ince köz hattı: 1 piksel bordo, 1-2 piksel çok koyu. Kalınlığı alevle oynar, dillerin ucunda incelir; alevin içine girmez"""
    o = Image.new("RGBA", a.size); g = a.filter(ImageFilter.BoxBlur(4)); kal = Image.new("L", a.size); kal.putdata([255 if v > 70 + 60 * noise(k % a.width / 7, k // a.width / 7, 5) else 0 for k, v in enumerate(g.get_flattened_data())])
    o.paste((40, 9, 20, 255), (0, 0), ImageChops.multiply(a.filter(ImageFilter.MaxFilter(7)), kal)); o.paste((58, 12, 22, 255), (0, 0), a.filter(ImageFilter.MaxFilter(5))); o.paste((96, 18, 24, 255), (0, 0), a.filter(ImageFilter.MaxFilter(3))); return o
canli.CANLI = False; s = canli.b_ova(); bos = s.kur(1.6, False).convert("RGBA"); f = ck.cirak("attack_1", 3, False, None, cirak_kat); o = Image.new("RGB", (1920, 1360), (28, 22, 26)); fark = {}
for sat, (kx, ky, ad, yas) in enumerate(((330, 250, "gök", .12), (520, 420, "gök-ova, sönerken", .52))):
    ar, on = hilal(False, yas), hilal(True, min(1, yas / .42), seed=27); a = ImageChops.lighter(ar.getchannel("A"), on.getchannel("A")); ic = a.filter(ImageFilter.MinFilter(5)); kutu = (16, 30, 496, 370)
    for sut in (0, 1):
        t = Image.new("RGBA", (512, 400))
        if sut: t.alpha_composite(koz_hatti(a))
        t.alpha_composite(ar); t.alpha_composite(f[0], (round(220 - f[1][0]), round(330 - f[1][1]))); t.alpha_composite(on); z = bos.crop((kx, ky, kx + 480, ky + 340)); q = z.copy(); q.alpha_composite(t.crop(kutu))
        m = ImageChops.subtract(a.filter(ImageFilter.MaxFilter(5)), ic).crop(kutu); A, B = q.get_flattened_data(), z.get_flattened_data(); kn = [i for i, v in enumerate(m.get_flattened_data()) if v][::5]; fark[ad, sut] = sum(math.dist(lab(*A[i][:3]), lab(*B[i][:3])) for i in kn) / len(kn)
        o.paste(q.convert("RGB").resize((952, 674), 0), (sut * 968, sat * 686))
o.save(CIK); print({f"{a} {'öneri' if b else 'bugün'}": round(v, 1) for (a, b), v in fark.items()})
