# Sahneyi zamana bağlı kurar: python canli.py a|b kare <t> <çıktı.png>   ·   python canli.py a|b gif <klasör> <bas> <son>
# Her hareket T saniyede başa döner. Bulut ve gölgesi yavaş olduğu için döngünün son bölümünde kendi başına erir.
import json, math, os, random, sys
os.environ["KUT_NO"] = "1"
from functools import lru_cache
from PIL import Image, ImageChops, ImageDraw, ImageFilter
import sahne as sh
from sahne import K, W, H, S, bos, koy, res, oda, zemin
from kur import dusman, domuz, uyari, kare, gosterge, cirak_kat, T as TB
from boya import isikla, hx
from renk import kenar_isigi
import cirak as ck
A = os.path.dirname(os.path.abspath(__file__)) + "/"; T = 7.2; KOZ = json.load(open(A + "koz.json")); PI2 = 2 * math.pi; DUMAN = os.environ.get("KUT_DUMAN", ""); A_ = os.path.dirname(os.path.abspath(__file__)) + "/"
TAS = A_ + "../tas/"; DUGUM = {"1": 172, "2": 210, "3": 130}   # UI/UX'in çizimi: tuval 330x320, ayak (120,304)
BY = [0, 32, 8, 40, 2, 34, 10, 42, 48, 16, 56, 24, 50, 18, 58, 26, 12, 44, 4, 36, 14, 46, 6, 38, 60, 28, 52, 20, 62, 30, 54, 22, 3, 35, 11, 43, 1, 33, 9, 41, 51, 19, 59, 27, 49, 17, 57, 25, 15, 47, 7, 39, 13, 45, 5, 37, 63, 31, 55, 23, 61, 29, 53, 21]


@lru_cache(None)
def bayer(n):
    """n basamağa bölünecek maske için serpme deseni"""
    t = Image.new("L", (8, 8)); t.putdata([round((v + .5) / 64 * 255 / n) for v in BY]); o = Image.new("L", (W, H))
    for y in range(0, H, 8):
        for x in range(0, W, 8): o.paste(t, (x, y))
    return o


