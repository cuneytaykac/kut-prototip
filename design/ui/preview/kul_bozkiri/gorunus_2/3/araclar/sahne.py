# Oyunun kendi resimlerinden 1920x1080 kare kurar (Backdrop, GroundPainter, SceneryProp ile aynı sayılar).
# Zemin, eşya, düşman, çırak ayrı katman kalır; renk denemesi yalnız istenen katmana uygulanır.
# Doğrulama: python sahne.py dogrula <film karesi>  → film karesiyle yan yana ve ortalama fark
import json, os, sys
from functools import lru_cache
from PIL import Image, ImageChops, ImageDraw, ImageFilter

P = "C:/Users/User/Documents/GitHub/kut-prototip/"
NO = os.environ.get("KUT_NO", "1")   # hangi tasarımın takımı
S = P + "design/ui/preview/kul_bozkiri/gorunus_2/3/katman/"
if os.name == "nt":
    import ctypes; ctypes.windll.kernel32.SetPriorityClass(ctypes.c_void_p(-1), 0x40)   # kullanıcı oynuyor: düşük öncelik
K = 4            # 1 birim = 4 piksel (1080p)
W, H = 1920, 1080
GRID = 16


@lru_cache(None)
def res(yol):
    return Image.open(yol).convert("RGBA")


def bos():
    return Image.new("RGBA", (W, H), (0, 0, 0, 0))


def koy(alt, ust, x, y):
    """ust'u (x,y) pikseline bindirir; kenardan taşan kırpılır."""
    x, y = round(x), round(y)
    x0, y0, x1, y1 = max(x, 0), max(y, 0), min(x + ust.width, alt.width), min(y + ust.height, alt.height)
    if x1 <= x0 or y1 <= y0:
        return
    alt.alpha_composite(ust.crop((x0 - x, y0 - y, x1 - x, y1 - y)), (x0, y0))


def soluk(im, a):
    if a >= 1:
        return im
    r, g, b, al = im.split()
    return Image.merge("RGBA", (r, g, b, al.point(lambda v: round(v * a))))


# ------------------------------------------------------------ arka plan (steppe_look.tres)
KATLAR = [  # ad, resim, yer, kayma, döner, opaklık
    ("gok", "sky", (0, -56), 0.0, False, 1), ("gunes", "sun", (120, -32.5), .05, False, 1),
    ("bulut_ufuk", "clouds_low", (0, 77.5), .04, True, 1), ("bulut", "clouds", (0, -5), .03, True, 1),
    ("perde", "ash_curtain", (0, -21), .03, True, 1), ("dag", "mountain", (245.75, 94.5), .05, False, 1),
    ("dag_sonuk", "mountain_dim", (245.75, 94.5), .05, False, .35), ("dag_isik", "mountain_light", (245.75, 94.5), .05, False, .65),
    ("dag_hale", "mountain_glow", (236.5, 56), .05, False, .28), ("ufuk_duman", "ufuk_duman", (0, 34), .1, True, 1), ("tepe", "hills", (0, 124), .1, True, 1),
    ("uzak", "plain_far", (0, 151), .2, True, 1), ("orta", "plain_mid", (0, 160), .5, True, 1),
    ("ot", "plain_grass", (0, 160), .5, True, 1), ("ova_isigi", "plain_light", (94, 151), .05, False, .77)]

if NO == "3": KATLAR[1] = ("gunes", "sun", (-10, -56), .05, False, 1); KATLAR[3] = KATLAR[3][:5] + (.22,); KATLAR = [q[:5] + (.55,) if q[0] == "ufuk_duman" else q for q in KATLAR]   # yırtık bütün göğü kaplar, dağla birlikte kayar

# dikey kayma (steppe_look.tres). Güneş dağa bağlı olsun diye 0,2 (bugün 0,05): iki tasarımda da güneş dağın arkasında durmalı
BATIS = {"bulut": .03, "perde": .03}


