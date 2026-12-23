"""Fikir canlandırması (oyunda YOK, kredisiz): "Demir tavında dövülür". Eldeki kareler; efektler burada çizilir.
Parry -> domuz çırağı iter, kılıç demir yüzde sürtünür, demir kızarır -> akkorken vurunca demir yüz parçalanır.
Ölçek: 2 kaynak pikseli = ekranda 1 piksel; film oyun boyunun 2 katı. Çıktı: domuz/domuz_tav.gif"""
import math
import random
from PIL import Image, ImageDraw
import domuz_sayfa as D
from domuz_video_kare import K

A = D.KB + '/../../character/anim/demirci_%s_katman/birlikte/%02d.png'
W, H, YER = 1200, 520, 440
CX, CY = 232, 542                                    # çırağın kökü
BX, BY = 278, 359                                    # domuzun kökü
MS = 40
random.seed(4)
cir = lambda ad, i: Image.open(A % (ad, i)).convert('RGBA')
dom = lambda ad, i: Image.open(f'{K}klip/{ad}/{i:02d}.png').convert('RGBA')
AKKOR = [(0, (70, 74, 82)), (.35, (150, 34, 16)), (.65, (240, 104, 24)), (.85, (255, 190, 70)), (1, (255, 250, 222))]
GOZ = {}


def renk(t):
    for (a, p), (b, q) in zip(AKKOR, AKKOR[1:]):
        if t <= b:
            u = (t - a) / (b - a)
            return tuple(p[i] + (q[i] - p[i]) * u for i in range(3))
    return AKKOR[-1][1]