def basamakla(m, n=24):
    """Yumuşak maske, göğün geçişiyle aynı dilde: n ton ve ince serpme"""
    return ImageChops.add(m, bayer(n)).point(lambda v: int(v * n / 255) * 255 // n)


def yaz(im, renk, m):
    im.paste(Image.new("RGB", im.size, renk), (0, 0), m)


def dose(im, r, x, y):
    x = x % r.width - r.width
    while x < W: koy(im, r, x, y); x += r.width


@lru_cache(None)
def pullar(ad, n, olcek, tohum, w=480):
    """Dikişsiz yumuşak leke dokusu (gölge ve esinti maskesi)"""
    r = random.Random(tohum); h = 135; im = Image.new("L", (w, h))
    d = ImageDraw.Draw(im)
    for _ in range(n):
        x, y, a = r.randrange(w), r.randrange(-10, h + 10), r.uniform(.5, 1.3) * olcek; b = a * r.uniform(.16, .30)
        for q in (-w, 0, w): d.ellipse((x + q - a, y - b, x + q + a, y + b), fill=255)
    u = Image.new("L", (w * 3, h)); [u.paste(im, (w * i, 0)) for i in range(3)]; return u.filter(ImageFilter.GaussianBlur(olcek * .16)).crop((w, 0, 2 * w, h))


@lru_cache(None)
def dalga(tohum, w, n):
    """Otun üstünden geçen esinti: ön yüzü dik, arkası uzun, enine kopuk dalga cepheleri. Ovanın bandı (75..125. satır)"""
    r = random.Random(tohum); D = [(w * (i + r.uniform(-.2, .2)) / n, r.uniform(.3, .8), r.uniform(0, 6), r.uniform(0, 6)) for i in range(n)]; o = []
    for y in range(135):
        for x in range(w):
            v = 0
            for c, e, a, b in D:
                on = c - (y - 100) * e * .9 + 7 * math.sin(y * .23 + a) + 4 * math.sin(y * .61 + b); q = (on - x + w / 2) % w - w / 2; g = max(0, .55 + .45 * math.sin(y * .31 + b) + .25 * math.sin(y * .83 + a)); v = max(v, g * (max(0, 1 + q / 5) if q < 0 else math.exp(-q / (w * .055))))
            o.append(round(255 * min(1, v)))
    im = Image.new("L", (w, 135)); im.putdata(o); u = Image.new("L", (w * 3, 135)); [u.paste(im, (w * k, 0)) for k in range(3)]; return u.filter(ImageFilter.GaussianBlur(1.6)).crop((w, 0, 2 * w, 135))


@lru_cache(None)
def golge_leke(tohum, w, n):
    """Bulut gölgesi: yatık, geniş, ovanın bandında"""
    r = random.Random(tohum); im = Image.new("L", (w * 3, 135)); d = ImageDraw.Draw(im)
    for i in range(n):
        x, y = w * (i + r.uniform(-.2, .2)) / n, r.uniform(80, 116)
        for _ in range(4):
            a, b = r.uniform(.10, .20) * w, r.uniform(2.5, 5) * (y - 66) / 34; X, Y = x + r.uniform(-.10, .10) * w, y + r.uniform(-3, 3)
            for q in range(3): d.ellipse((X + q * w - a, Y - b, X + q * w + a, Y + b), fill=255)
    return im.filter(ImageFilter.GaussianBlur(3.2)).crop((w, 0, 2 * w, 135))


def akan(q, kay):
    """Dokuyu kay ekran pikseli sağa kaydırıp 480x135'e döşer"""
    w = q.width; o = Image.new("L", (480, 135)); a = kay / 4 % w - w; x0 = int(math.floor(a)); f = a - x0; q = q if f < .01 else Image.blend(q, ImageChops.offset(q, 1, 0), f)
    while x0 < 480: o.paste(q, (x0, 0)); x0 += w
    return o


@lru_cache(None)
def savruntu(tohum, w, h, n):
    """Yere yakın savrulan külün dikişsiz şeridi: uzun, yatık, ucu incelen teller"""
    r = random.Random(tohum); im = Image.new("L", (w * 3, h)); d = ImageDraw.Draw(im)
    for _ in range(n):
        x, y, L, a = r.randrange(w), h * (1 - r.random() ** 1.7) - 2, r.randrange(50, 210), r.randrange(70, 190); e = r.uniform(-.05, .02); N = max(2, L // 6)
        for q in (0, w, 2 * w):
            for i in range(N): u = i / N; d.line((x + q + L * u, y + L * u * e + 2.2 * math.sin(u * 5 + a), x + q + L * (u + 1 / N), y + L * (u + 1 / N) * e + 2.2 * math.sin((u + 1 / N) * 5 + a)), fill=round(a * math.sin(math.pi * (u + .5 / N)) ** 1.3), width=1 if a < 120 else 2)
    p = Image.new("L", im.size); d = ImageDraw.Draw(p)
    for _ in range(n // 2):
        x, y, L, b = r.randrange(w), h * (1 - r.random() ** 2 * .7), r.randrange(60, 170), r.uniform(3, 7)
        for q in (0, w, 2 * w): d.ellipse((x + q - L, y - b, x + q + L, y + b), fill=130)
    return ImageChops.add(im.filter(ImageFilter.GaussianBlur(.8)), p.filter(ImageFilter.GaussianBlur(4))).crop((w, 0, 2 * w, h))


@lru_cache(None)
def ruzgarli(ad, kok_boy=0):
    """Ot katmanının 4 eğik hâli: dip yerinde, uç sağa kayar"""
    g, b = res(S + ad + ".png"), res(S + ad + "_height.png").getchannel("R") if not kok_boy else None; o = []
    for s in range(4):
        im = Image.new("RGBA", g.size)
        for k in range(4):
            m = b.point([255 if (24 * k <= v if k == 3 else 24 * k <= v < 24 * k + 24) else 0 for v in range(256)]); q = Image.new("RGBA", g.size); q.paste(g, (0, 0), ImageChops.multiply(m, g.getchannel("A"))); d = round(s * k / 2); im.alpha_composite(q.crop((0, 0, g.width - d, g.height)), (d, 0))
        o.append(im)
    return o


@lru_cache(None)
def egik(ad):
    """Ön otun 9 eğik hâli: dip yerinde, uç k piksel sağda"""
    g = res(S + ad); u = g.getbbox()[1]; h = g.height - u; o = []
    for k in range(9):
        im = Image.new("RGBA", g.size)
        for y in range(u, g.height):
            d = round(k * 1.5 * (1 - (y - u) / h) ** 1.4); im.paste(ImageChops.offset(g.crop((0, y, g.width, y + 1)), d, 0), (0, y))
        o.append(im)
    return o


@lru_cache(maxsize=4)
def yarik_isigi(yol):
    """Dağın iki yakası arasındaki boşluk aşağı doğru güneş ışığıyla dolar: arkadaki bulut köşeli leke gibi görünmesin"""
    g = res(yol); a = g.getchannel("A").load(); o = Image.new("RGBA", g.size); p = o.load(); w, h = g.size; R = []
    for y in range(h):   # tepeden aşağı, yarık kapanana kadar
        d = [x for x in range(w) if a[x, y] > 200]; b = [x for x in range(d[0], d[-1]) if a[x, y] < 200] if d else []
        if b: R += [(x, y) for x in b]
        elif R and y - R[-1][1] > 3: break
    if not R: return o
    ust, alt = min(y for x, y in R), max(y for x, y in R)
    for x, y in R:
        u = (y - ust) / max(1, alt - ust); p[x, y] = (255, round(240 - 26 * u), round(196 - 50 * u), round(255 * max(0, min(1, (u - .40) / .30)) ** .8))
    return o


@lru_cache(maxsize=4)
def yatir(yol, ek=.64, dip=222):
    """Dağın dumanı ötekilerle aynı açıda yatar: rüzgâr tek"""
    r = res(yol); o = Image.new("RGBA", r.size)
    for j in range(r.height): o.paste(r.crop((0, j, r.width, j + 1)), (round(max(0, dip - j) * ek), j))
    return o


def akit(r, f, dx, dy):
    """Katmanın deseni kendi dış çizgisi içinde (dx, dy) yönünde akar: iki evre, biri sönerken öteki gelir"""
    q = r.convert("RGBa"); a, b = (Image.new("RGBa", r.size) for _ in "ab"); h = (f + .5) % 1
    for o, v in ((a, f), (b, h)): o.paste(q, (round((v - .5) * dx), round((v - .5) * dy)))
    return Image.blend(a, b, abs(2 * f - 1)).convert("RGBA")


DAG = os.path.dirname(os.path.abspath(__file__)) + "/../dag/"; DAG_AYAK = {}   # {no: (ayak x, ayak y)} verilmezse çizimin alt ortası
sh.AYAK["siper"] = [65, 100]


class Sahne:
    def __init__(s, ku, oda_ad, b, kayma=14.0):
        s.ku, s.b, s.kay = ku, b, kayma; s.oda = oda(oda_ad); s.dy = b[1] - 270 - b[0]; s.gx = (120 - ku[0] * .05) * K + 748; s.gy = (-32.5 + s.dy * .2) * K + 612; s.arka, s.on = [], []; s.fig = []; s.tut = []; s.taneler = s.tane()

    # ---- gök
    def bulutlar(s, t, tek=False):
        im = bos()
        for ad, y, izle, dik, hiz in (("ash_curtain", -21, .03, .03, 7), ("clouds", -5, .03, .03, 5), ("clouds_low", 77.5, .04, .2, 2)):
            dose(im, res(S + ad + ".png"), round((-s.ku[0] * izle + s.kay) * K + hiz * t), round((y + s.dy * dik) * K))
        return im

    def kabar(s, t):
        """Döngüye oturan bulut: dış çizgi yerinde ağır ağır kabarır, gövdenin içi rüzgârla sağa akar (iki evre, biri sönerken öteki gelir). Oyunda döngü yok, bulut düz kayar"""
        if not hasattr(s, "bl"):
            c = s.bulutlar(0); A = c.getchannel("A"); g = Image.new("RGB", (W, H), (226, 140, 84))
            for d in (40, -40, 26, -26, 14, -14): g.paste(ImageChops.offset(c, d, 0).convert("RGB"), (0, 0), ImageChops.offset(A, d, 0))
            g.paste(c.convert("RGB"), (0, 0), A); k = A.filter(ImageFilter.GaussianBlur(10)).point(lambda v: max(0, min(255, (v - 190) * 5))); k = ImageChops.multiply(k, A)
            q = Image.new("L", (W, H)); q.paste(255, (60, 0, W - 60, H)); s.bl = c, g, ImageChops.multiply(k.filter(ImageFilter.GaussianBlur(4)), q.filter(ImageFilter.GaussianBlur(16)))
        c, g, k = s.bl; f = t / T % 1; h = (f + .5) % 1; ic = Image.blend(ImageChops.offset(g, round((f - .5) * 52), 0), ImageChops.offset(g, round((h - .5) * 52), 0), abs(2 * f - 1)); r = c.convert("RGB"); r.paste(ic, (0, 0), k); r.putalpha(c.getchannel("A"))
        n = 24; UH = 624; P = lambda x, y: (x + 2.2 * math.sin(PI2 * (x / 192 + y / 150 - f)), y + 1.7 * math.sin(PI2 * (x / 240 - f) + y / 55) + .7 * math.sin(PI2 * (x / 96 - 2 * f) + 1)); m = []
        for y in range(0, UH, n):
            for x in range(0, W, n): u, v, w_, z = P(x, y), P(x, y + n), P(x + n, y + n), P(x + n, y); m.append(((x, y, x + n, y + n), (*u, *v, *w_, *z)))
        o = bos(); o.paste(r.transform((W, UH), Image.Transform.MESH, m, Image.Resampling.NEAREST), (0, 0)); return o

    def isinlar(s, ortu):
        """Güneşten çıkan ışığı bulutlar keser: örtünün gölgesi güneşten dışarı doğru uzar (oyunda ışınsal bulanıklık gölgelendiricisi)"""
        w, h = 480, 270; cx, cy = s.gx / 4, s.gy / 4; kap = ortu.getchannel("A").resize((w, h), Image.BOX); m = Image.new("L", (w, h)); m.putdata(s.hale(w, h, cx, cy)); m = ImageChops.multiply(m, kap.point(lambda v: 255 - v))
        for k in (.988, .976, .952, .905, .82, .67): m = Image.blend(m, m.transform((w, h), Image.AFFINE, (k, 0, cx * (1 - k), 0, k, cy * (1 - k)), Image.BILINEAR), .5)
        return m

    def demet(s, ortu, t):
        """Ağır ağır dönen yumuşak ışın demetleri: eni düzensiz, kenarı yumuşak, bulutun ardında söner"""
        w, h = 480, 270; AC = s.acilar(w, h, s.gx / 4, s.gy / 4); D = 2048; tt = PI2 * t / T
        G = [max(0, .5 + .30 * math.sin(9 * a + 1.0 + .7 * math.sin(tt)) + .26 * math.sin(17 * a + 2.2 - .8 * math.sin(tt + 1)) + .20 * math.sin(31 * a + .4 + .9 * math.sin(tt + 2.5)) + .12 * math.sin(53 * a + tt)) for a in (i / D * PI2 for i in range(D))]; G = [min(1, g) ** 1.7 for g in G]
        m = Image.new("L", (w, h)); m.putdata([round(g * G[i]) if g else 0 for i, g in AC]); k = ortu.getchannel("A").resize((w, h), Image.BOX).filter(ImageFilter.GaussianBlur(2)); return ImageChops.multiply(m, k.point(lambda v: 255 - round(v * .80)))

    @lru_cache(None)
    def acilar(s, w, h, cx, cy):
        o = []
        for y in range(h):
            for x in range(w):
                dx, dy = x - cx, y - cy; r = math.hypot(dx, dy); a = max(0, min(1, (r - 16) / 26)) * math.exp(-r / 150) * max(0, min(1, (cy + 14 - y) / 34)); o.append((int((math.atan2(dy, dx) / PI2 % 1) * 2048) % 2048, 175 * a))
        return o

    @lru_cache(None)
    def hale(s, w, h, cx, cy):
        return [round(255 * min(1, 1.35 * math.exp(-math.hypot(x - cx, (y - cy) * 1.1) / 105))) for y in range(h) for x in range(w)]

    def dag(s, im, t, x, y):
        """Ufuktaki dağ, kolay değişir: KUT_DAG=<n> ile ../dag/dag_<n>_aksam.png ve yanındaki _isik (ocak), _duman katmanları (UI/UX'in çizimi). Dosya yoksa eski dağ.
        Dağ tek gövde, ayağı ufkun üstünde ortalanır; ocak nefes alır, duman yukarı akar."""
        n = os.environ.get("KUT_DAG", "1"); d = f"{DAG}dag_{n}_aksam"
        if not os.path.exists(d + ".png"):
            for ad, op in (("mountain", 1), ("mountain_dim", .35), ("mountain_light", .65 + .12 * math.sin(PI2 * t / T))): koy(im, sh.soluk(res(S + ad + ".png"), op), x, y)
            koy(im, sh.soluk(res(S + "mountain_glow.png"), .22 + .07 * math.sin(PI2 * t / T)), x - 37, y - 154); return
        g = res(d + ".png"); b = g.getbbox(); X, Y = x + 236 - DAG_AYAK.get(n, ((b[0] + b[2]) // 2, b[3]))[0], y + 232 - DAG_AYAK.get(n, (0, b[3]))[1]
        if os.path.exists(d + "_duman.png"): koy(im, akit(yatir(d + "_duman.png"), t / T % 1, 32, -34), X, Y)
        koy(im, yarik_isigi(d + ".png"), X, Y)
        koy(im, g, X, Y)   # dibi pusta erir; pus ayrı katman, dağ değişse de kalır. Ocak ışığı pusun önünde
        pm = Image.new("L", g.size); pm.putdata([v for j in range(g.height) for v in [round(255 * (.10 + .56 * max(0, min(1, (j - g.height + 178) / 124)) ** 1.35))] * g.width]); pm = basamakla(pm, 18); p = Image.new("RGBA", g.size, (240, 178, 128, 255)); p.putalpha(ImageChops.multiply(pm, g.getchannel("A"))); koy(im, p, X, Y)
        if os.path.exists(d + "_isik.png"): koy(im, sh.soluk(res(d + "_isik.png"), .74 + .16 * math.sin(PI2 * t / T * 2) + .10 * math.sin(PI2 * t / T * 5 + 1)), X, Y)

    def gok(s, t):
        im = bos(); koy(im, res(S + "sky.png"), 0, (-56 + s.dy * 0.2) * K); koy(im, res(S + "sun.png"), (120 - s.ku[0] * .05) * K, (-32.5 + s.dy * .2) * K)
        a = s.kabar(t) if CANLI else s.bulutlar(t)
        im.alpha_composite(a); dag = bos(); x0, y0 = 245.75 - s.ku[0] * .05, 94.5 + s.dy * .2
        s.dag(dag, t, x0 * K, y0 * K)
        ort = a.copy(); ort.alpha_composite(dag); m = s.isinlar(ort); m = ImageChops.add(m.point(lambda v: min(120, int(max(0, v - 22) * .80))), s.demet(ort, t)).resize((W, H), Image.BICUBIC)
        im.alpha_composite(dag); q = im.convert("RGB"); yaz(q, (255, 217, 160), basamakla(m.point(lambda v: min(255, int(min(150, max(0, v - 20) * 1.04)))), 40)); return q.convert("RGBA")

    # ---- ova
    def duman(s, im, t, ad, x, y, dal, doner=True):
        """Duman: deseni gövde boyunca yukarı akar (kareleri gok.js dumanlar çizer; oyunda gölgelendirici)"""
        k = f"{DUMAN}/{'ufuk' if doner else 'cadir'}_{round(t * 12.5) % 90:03d}.png"; r = Image.open(k).convert("RGBA") if CANLI and DUMAN else res(S + ad + ".png"); dose(im, r, x, y) if doner else koy(im, r, x, y)

    def kozler(s, im, ad, x, y, w, t):
        for i, (a, b, r) in enumerate(KOZ[ad]):
            X = (x + a) % w; X = X - w if X > W + 40 else X
            if X < -40: continue
            g = .42 + .34 * math.sin(PI2 * t / T * (2 + i % 3) + i * 1.7); q = isik_topu(max(5, round(r * (.85 + .4 * g))), round(g * 8)); koy(im, q, X - q.width // 2, y + b - q.height // 2)

    def ova(s, im, t):
        ku, d = s.ku, s.dy; y = lambda v: round((v + d * .2) * K); x1, x2 = round(-ku[0] * .2 * K), round(-ku[0] * .5 * K)
        dose(im, res(S + "hills.png"), round(-ku[0] * .1 * K), y(124)); u = bos(); dose(u, res(S + "plain_far.png"), x1, y(141)); m, my = res(S + "plain_mid.png"), y(150)
        q = bos(); dose(q, m, x2, my); alt = my + m.height
        if alt < H: dose(q, m.transpose(Image.FLIP_TOP_BOTTOM), x2, alt)
        o = bos(); L = ruzgarli("plain_grass"); es = [bos() for _ in L]
        for e, g in zip(es, L):
            dose(e, g, x2, my)
            if alt < H: dose(e, g, x2, alt - 26)
        # esinti: soldan sağa iki dalga geçer; ot onun altında yatar
        ge = akan(dalga(5, 480, 2), 1920 * t / T); uz = akan(dalga(8, 240, 1), 960 * t / T); d_ = Image.new("L", (480, 135)); d_.paste(uz.crop((0, 0, 480, 95)), (0, 0)); gm = Image.new("L", (480, 135)); gm.putdata([max(0, min(255, round(((y_ + .5) * 8 - 700 - d * .8 * K / 4) * 2.2))) for y_ in range(135) for _ in range(480)]); ge = Image.composite(ge, d_, gm).resize((W, H), Image.BICUBIC); o = es[0]
        for i, k in ((1, 50), (2, 110), (3, 175)): o = Image.composite(es[i], o, ge.point(lambda v, k=k: 255 if v > k else 0))
        u.alpha_composite(q); u.alpha_composite(o); par = ImageChops.multiply(basamakla(ge.point(lambda v: round(v * .46)), 24), u.getchannel("A")); r = u.convert("RGB"); yaz(r, (255, 238, 180), par); r.putalpha(u.getchannel("A")); u = r; koy(u, sh.soluk(res(S + "plain_light.png"), .80 + .10 * math.sin(PI2 * t / T)), (94 - ku[0] * .05) * K, y(151))
        # bulut gölgesi ovada yürür
        a = akan(golge_leke(11, 240, 1), 960 * t / T + 300)
        m = a.resize((W, H), Image.BICUBIC).point(lambda v: round(v * .48)); m = ImageChops.multiply(basamakla(m, 30), u.getchannel("A")); r = u.convert("RGB"); yaz(r, (124, 78, 66), m); r.putalpha(u.getchannel("A")); im.alpha_composite(r)
        s.duman(im, t, "ufuk_duman", x1, y(151) + 26 - 470, 9)
        s.savrul(im, t, 3, 960, 90, 26, round((150 + d * .2) * K) + 120, 1, .34); s.savrul(im, t, 4, 1920, 110, 34, round((150 + d * .2) * K) + 215, 1, .36)
        s.kozler(im, "uzak", x1, y(141), 2880, t); s.kozler(im, "orta", x2, my, 3840, t)

    def savrul(s, im, t, tohum, w, h, n, y, kat, guc, yer=False):
        q = savruntu(tohum, w, h, n); m = Image.new("L", (W, h)); x = round(w * kat * t / T) % w - w
        while x < W: m.paste(q, (x, 0)); x += w
        k = Image.new("RGBA", (W, h), (240, 220, 188, 0)); m = m.point(lambda v: round(v * guc))
        if yer: a = s.zem.getchannel("A"); m = ImageChops.multiply(m, a.crop((0, y, W, y + h)).point(lambda v: 255 - v)); m = ImageChops.multiply(m, a.crop((0, y + h, W, y + h + 24)).resize((W, 1), Image.BOX).resize((W, h)))   # yalnız yerin üstünde, duvarın yüzünde değil
        k.putalpha(m); koy(im, k, 0, y)

    # ---- uçuşan kül: uzaktaki toz, ortadaki pul, yakındaki tek tük parça. Hepsi rüzgârla sağa gider
    def tane(s):
        r = random.Random(7); o = []
        for i in range(135):
            z = r.choice((0,) * 6 + (1,) * 6 + (2,)); o.append(dict(z=z, x=r.uniform(-300, W), y=r.triangular(230, 950, 720), v=(60, 120, 230)[z] * r.uniform(.8, 1.25), o=r.random(), d=r.uniform(4, 16) * (1 + z), n=r.choice((1, 1, 2)), s=r.random(), b=r.uniform(.8, 1.3)))
        return o

    def kul(s, im, t, katlar):
        d = ImageDraw.Draw(im); ko, ac = (112, 86, 78), (224, 190, 150)
        for q in s.taneler:
            if q["z"] not in katlar: continue
            f = (t / T + q["o"]) % 1; X = q["x"] + q["v"] * T * f; Y = q["y"] + math.sin(PI2 * (q["n"] * f + q["s"])) * q["d"] - 26 * f * (1 - q["z"] * .3); a = min(1, 5 * f, 5 * (1 - f)); don = math.sin(PI2 * (2 * f * q["n"] + q["s"] * 3))
            X, Y = round(X), round(Y)
            if q["z"] == 0: d.rectangle((X, Y, X + 1, Y + (q["s"] > .6)), fill=(150, 108, 88, round(150 * a))); continue
            w = (2.8 if q["z"] == 1 else 5.4) * q["b"]; h = w * (.25 + .55 * abs(don)); P = [(X - w, Y - h * .2), (X - w * .2, Y - h), (X + w * .9, Y - h * .5), (X + w * .6, Y + h * .6), (X - w * .4, Y + h)]; d.polygon(P, fill=ko + (round(225 * a),)); d.line(P[1:3], fill=ac + (round(225 * a),))

    # ---- eşya
    def esya(s, ad, x, y, on=True, isik=.55):
        r = res(S + ad + ".png")
        if isik:
            r = Image.new("RGBA", (r.width + 4, r.height + 4)); r.paste(res(S + ad + ".png"), (2, 2)); d = 2 if s.gx < (x - s.ku[0]) * K else -2; r = kenar_isigi(r, hx("#ffd890"), kalin=1, yon=(d, 1), cevre=.06, guc=isik).crop((2, 2, r.width - 2, r.height - 2))
        im = s.on if on else s.arka; im.append((r, (x - s.ku[0]) * K - sh.AYAK[ad][0], (y - s.ku[1]) * K - sh.AYAK[ad][1]))

    def otlar(s, satirlar, bos_yer=(), tohum=4):
        r = random.Random(tohum)
        for x0, x1, y in satirlar:
            x = x0 + 3
            while x < x1 - 4:
                if not any(a <= x <= b for a, b in bos_yer) and r.random() < .62: s.tut.append((r.choice(["ot_2", "ot_3", "ot_5", "ot_3", "ot_6", "ot_7", "ot_5"]), x, y + .7))
                x += r.choice([7, 11, 17, 26, 38])

    def sicra(s, im, t):
        """Sıçrama taşı (UI/UX'in çizimi) ve al bezi: bez ayrı katman, düğümden sonrası dalgalanır"""
        X, Y = (s.tas[0] - s.ku[0]) * K - 120, (s.tas[1] - s.ku[1]) * K - 304; n = os.environ.get("KUT_TAS", "1"); koy(im, res(f"{TAS}tas_{n}_aksam.png"), X, Y); r = res(f"{TAS}tas_{n}_aksam_bez.png"); o = Image.new("RGBA", (r.width, r.height)); x0 = DUGUM[n]
        for x in range(r.width):
            u = max(0, x - x0) / (r.width - x0); o.paste(r.crop((x, 0, x + 1, r.height)), (x, round(u ** 1.2 * 7 * math.sin(PI2 * t / T * 6 - u * 5.5) + u * 3 * math.sin(PI2 * t / T * 4 + 1))))
        koy(im, o, X, Y)

    def otla(s, im, t):
        for ad, x, y in s.tut:
            r = res(S + ad + ".png"); X, Y = (x - s.ku[0]) * K, (y - s.ku[1]) * K; e = 1.3 + 1.7 * max(0, math.sin(PI2 * (t / T * 2 - X / 1500))) ** 2 + .5 * math.sin(PI2 * t / T * 5 + x); ay = sh.AYAK[ad]; o = Image.new("RGBA", (r.width + 8, r.height))
            for j in range(r.height): o.paste(r.crop((0, j, r.width, j + 1)), (max(0, round(e * (max(0, ay[1] - j) / 26) ** 1.4)), j))
            koy(im, o, X - ay[0], Y - ay[1])

    def figur(s, im, f, x, y, golge=46):
        px, py = (x - s.ku[0]) * K, (y - s.ku[1]) * K; g = Image.new("RGBA", (golge * 2, 16)); d = ImageDraw.Draw(g)
        for k, a in ((0, 70), (1, 60), (2, 60)): d.ellipse((k * golge * .16, k * 2, golge * 2 - k * golge * .16, 13 - k * 2), fill=(58, 26, 34, a + k * 45))
        koy(im, g, px - golge, py - 4); q, kok = isikla(f, "1", sol=s.gx < px); koy(im, q, px - kok[0], py - kok[1])

    def on_ot(s, im, t):
        r = res(S + "grass_front.png")
        if CANLI:   # rüzgârla sırayla eğilir: komşu sütunlar arasında en çok 1 piksel fark, yırtılmaz
            E = egik("grass_front.png"); o = Image.new("RGBA", r.size); w = r.width; n = round(w / 900); f = lambda x: round(4 + 3 * math.sin(PI2 * (n * x / w - 2 * t / T)) + 1.4 * math.sin(PI2 * (3 * n * x / w - 3 * t / T))); a = 0
            while a < w:
                k = f(a); b_ = a + 1
                while b_ < w and f(b_) == k: b_ += 1
                o.paste(E[max(0, min(8, k))].crop((a, 0, b_, r.height)), (a, 0)); a = b_
            r = o
        dose(im, r, -s.ku[0] * 1.15 * K, round((247.5 + (s.b[1] - 270 - s.b[0]) * 1.15) * K))

    def tuglar(s, im, t):
        """Obanın tuğu: at kuyruğu direğin kolunda asılı, ucu rüzgârla sağa savrulur"""
        for x, y in getattr(s, "tug", ()):
            r = res(S + "tug.png"); o = Image.new("RGBA", (r.width + 40, r.height))
            for j in range(r.height): u = max(0, j - 14) / r.height; o.paste(r.crop((0, j, r.width, j + 1)), (round(u ** 1.5 * (12 + 9 * math.sin(PI2 * t / T * 3 - u * 2.6) + 3 * math.sin(PI2 * t / T * 7 + u * 4))), j))
            koy(im, o, x - sh.AYAK["tug"][0], y - sh.AYAK["tug"][1])

    def kur(s, t, figurler=True):
        im = s.gok(t); s.ova(im, t); s.kul(im, t, (0,))
        for r, x, y in s.arka: koy(im, r, x, y)
        s.ara(im, t); s.tuglar(im, t); im.alpha_composite(s.zem)
        for r, x, y in s.on: koy(im, r, x, y)
        s.sicra(im, t); s.otla(im, t); s.kul(im, t, (1,))
        for i, y in enumerate(s.yerler): s.savrul(im, t, 20 + i, 1920, 44, 16, round((y - s.ku[1]) * K) - 42, 2, .75, True)
        s.kul(im, t, (2,))   # yakın kül de dövüşenlerin arkasında kalır, gövdede leke gibi durmasın
        if figurler: s.oyuncular(im, t)
        s.on_ot(im, t); gosterge(im); return im


@lru_cache(None)
def isik_topu(r, g):
    r2 = round(r * .62); im = Image.new("RGBA", (r * 2 + 1, r2 * 2 + 1)); p = im.load()
    for y in range(im.height):
        for x in range(im.width):
            v = max(0, 1 - math.hypot((x - r) / r, (y - r2) / r2)) ** 1.5 * g / 8 * 1.1; q = int(v * 10 + BY[(y & 7) * 8 + (x & 7)] / 64) / 10
            if q > 0: p[x, y] = (255, 138, 58, round(255 * min(1, q)))
    return im


def koz_ocagi(s, im, t, x, y):
    X, Y = (x - s.ku[0]) * K, (y - s.ku[1]) * K; koy(im, sh.soluk(res(S + "koz_isik.png"), .70 + .30 * math.sin(PI2 * t / T * 3)), X - 150, Y - 100); a = sh.AYAK["koz"]; koy(im, res(S + "koz.png"), X - a[0], Y - a[1]); r = random.Random(int(x)); d = ImageDraw.Draw(im)
    for i in range(16):
        f = (t / T * r.choice((2, 3)) + r.random()) % 1; q = r.uniform(-60, 60); d.point([(round(X + q + 70 * f * f + 6 * math.sin(PI2 * f * 2 + i)), round(Y - 8 - 120 * f)), (round(X + q + 70 * f * f + 6 * math.sin(PI2 * f * 2 + i)) + 1, round(Y - 8 - 120 * f))], fill=(255, 176 - int(90 * f), 70 - int(40 * f), round(255 * (1 - f) ** .8)))


def a_dovus():
    s = Sahne((276, 197), "Steppe3_Climb", (182, 544.0)); ku = s.ku; sh.AHSAP |= {(33, 17), (38, 16)}; s.zem = zemin(s.oda, ku, [("iz_a1", 1900 / 4, 1606 / 4), ("iz_a2", 1330 / 4, 1574 / 4), ("iz_a3", 2380 / 4, 1574 / 4)]); s.zem.paste((0, 0, 0, 0), (890, 0, 980, 24))   # karenin üstüne taşan ada ucu: oyunda ada bütün görünür, burada tek başına anlamsız
    q = lambda ad, x, y, dx, boy=9999: s.arka.append(((lambda r: r.crop((0, 0, r.width, min(r.height, boy))))(res(S + ad + ".png")), (x - ku[0]) * K - dx, (y - ku[1]) * K))
    s.esya("yikik_cadir", 486, 385, False, .3); q("ayak_payanda", 384, 208.6, 0); q("ayak_kaya", 464, 268, 165, 480); q("ayak_iskele", 610, 260, 8); q("ayak_direk", 544, 279.5, 95, 422)
    s.esya("agil", 296, 385, False, .4); s.esya("kasa", 634, 385, False, .4); s.esya("kazan", 535, 385, False, .4); s.esya("odun", 724, 320.8, False, .4); s.esya("kul_yigini_1", 424, 385, False, 0)
    s.esya("sahanlik_3", 608, 256); s.esya("sahanlik_2", 528, 272); s.esya("siper", 484, 256.5, True, 0); s.esya("kagni_tekeri", 598, 384.4); s.tas = (632, 256); s.yerler = (384, 320); s.tug = [((544 - ku[0]) * K - 66, (279.5 - ku[1]) * K + 71)]
    s.otlar([(304, 688, 384), (432, 496, 256), (688, 752, 320), (280, 304, 448)], ((398, 445), (470, 500), (540, 624)))
    s.ara = lambda im, t: (s.duman(im, t, "cadir_dumani", (478 - ku[0]) * K, (366 - ku[1]) * K - 420, 12, False), koz_ocagi(s, im, t, 556, 384.5))

    def oyun(im, t):
        s.figur(im, dusman("okcu", int(t / T * 8 * 2) % 8 if CANLI else 0, False), 450, 256); s.figur(im, dusman("idle", int(t / T * 12 * 2) % 12 if CANLI else 0, True), 366, 384, 60)
        if CANLI: s.figur(im, ck.cirak("idle", int(t / T * IDLE * 2) % IDLE, True, None, cirak_kat), 420, 384, 40); s.figur(im, dusman("idle", (int(t / T * 12 * 2) + 5) % 12, False), 664, 384, 60); return
        s.figur(im, ck.cirak("attack_1", 3, True, None, cirak_kat), 420, 384, 40); s.figur(im, dusman("attack", 5, False), 664, 384, 64); g = kare("assets/character/kormos/attack_eye_glow.png", 4, 4, 5, (-314, -509), False); gb = g[0].getbbox(); X, Y = (664 - ku[0]) * K - g[1][0], (384 - ku[1]) * K - g[1][1]; goz(im, X + (gb[0] + gb[2]) / 2, Y + (gb[1] + gb[3]) / 2); koy(im, g[0], X, Y)
    s.oyuncular = oyun; return s


def b_ova():
    s = Sahne((212, 2), "Steppe1_Fight", (2, 272.0)); ku = s.ku; s.zem = zemin(s.oda, ku, [("iz_b1", 1490 / 4, 966 / 4), ("iz_b2", 2110 / 4, 998 / 4)])
    s.esya("yikik_cadir", 720, 241, False, .3); s.esya("kasa", 350, 209, False, .4); s.esya("kazan", 392, 241, False, .4); s.esya("kul_yigini_1", 236, 241, False, 0)
    s.esya("kagni_tekeri", 300, 208.4); s.esya("catlak_tas_1", 448, 240.4); s.tas = (588 if os.environ.get("KUT_TAS") == "2" else 584, 240); s.yerler = (240, 208)
    s.otlar([(212, 288, 240), (290, 398, 208), (402, 640, 240), (644, 692, 208)], ((276, 326), (392, 470), (566, 606), (652, 676)))
    s.ara = lambda im, t: (s.duman(im, t, "cadir_dumani", (715 - ku[0]) * K, (222 - ku[1]) * K - 420, 12, False), koz_ocagi(s, im, t, 414, 240.6))

    def oyun(im, t):
        if CANLI: s.figur(im, dusman("idle", int(t / T * 12 * 2) % 12, False), 660, 208, 60); s.figur(im, domuz(int(t / T * 8 * 2) % 8)[:2], 536, 240, 92); s.figur(im, ck.cirak("idle", int(t / T * IDLE * 2) % IDLE, False, None, cirak_kat), 482, 240, 40); return
        from kur import kilic_izi
        s.figur(im, dusman("walk", 6, False), 660, 208, 60); d = domuz(36, False); s.figur(im, d[:2], 536, 240, 92); g = d[2]; X, Y = (536 - ku[0]) * K + g[1], (240 - ku[1]) * K + g[2]; goz(im, X + g[0].width / 2, Y + g[0].height / 2); koy(im, g[0], X, Y); s.figur(im, ck.cirak("attack_1", 3, False, None, cirak_kat), 484, 240, 40); kilic_izi(im, 0, 484, 240, ku, 1)
    s.oyuncular = oyun; return s


def goz(im, x, y, renk=(70, 255, 236)):
    """Saldırı uyarısı (öteki tasarımda onaylanan hâl): gözün üstünde beyaz öz, turkuaz halka; başın iki katını geçmez"""
    k = Image.new("RGBA", (72, 60)); p = k.load()
    for j in range(60):
        for i in range(72):
            u, v = i - 35.5, j - 29.5; r = math.hypot(u, v * 1.15); a = max(0, 1 - r / 26) ** 1.4 * .85; a = max(a, 1.0 if r < 5.5 else 0); q = round(a * 7) / 7
            if q > 0: w = 1 if r < 4.2 else max(0, .5 - r / 26); p[i, j] = tuple(round(c + (255 - c) * w) for c in renk) + (round(255 * min(1, q)),)
    koy(im, k, x - 36, y - 30)


CANLI, IDLE = False, 34
if __name__ == "__main__":
    s = {"a": a_dovus, "b": b_ova}[sys.argv[1]]()
    if sys.argv[2] == "kare": s.kur(float(sys.argv[3])).convert("RGB").save(sys.argv[4])
    else:
        CANLI = True; fps = 12.5; n = round(T * fps)
        for i in range(int(sys.argv[4]), min(n, int(sys.argv[5]))): s.kur(i / fps).convert("RGB").resize((960, 540), Image.BOX).save(f"{sys.argv[3]}/{i:03d}.png")