def arka_plan(kose_x, kayma=0.0, kose_y=2.0, oda_boy=272.0):
    im = bos()
    for ad, dosya, yer, izle, doner, op in KATLAR:
        r = soluk(res(S + dosya + ".png"), op)
        x = (yer[0] - kose_x * izle + (kayma if "bulut" in ad or ad == "perde" else 0)) * K
        y = (yer[1] + (oda_boy - 270 - kose_y) * BATIS.get(ad, .2)) * K
        kat = [(r, y)] + ([(r.transpose(Image.FLIP_TOP_BOTTOM), y + r.height)] if ad in ("orta", "ot") else [])
        for q, yy in kat:
            if doner:
                xx = x % q.width - q.width
                while xx < W:
                    koy(im, q, xx, yy); xx += q.width
            else:
                koy(im, q, x, yy)
    return im


def on_ot(kose_x, kose_y=2.0, oda_boy=272.0):
    im = bos(); r = res(S + "grass_front.png"); x = (-kose_x * 1.15 * K) % r.width - r.width
    while x < W:
        koy(im, r, x, (247.5 + (oda_boy - 270 - kose_y) * 1.15) * K); x += r.width
    return im


# ------------------------------------------------------------ zemin (ground_painter.gd)
KOYU_SATIR = [0.0, 0.0, 0.2, 0.75, 1.0]
DERIN = [1.0, 1.0, 0.9, 0.8, 0.72, 0.66, 0.62]
YAN, UST, ALT, TASMA = 3.5, 2.0, 4.0, 3.0


def oda(ad):
    d = json.load(open(P + "levels/kul_bozkiri.ldtk", encoding="utf-8"))
    return next(l for l in d["levels"] if l["identifier"] == ad)


def derinles(im, renk=(40, 45, 47), bas=40, son=330, guc=.66):
    """Yüzeyden uzaklaştıkça toprak kararır ve soğur (havaya uzaklık, çeyrek boyda)"""
    w, h = W // 4, H // 4; a = list(im.getchannel("A").resize((w, h), Image.BOX).get_flattened_data()); d = [999.0 if v > 127 else 0.0 for v in a]
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if d[i]: d[i] = min(d[i], d[i - 1] + 1 if x else 999, d[i - w] + 1 if y else 999, d[i - w - 1] + 1.41 if x and y else 999, d[i - w + 1] + 1.41 if y and x < w - 1 else 999)
    for y in range(h - 1, -1, -1):
        for x in range(w - 1, -1, -1):
            i = y * w + x
            if d[i]: d[i] = min(d[i], d[i + 1] + 1 if x < w - 1 else 999, d[i + w] + 1 if y < h - 1 else 999, d[i + w + 1] + 1.41 if x < w - 1 and y < h - 1 else 999, d[i + w - 1] + 1.41 if x and y < h - 1 else 999)
    m = Image.new("L", (w, h)); m.putdata([round(255 * guc * min(1, max(0, (v * 4 - bas) / (son - bas))) ** .8) for v in d]); m = m.filter(ImageFilter.GaussianBlur(3)).resize((W, H), Image.BILINEAR)
    u = Image.new("RGBA", (W, H), renk + (255,)); u.putalpha(ImageChops.multiply(m, im.getchannel("A"))); im.alpha_composite(u)
    return im