def goz(im, ad):
    """Göz çukuru: demir yüzdeki en büyük kapalı koyu leke; demirin yeri ondan bulunur"""
    if ad in GOZ:
        return GOZ[ad]
    p, gor, iyi = im.load(), set(), None
    for y in range(90, 320):
        for x in range(85, 240):
            if (x, y) in gor or p[x, y][3] < 255 or sum(p[x, y][:3]) >= 40:
                continue
            L, S = [], [(x, y)]
            gor.add((x, y))
            while S:
                a, b = S.pop()
                L.append((a, b))
                for c in ((a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)):
                    if c not in gor and 0 <= c[0] < im.width and 0 <= c[1] < im.height and p[c][3] == 255 and sum(p[c][:3]) < 40:
                        gor.add(c)
                        S.append(c)
            if len(L) > 150 and (iyi is None or len(L) > len(iyi)):
                w = max(a for a, _ in L) - min(a for a, _ in L)
                if w < 45 and max(b for _, b in L) - min(b for _, b in L) < 40:
                    iyi = L
    GOZ[ad] = (sum(a for a, _ in iyi) // len(iyi), sum(b for _, b in iyi) // len(iyi))
    return GOZ[ad]


def kizdir(im, ad, t):
    """Demir yüzün pikselleri kendi açık-koyusunu koruyarak kızarır; t 0-1"""
    if t <= 0:
        return im
    gx, gy = goz(im, ad)
    im, r = im.copy(), renk(t)
    p = im.load()
    for y in range(max(0, gy - 56), gy + 44):
        for x in range(max(0, gx - 58), gx + 34):
            c = p[x, y]
            u, v = x - gx, y - gy
            if c[3] and c[2] - c[0] >= 7 and sum(c[:3]) > 90 and (u + 10) ** 2 / 44 ** 2 + (v + 8) ** 2 / 46 ** 2 < 1:   # demir yüz yuvarlak; boyuna taşmaz
                uz = min(1, max(.35, 1.25 - math.hypot(x - gx + 22, y - gy + 12) / 85))   # değdiği yerden yayılır
                k = min(1, t * 1.5) * uz
                l = .55 + sum(c[:3]) / 3 / 150
                p[x, y] = tuple(int(min(255, c[i] * (1 - k) + r[i] * l * k)) for i in range(3)) + (255,)
    return im


def beyaz(im, k):
    q = Image.new('RGBA', im.size, (255, 255, 255, 255))
    q.putalpha(im.getchannel('A'))
    return Image.blend(im, q, k)


class Zerre:
    def __init__(s, x, y, vx, vy, omur, boy=2, g=1500, r=((255, 246, 200), (255, 176, 60), (196, 66, 20)), cizgi=False):
        s.x, s.y, s.vx, s.vy, s.omur, s.t, s.boy, s.g, s.r, s.cizgi = x, y, vx, vy, omur, 0, boy, g, r, cizgi

    def ilerle(s, dt):
        s.t += dt
        s.vy += s.g * dt
        s.x += s.vx * dt
        s.y += s.vy * dt
        if s.y > YER - 2:
            s.y, s.vy, s.vx = YER - 2, -s.vy * .3, s.vx * .5
        return s.t < s.omur

    def ciz(s, d, kx):
        c = s.r[min(len(s.r) - 1, int(s.t / s.omur * len(s.r)))]
        x, y = int(s.x - kx) // 2 * 2, int(s.y) // 2 * 2
        if s.cizgi:
            d.line((x, y, x - s.vx * .022, y - s.vy * .022), fill=c, width=2)
        else:
            d.rectangle((x, y, x + s.boy - 1, y + s.boy - 1), fill=c)


zer, film = [], []


def kare(c, cx, b, bx, kam, ms=MS, isik=None, sars=(0, 0)):
    f = Image.new('RGB', (W, H), (41, 46, 61))
    d = ImageDraw.Draw(f)
    kx = kam + sars[0]
    for i in range(-20, 40):
        x = i * 260 - kx * .8
        d.rectangle((x, 0, x + 60, YER), fill=(52, 57, 74))
    d.rectangle((0, YER + sars[1], W, H), fill=(107, 109, 114))
    for i in range(-60, 90):                          # yerdeki çizgiler: kaymanın ölçüsü
        x = i * 64 - kx
        d.line((x, YER + sars[1], x, YER + 12), fill=(80, 82, 88), width=2)
    f.paste(b, (round(bx - kx) - BX, YER + sars[1] - BY), b)
    f.paste(c, (round(cx - kx) - CX, YER + sars[1] - CY), c)
    global zer
    zer = [z for z in zer if z.ilerle(ms / 1000)]
    for z in zer:
        z.ciz(d, kx)
    if isik:                                          # çarpma yıldızı
        x, y, r = isik[0] - kx, isik[1], isik[2]
        for a in range(8):
            u = r * (1 if a % 2 == 0 else .55)
            d.line((x, y, x + math.cos(a * math.pi / 4) * u, y + math.sin(a * math.pi / 4) * u), fill=(255, 240, 190), width=4)
        d.ellipse((x - r * .25, y - r * .25, x + r * .25, y + r * .25), fill=(255, 255, 240))
    film.append((f, ms))


def sac(n, x, y, aci, yay, hiz, omur, **ek):
    for _ in range(n):
        a = math.radians(aci + random.uniform(-yay, yay))
        v = random.uniform(*hiz)
        zer.append(Zerre(x, y, math.cos(a) * v, -math.sin(a) * v, random.uniform(*omur), **ek))


TOZ = ((190, 184, 174), (150, 146, 140), (120, 118, 116))
# 1. koşu ve parry
c0 = 760
kam = c0 - 430
hazir, siper, daya = cir('attack_2_rec', 1), cir('attack_2_rec', 2), cir('attack_2', 1)
for i in range(9):
    kare(hazir if i < 8 else siper, c0, dom('kosu', i % 8), c0 + 272 + (9 - i) * 78, kam)
dn = (c0 + 104, YER - 300)
sac(26, *dn, 90, 80, (200, 900), (.15, .4), cizgi=True)
sac(26, *dn, 90, 90, (80, 500), (.2, .5))
kare(siper, c0, beyaz(dom('sahlan', 0), .8), c0 + 272, kam, 40, (*dn, 70), (6, 4))
for r, s in ((46, (-5, -3)), (24, (4, 2)), (0, (-2, 0))):
    kare(siper, c0, dom('sahlan', 0), c0 + 272, kam, 40, (*dn, r) if r else None, s)
# 2. domuz kılıca yüklenir, iter; demir kızarır
ARA = 296
N = 17
cx = c0
kare(daya, cx, dom('sahlan', 2), cx + ARA + 6, kam, 40)
for i in range(N):
    u = i / (N - 1)
    cx = c0 - 560 * (1 - (1 - u) ** 1.7)
    kam += (cx - 430 - kam) * .35
    t = min(1, u * 1.12)
    ad = (i // 1) % 8
    b = kizdir(dom('kosu', ad), f'kosu{ad}', t)
    gx, gy = goz(dom('kosu', ad), f'kosu{ad}')
    x, y = cx + ARA + gx - 14 - BX, YER - 148
    sac(9 + int(9 * u), x, y, 35, 26, (300, 1000), (.12, .32), cizgi=True)
    sac(8, x, y, 60, 60, (100, 520), (.2, .5))
    sac(3, cx - 60, YER - 6, 60, 40, (60, 260), (.2, .4), boy=6, g=300, r=TOZ)
    kare(daya, cx, b, cx + ARA, kam, 40, None, (random.choice((-2, 0, 2)), random.choice((0, 0, 2))))
# 3. akkor: kısa ışıltı, kılıç kalkar, örse vurur gibi iner
sb = kizdir(dom('kosu', 1), 'kosu1', 1)
gx, gy = goz(dom('kosu', 1), 'kosu1')
dx, dy = cx + ARA + gx - 26 - BX, YER - BY + gy - 20
kare(daya, cx, sb, cx + ARA, kam, 50, (dx, dy, 60))
kare(cir('heavy_windup', 1), cx, sb, cx + ARA, kam, 50, (dx, dy, 30))
kare(cir('heavy_windup', 2), cx, sb, cx + ARA, kam, 60)
kare(cir('heavy', 1), cx + 10, sb, cx + ARA, kam, 40)
vur = cir('heavy', 2)
sac(60, dx, dy, 70, 110, (300, 1500), (.2, .6), cizgi=True)
sac(70, dx, dy, 80, 120, (120, 900), (.3, .9))
for _ in range(16):                                   # demir yüzün parçaları
    a, v = math.radians(random.uniform(20, 150)), random.uniform(300, 900)
    zer.append(Zerre(dx + random.uniform(-20, 40), dy + random.uniform(-10, 40), math.cos(a) * v, -math.sin(a) * v, random.uniform(1.0, 1.6), boy=random.choice((8, 10, 14)), g=1900,
                     r=((255, 236, 180), (255, 150, 50), (170, 60, 30), (84, 86, 96), (70, 74, 84))))
kare(vur, cx + 22, beyaz(dom('kosu', 1), .92), cx + ARA, kam, 40, (dx, dy, 130), (10, 8))
donuk = [(z.vx, z.vy) for z in zer]
for r, s in ((95, (-8, -5)), (60, (6, 4)), (34, (-3, -2))):  # donma
    for z in zer:
        z.x -= z.vx * .03
        z.y -= z.vy * .03
    kare(vur, cx + 22, beyaz(dom('sahlan', 2), .25), cx + ARA + 8, kam, 40, (dx, dy, r), s)
# 4. domuz savrulur, çıplak yüzle sersemler
bx = cx + ARA + 8
for i in range(26):
    bx += 34 * .78 ** i
    kam += (cx - 380 - kam) * .1
    ad = i // 2 % 8 if i > 6 else 0
    b = dom('sahlan', min(2, i // 2)) if i < 6 else dom('sersem', ad)
    b = kizdir(b, ('sahlan%d' % min(2, i // 2)) if i < 6 else f'sersem{ad}', max(.12, .62 - i * .03))
    if i < 8:
        sac(3, bx - 60, YER - 6, 120, 40, (60, 260), (.2, .4), boy=6, g=300, r=TOZ)
    kare(cir('heavy', 3) if i < 6 else cir('heavy_rec', min(3, (i - 6) // 3)), cx + 22, b, bx, kam, 50)

pal = Image.new('RGB', (W * 4, H * 3))
for i in range(12):
    pal.paste(film[min(len(film) - 1, 4 + i * len(film) // 12)][0], (i % 4 * W, i // 4 * H))
pal = pal.quantize(200, dither=0)
g = [f.quantize(palette=pal, dither=0) for f, _ in film]
g[0].save(K + 'domuz_tav.gif', save_all=True, append_images=g[1:], duration=[m for _, m in film], loop=0)
s = Image.new('RGB', (4 * 600, 5 * 260))
for n, i in enumerate((6, 9, 12, 14, 17, 20, 23, 26, 29, 31, 32, 34, 35, 36, 38, 40, 43, 48, 54, len(film) - 1)):
    s.paste(film[min(i, len(film) - 1)][0].resize((600, 260), Image.BOX), (n % 4 * 600, n // 4 * 260))
s.save('C:/Users/User/AppData/Local/Temp/claude/s/041240476213/scratchpad/domuz/tav.png')
print(len(film), sum(m for _, m in film), GOZ)