def zemin(seviye, kose, izler=()):
    kat = next(l for l in seviye["layerInstances"] if l["__identifier"] == "Collision")
    w, h, g = kat["__cWid"], kat["__cHei"], kat["intGridCsv"]
    hucre = lambda x, y: g[min(max(y, 0), h - 1) * w + min(max(x, 1), w - 2)]
    dolu = lambda x, y: hucre(x, y) in (1, 2, 4)
    taban = max(y for y in range(1, h) if any(dolu(x, y) and not dolu(x, y - 1) for x in range(w)))
    im = bos(); T = {a: res(S + a + ".png") for a in ("ground_body", "ground_body_dark", "ground_left", "ground_left_dark", "ground_right", "ground_right_dark", "ground_bottom", "ground_top", "ground_cracked", "back_wall", "back_lip")}
    kx, ky = kose

    def isik(x, s):
        if s <= taban:
            return 1.0
        en = len(DERIN) - 1
        for cx, cy in ((x - 1, s - 1), (x, s - 1), (x - 1, s), (x, s)):
            d = 0
            while cy - d > 0 and dolu(cx, cy - d - 1):
                d += 1
            en = min(en, d if dolu(cx, cy) else 0)
        return DERIN[en]

    def ser(doku, x, y, gw, gh, ax, ay, renkler=None):
        px, py = round((x - kx) * K), round((y - ky) * K); pw, ph = round(gw * K), round(gh * K)
        if px >= W or py >= H or px + pw <= 0 or py + ph <= 0 or pw <= 0 or ph <= 0:
            return
        t = T[doku]; sx, sy = round(ax * K) % t.width, round(ay * K) % t.height
        parca = Image.new("RGBA", (pw, ph)); yy = -sy
        while yy < ph:
            xx = -sx
            while xx < pw:
                parca.paste(t, (xx, yy)); xx += t.width
            yy += t.height
        if renkler and any(r != (1.0, 1.0) for r in renkler):
            iz = []
            for i in (0, 1):
                m = Image.new("L", (pw, ph)); a, b, c, d = (r[i] for r in renkler); veri = bytearray()
                for v in range(ph):
                    fv = (v + .5) / ph; l, r = a + (c - a) * fv, b + (d - b) * fv
                    veri += bytes(round(255 * (l + (r - l) * (u + .5) / pw)) for u in range(pw))
                m.frombytes(bytes(veri)); iz.append(m)
            R, G, B, A = parca.split()
            parca = Image.merge("RGBA", tuple(ImageChops.multiply(q, iz[0]) for q in (R, G, B)) + (ImageChops.multiply(A, iz[1]),))
        koy(im, parca, px, py)

    def renk(x, y, koyu):
        o = []
        for cx, cy in ((0, 0), (1, 0), (0, 1), (1, 1)):
            s = y + cy; o.append((isik(x + cx, s), KOYU_SATIR[min(max(s - taban + 3, 0), 4)] if koyu else 1.0))
        return o

    def kirp(x, y, rx, ry, rw, rh):
        if not dolu(x, y - 1): ry += UST; rh -= UST
        if not dolu(x, y + 1): rh -= ALT
        return rx, ry, rw, rh

    # tek sıra basamak: gövdesi döşeme değil, altı kırık tek resim (basamak_alt_2..4); üstünde aynı kabuk
    BAS, tek = [], set()
    for y in range(1, h - 1):
        x = 1
        while x < w - 1:
            s0 = x
            while x < w - 1 and dolu(x, y) and not dolu(x, y - 1) and not dolu(x, y + 1): x += 1
            if 2 <= x - s0 <= 4 and not dolu(s0 - 1, y) and not dolu(x, y): BAS.append((s0, y, x - s0)); tek |= {(q, y) for q in range(s0, x)}
            x = max(x, s0 + 1)
    bak = [(x, y) for y in range(h) for x in range(w) if (x + 2) * GRID > kx and (x - 1) * GRID < kx + 480 and (y + 2) * GRID > ky and (y - 1) * GRID < ky + 270]
    for x, y in bak:
        if hucre(x, y) == 3:
            ser("back_wall", x * GRID, y * GRID, GRID, GRID, x * GRID, y * GRID)
    for x, y in bak:
        if hucre(x, y) == 3 and hucre(x, y - 1) == 0:
            ser("back_lip", x * GRID, y * GRID - 3.5, GRID, 10, x * GRID, 0)
    for doku, koyu in (("ground_body", False), ("ground_body_dark", True)):
        for x, y in bak:
            if dolu(x, y) and (x, y) not in tek:
                r = renk(x, y, koyu)
                if sum(q[1] for q in r) > 0:
                    a, b, c, d = kirp(x, y, x * GRID, y * GRID, GRID, GRID)
                    if not dolu(x - 1, y): a += YAN; c -= YAN
                    if not dolu(x + 1, y): c -= YAN
                    ser(doku, a, b, c, d, a, b, r)
    for yan, doku in ((-1, "ground_left"), (1, "ground_right")):
        for ek, koyu in (("", False), ("_dark", True)):
            for x, y in bak:
                if dolu(x, y) and not dolu(x + yan, y) and (x, y) not in tek:
                    r = renk(x, y, koyu)
                    if sum(q[1] for q in r) > 0:
                        gen = T[doku].width / K; bx = x * GRID - TASMA if yan < 0 else (x + 1) * GRID + TASMA - gen
                        a, b, c, d = kirp(x, y, bx, y * GRID, gen, GRID); ser(doku + ek, a, b, c, d, 0, b, r)
    for x, y in bak:
        if y < h - 1 and dolu(x, y) and not dolu(x, y + 1) and (x, y) not in tek:
            ser("ground_bottom", x * GRID, (y + 1) * GRID - 10, GRID, 13, x * GRID, 0)
    for ad, x, y in izler: koy(im, soluk(res(S + ad + ".png"), .92), (x - kx) * K, (y - ky) * K)
    im = derinles(im)
    for x, y, n in BAS: koy(im, res(S + f"sahanlik_{n}.png"), (x * GRID - kx) * K - 16, (y * GRID - ky) * K - 2)
    say = 0
    for y in range(1, h):
        x = 0
        while x < w:
            v = hucre(x, y) if dolu(x, y) and not dolu(x, y - 1) and (x, y) not in tek else 0
            if not v:
                x += 1; continue
            s = x
            while x < w and (hucre(x, y) if dolu(x, y) and not dolu(x, y - 1) and (x, y) not in tek else 0) == v:
                x += 1
            ser("ground_cracked" if v == 2 else "ground_top", s * GRID, y * GRID, (x - s) * GRID, 16, s * GRID, 0)
            if not dolu(s - 1, y): koy(im, res(S + f"ground_lip_left_{say % 3 + 1}.png"), (s * GRID - TASMA - kx) * K, (y * GRID - ky) * K)
            if not dolu(x, y): koy(im, res(S + f"ground_lip_right_{say % 3 + 1}.png"), (x * GRID + TASMA - 8.5 - kx) * K, (y * GRID - ky) * K)
            say += 1
    for y in range(1, h):
        for x in range(w):
            if dolu(x, y) and not dolu(x, y - 1):
                if dolu(x - 1, y - 1): koy(im, res(S + f"ground_heap_left_{x % 2 + 1}.png"), (x * GRID - 2 - kx) * K, (y * GRID - 7.25 - ky) * K)
                if dolu(x + 1, y - 1): koy(im, res(S + f"ground_heap_right_{x % 2 + 1}.png"), (x * GRID + GRID + 2 - 21 - kx) * K, (y * GRID - 7.25 - ky) * K)
    return im


# ------------------------------------------------------------ eşya
AYAK = {"kagni_tekeri": (98, 118), "balbal_1": (68, 198), "balbal_2": (50, 172), "ot_2": (28, 23), "ot_3": (43, 31), "ot_5": (71, 25), "ot_4": (18, 45),
        "kul_yigini_1": (84, 21), "kul_yigini_2": (46, 9), "catlak_tas_1": (77, 64), "catlak_tas_2": (58, 40), "catlak_tas_3": (42, 85), "bayrak_direk": (6, 282), "sicrama_tasi": (74, 206), "yikik_cadir": (190, 304), "balbal_3": (60, 160), "balbal_4": (44, 110)}
ISARET = ["......#......", ".....###.....", "....##.##....", "...##...##...", "..##..#..##..", ".##..###..##.", "##..##.##..##", "...##...##...", "..##..#..##..", ".##..###..##.", "......#......", "......#......", ".....###....."]


def esya(im, ad, x, y, kose):
    koy(im, res(S + ad + ".png"), (x - kose[0]) * K - AYAK[ad][0], (y - kose[1]) * K - AYAK[ad][1])


def isaret(im, x, y, kose, sicak=.55):
    """Sıçrama taşının göğsündeki kor işareti (leap_mark.gd)"""
    d = ImageDraw.Draw(im, "RGBA"); ox, oy = (x - kose[0]) * K, (y - 33.5 - kose[1]) * K; h = 2; b = len(ISARET[0]) * h / 2
    kor = tuple(round(255 * (a + (c - a) * sicak / .55)) for a, c in zip((.09, .07, .09), (1.0, .42, .12))) if sicak <= .55 else (255, 219, 115)
    for kat, renk in ((h, (237, 204, 140, 115)), (0, kor + (255,))):
        for r, s in enumerate(ISARET):
            for c, v in enumerate(s):
                if v == "#":
                    d.rectangle((ox - b + c * h, oy - b + r * h + kat, ox - b + c * h + h - 1, oy - b + r * h + kat + h - 1), fill=renk)


# ------------------------------------------------------------ figür (karakterler 8 px/birim çizilir, ekranda yarısı)
def kare(yol, sut, sat, i, kayma, ayna):
    """Kareyi alır, alan ortalamasıyla yarıya indirir (character_body.gdshader). Döner: resim, kökün resimdeki yeri"""
    t = res(P + yol); w, h = t.width // sut, t.height // sat
    f = t.crop((i % sut * w, i // sut * h, i % sut * w + w, i // sut * h + h)); ox, oy = -kayma[0], -kayma[1]
    if ayna: f = f.transpose(Image.FLIP_LEFT_RIGHT); ox = w - ox
    f = f.crop((ox % 2, oy % 2, f.width - (f.width - ox % 2) % 2, f.height - (f.height - oy % 2) % 2))
    kucuk = f.convert("RGBa").resize((f.width // 2, f.height // 2), Image.BOX).convert("RGBA")
    return kucuk, (ox // 2, oy // 2)


def kormos(hal="idle", i=0, sag=False):
    A = {"idle": ("idle", 4, 3, (-202, -344)), "walk": ("walk", 6, 4, (-187, -344)), "attack": ("attack", 4, 4, (-314, -509)), "hurt": ("hurt", 4, 1, (-202, -344))}[hal]
    return kare(f"assets/character/kormos/{A[0]}.png", A[1], A[2], i, A[3], sag)


def kormos_goz(i=0, sag=False):
    return kare("assets/character/kormos/attack_eye_glow.png", 4, 4, i, (-314, -509), sag)


def cirak(hal="run", i=0, sol=False):
    o = json.load(open(P + "design/ui/preview/kul_bozkiri/araclar/kare/kareler.json"))[hal]
    t = res(P + f"design/ui/preview/kul_bozkiri/araclar/kare/cirak_{hal}.png"); f = t.crop((i * o["w"], 0, (i + 1) * o["w"], o["h"])); ox = round(o["ox"])
    if sol: f = f.transpose(Image.FLIP_LEFT_RIGHT); ox = o["w"] - ox
    return f, (ox, round(o["oy"]))


def figur(im, f, x, y, kose):
    koy(im, f[0], (x - kose[0]) * K - f[1][0], (y - kose[1]) * K - f[1][1])


def kuru_ot(im, yerler, kose):
    """GrassField öbekleri rastgele dikilir; burada elle, aynı resimlerle"""
    for ad, x, y in yerler:
        esya(im, ad, x, y, kose)


if __name__ == "__main__" and sys.argv[1:2] == ["dogrula"]:
    ku = (0, 2); s = oda("Steppe1_Fight"); im = arka_plan(ku[0]); im.alpha_composite(zemin(s, ku)); e = bos()
    esya(e, "kul_yigini_1", 232, 240, ku); esya(e, "balbal_1", 168, 208, ku); isaret(e, 168, 208, ku); esya(e, "catlak_tas_1", 120, 208, ku); esya(e, "kagni_tekeri", 300, 208, ku); esya(e, "catlak_tas_1", 448, 240, ku)
    for ad in ("balbal_2",): esya(e, ad, 376, 208, ku)
    im.alpha_composite(e); figur(im, kormos("idle", 0), 330, 208, ku); figur(im, cirak("run", 6), 165, 208, ku); im.alpha_composite(on_ot(ku[0]))
    film = Image.open(sys.argv[2]).convert("RGB"); a = im.convert("RGB")
    k = lambda q: q.resize((640, 360), Image.BOX); f = ImageChops.difference(k(a), k(film)).convert("L"); h = f.histogram()
    print("ortalama fark (0-255):", round(sum(i * v for i, v in enumerate(h)) / sum(h), 1))
    for ad, kutu in (("ova", (270, 215, 355, 270)), ("kaya", (10, 300, 240, 340)), ("heykel 376", (489, 220, 512, 270)), ("gök", (100, 60, 500, 120))):
        ort = lambda q: tuple(round(v) for v in k(q).crop(kutu).resize((1, 1), Image.BOX).getpixel((0, 0)))
        print(f"{ad:12s} kurulan {ort(a)}  film {ort(film)}")
    o = Image.new("RGB", (1920, 2160)); o.paste(a, (0, 0)); o.paste(film, (0, 1080)); o.save(sys.argv[3])
