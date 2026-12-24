# Düşmanlara üç renk denemesi. Her piksel bir malzemeye ayrılır (ten, zırh, deri, demir, kuşak, kemik), her malzeme kendi rampasını alır.
# Asıl resimler değişmez. python dusman.py → ../katman/kr_<renk>_<duruş>.png ve kr.json (ayak noktaları)
import json, math, os, sys
os.environ.setdefault("KUT_NO", "3")
from PIL import Image, ImageChops, ImageDraw, ImageFilter
from sahne import kare
from renk import rampa
from boya import BOLGE, hx, cirak_kat
import cirak as ck
CIK = os.path.dirname(os.path.abspath(__file__)) + "/../katman/"
KA = {"idle": ("kormos/idle", 4, 3, (-202, -344), 0), "walk": ("kormos/walk", 6, 4, (-187, -344), 6), "attack": ("kormos/attack", 4, 4, (-314, -509), 5), "okcu": ("kormos_archer/idle", 4, 2, (-266, -344), 0), "domuz": ("domuz/body", 8, 9, (-230, -343), 36)}
_P = lambda x0, y0, *q: [((x - x0) / 3, (y - y0) / 3) for x, y in q]
I, Y, A_, O, D = (10, 398), (457, 377), (943, 293), (1411, 380), (1768, 494)
# açık bırakılan göğüs ve uyluk zırhla, deriyle kapanır (kırpılmış duruşta, x3 ölçekte okundu)
GOGUS = {"idle": [_P(*I, (222, 514), (264, 506), (316, 508), (340, 540), (334, 628), (228, 626), (234, 588), (216, 552))], "walk": [_P(*Y, (662, 500), (712, 490), (764, 500), (812, 545), (808, 610), (694, 610), (700, 580), (658, 545))],
         "attack": [_P(*A_, (1016, 488), (1066, 480), (1140, 500), (1142, 616), (1016, 616), (1026, 560))], "okcu": [_P(*O, (1566, 520), (1600, 512), (1672, 512), (1690, 530), (1672, 628), (1586, 628), (1574, 570))]}
UYLUK = {"idle": [_P(*I, (244, 640), (164, 700), (160, 772), (240, 776), (250, 690)), _P(*I, (294, 655), (336, 655), (360, 690), (386, 776), (312, 780), (296, 720))], "walk": [_P(*Y, (708, 640), (616, 700), (614, 750), (674, 770), (728, 690)), _P(*Y, (740, 650), (822, 645), (830, 776), (742, 778), (738, 700))],
         "attack": [_P(*A_, (1016, 640), (940, 705), (940, 760), (1006, 768), (1042, 680)), _P(*A_, (1080, 655), (1144, 655), (1182, 780), (1116, 786), (1086, 720))], "okcu": [_P(*O, (1562, 660), (1618, 690), (1608, 775), (1556, 770)), _P(*O, (1636, 690), (1690, 670), (1706, 785), (1650, 785))]}
YUZLUK = _P(*D, (1836, 640), (1888, 628), (1938, 672), (1936, 742), (1862, 752), (1820, 724))
R = lambda *q: [(a, hx(b)) for a, b in q]
RENK = {
    # 1 · Kül ve kemik: ten kül grisi, çukuru isli; gövde koyu deri ve paslı demir
    "kul": dict(k=.86, ten=R((0, "#1d1b1b"), (40, "#35322f"), (70, "#5a564f"), (100, "#827c71"), (135, "#a89f8e"), (170, "#cbbfa6"), (255, "#efe3c6")), catlak=(38, 34, 32),
                deri=R((0, "#17120f"), (20, "#2a1f19"), (45, "#443227"), (75, "#604635"), (110, "#7e5e46"), (160, "#a07d5d"), (255, "#d2b48c")),
                demir=R((0, "#1b110e"), (22, "#3c2218"), (48, "#693923"), (80, "#94552f"), (115, "#b57644"), (150, "#cf9d68"), (190, "#ead0a2"), (255, "#fff3d8")),
                zirh=R((0, "#1a100d"), (40, "#38211a"), (80, "#5c3524"), (120, "#7f4c30"), (160, "#a06a42"), (255, "#d5a470")),
                kusak=R((0, "#201d1c"), (50, "#3b3734"), (90, "#5f5a53"), (255, "#a49b8a")), kil=R((0, "#17130f"), (30, "#2c231c"), (62, "#4a3a2e"), (100, "#6f5a47"), (140, "#97806a"), (185, "#cbb798"), (255, "#fff4da"))),
    # 2 · Aşı boyası: ten kızıl-kahve toprakla boyalı; kuşak kemik rengi, demir paslı
    "asi": dict(ten=R((0, "#210e0b"), (40, "#431b12"), (70, "#6d2d1b"), (100, "#94432a"), (135, "#b65f3c"), (170, "#d38558"), (255, "#f6c596")), catlak=(52, 20, 14),
                deri=R((0, "#17100e"), (20, "#2b1b16"), (45, "#442a20"), (75, "#5f3c2c"), (110, "#7d523b"), (160, "#a37452"), (255, "#d4a97e")),
                demir=R((0, "#17120f"), (22, "#33231b"), (48, "#573a2a"), (80, "#7d5338"), (115, "#a1744e"), (150, "#c39d72"), (190, "#e6cfa4"), (255, "#fff3d8")),
                zirh=R((0, "#190f0c"), (40, "#33201a"), (80, "#523327"), (120, "#734a37"), (160, "#94664b"), (255, "#cc9f78")),
                kusak=R((0, "#4c3a2c"), (50, "#8c7558"), (90, "#c2a981"), (255, "#f1dfb8")), kil=R((0, "#1b0d0a"), (30, "#3a1811"), (62, "#602818"), (100, "#883e26"), (140, "#ae6040"), (185, "#d8a677"), (255, "#fff0d0"))),
    # 3 · Mürdüm: altın ışığın tam karşıtı mor; morarmış ölü teni, mürdüm deri, soğuk demir
    "murdum": dict(ten=R((0, "#201825"), (40, "#3b2c41"), (70, "#5a4660"), (100, "#7c667f"), (135, "#9c889a"), (170, "#c0afb8"), (255, "#f3e2dc")), catlak=(48, 32, 56),
                   deri=R((0, "#18111b"), (20, "#2b1e30"), (45, "#432f48"), (75, "#5c435f"), (110, "#785c78"), (160, "#987e93"), (255, "#cab4bc")),
                   demir=R((0, "#1b161f"), (22, "#332a36"), (48, "#504552"), (80, "#71656e"), (115, "#9b8a8f"), (150, "#c2b2ab"), (190, "#e8dac6"), (255, "#fff7e4")),
                   zirh=R((0, "#19111c"), (40, "#322438"), (80, "#4e3953"), (120, "#694f6d"), (160, "#836981"), (255, "#baa1ae")),
                   kusak=R((0, "#4a392f"), (50, "#87705a"), (90, "#bba585"), (255, "#efdfbd")), kil=R((0, "#19111c"), (30, "#322438"), (62, "#4e3a53"), (100, "#6f5571"), (140, "#91788e"), (185, "#c9b0b5"), (255, "#fff3e0")))}

_ten = R((0, "#15121d"), (40, "#29263b"), (70, "#3d3853"), (100, "#565069"), (135, "#72687f"), (170, "#938592"), (255, "#d2beb6"))
_govde = dict(ten=_ten, catlak=(24, 20, 34), deri=R((0, "#120f14"), (20, "#201b22"), (45, "#322a33"), (75, "#4a3d45"), (110, "#665459"), (160, "#8a7470"), (255, "#c2aa9a")), demir=RENK["asi"]["demir"], zirh=R((0, "#150f0f"), (40, "#2c1f1c"), (80, "#48322a"), (120, "#68493a"), (160, "#8a6650"), (255, "#c79f7e")), kusak=R((0, "#3f3630"), (50, "#7b6c5a"), (90, "#b3a184"), (255, "#ecdcb9")))
KEMIK = R((0, "#2a2320"), (30, "#5a4c40"), (60, "#8d7b64"), (95, "#bda985"), (140, "#e2d1a9"), (255, "#fff6df"))
KECE = R((0, "#4a3d2d"), (16, "#8d7a5a"), (32, "#c0aa80"), (52, "#e4d1a4"), (78, "#f8ebc6"), (255, "#fffae6"))
RENK["uyum"] = dict(idle=_govde, walk=_govde, attack=_govde,
    okcu={**_govde, "acik": KECE, "deri": R((0, "#120d0c"), (20, "#1f1613"), (45, "#33241d"), (75, "#4a362b"), (110, "#66503f"), (160, "#8c725b"), (255, "#c4a78a")), "kusak": R((0, "#1f1a26"), (50, "#3a3243"), (90, "#5a4f60"), (255, "#a898a0"))},
    domuz=dict(demir=RENK["asi"]["demir"], kil=R((0, "#0f0d11"), (30, "#1d191e"), (62, "#2f2829"), (100, "#473b39"), (140, "#64534d"), (178, "#9a8876"), (200, "#e6d6b4"), (255, "#fff6df"))))
GOZ = {"idle": [(82, 24), (83, 24), (83, 25), (84, 25)], "walk": [(82, 25), (83, 25), (83, 26), (84, 26)], "attack": [(48, 54), (49, 54), (49, 55), (50, 55)], "okcu": [(61, 26), (62, 26), (62, 27), (63, 27)], "domuz": [(40, 68), (41, 68), (42, 69), (41, 69), (42, 70)]}
YUZ_K = {"idle": [[(76, 21), (93, 21), (95, 37), (87, 41), (77, 38)]], "walk": [[(73, 22), (91, 22), (93, 38), (84, 42), (74, 38)]], "attack": [[(41, 51), (61, 51), (62, 67), (54, 74), (43, 70)]]}
KOL = {"okcu": [[(79, 46), (90, 39), (101, 46), (104, 62), (103, 78), (88, 80), (83, 62)], [(50, 46), (60, 45), (57, 62), (53, 78), (46, 76)]]}
KOLTUK = {"okcu": [[(80, 48), (90, 50), (91, 70), (86, 79), (80, 72)]]}
KUKULA = {"okcu": [[(70, -2), (76, 0), (82, 12), (87, 18), (87, 47), (79, 47), (79, 25), (54, 24), (53, 18), (60, 14), (66, 0)]]}
renk_ = lambda r, hal: RENK[r].get(hal, RENK[r])


def _hash(x, y, s=0):
    h = (x * 374761393 + y * 668265263 + s * 2147483629) & 0xffffffff; h = ((h ^ h >> 13) * 1274126177) & 0xffffffff; return ((h ^ h >> 16) & 0xffff) / 65535


def _catlak(w, h, g=9, s=3):
    """Kuru ten çatlağı: ince, kesik hücre sınırları"""
    m = Image.new("L", (w, h)); p = m.load()
    for y in range(h):
        for x in range(w):
            X, Y_ = x / g, y / g; a = b = 9e9
            for j in (-1, 0, 1):
                for i in (-1, 0, 1):
                    u, v = int(X) + i, int(Y_) + j; d = (X - u - _hash(u, v, s)) ** 2 + (Y_ - v - _hash(u, v, s + 1)) ** 2
                    if d < a: a, b = d, a
                    elif d < b: b = d
            if b ** .5 - a ** .5 < .075 and _hash(int(X * .7), int(Y_ * .7), s + 2) > .45: p[x, y] = 255
    return m


def _maske(boy, *pp):
    m = Image.new("L", boy); d = ImageDraw.Draw(m)
    for P in pp:
        for q in P: d.polygon(q, fill=255)
    return m


def boya_kormos(im, hal, C):
    a = im.getchannel("A"); L = im.convert("L"); w, h = im.size; dolu = a.point(lambda v: 255 if v > 90 else 0)
    ust = ImageChops.multiply(L, dolu).filter(ImageFilter.BoxBlur(1.5)); alt = dolu.filter(ImageFilter.BoxBlur(1.5)); esik = 74 if hal != "okcu" else 70
    ten = Image.new("L", im.size); ten.putdata([255 if q and u * 255 / max(q, 1) > esik else 0 for u, q in zip(ust.get_flattened_data(), alt.get_flattened_data())]); ten = ten.filter(ImageFilter.MedianFilter(5)); ten = ImageChops.lighter(ten, L.point(lambda v: 255 if v > 104 else 0))
    r, g, b = im.convert("RGB").split(); mavi = ImageChops.subtract(b, r).point(lambda v: 255 if v > 22 else 0).filter(ImageFilter.MedianFilter(3)); ten = ImageChops.subtract(ten, mavi)
    demir = _maske(im.size, BOLGE[hal]["demir"]); kayis = _maske(im.size, BOLGE[hal]["deri"]); gog = ImageChops.multiply(_maske(im.size, GOGUS[hal]), ten); uy = ImageChops.multiply(_maske(im.size, UYLUK[hal]), ten)
    k_ = C.get("k", 1); q = rampa(im, C["deri"], kazanc=.92 * k_); q = Image.composite(rampa(im, C["ten"], kazanc=.84), q, ten)
    # kuru çatlak: yalnız çıplak tende
    c = ImageChops.multiply(ImageChops.multiply(_catlak(w, h), ten), L.point(lambda v: 170 if v > 110 else 0)); q = Image.composite(Image.new("RGBA", im.size, C["catlak"] + (255,)), q, c.point(lambda v: round(v * .75)))
    # göğüs: üst üste binen dar demir pullar (okçuda dikişli deri yelek)
    z = rampa(im, C["zirh"] if hal != "okcu" else C["deri"], kazanc=(.70 if hal != "okcu" else .54) * k_); p = z.load(); T = C["zirh" if hal != "okcu" else "deri"]
    for y in range(h):
        for x in range(w):
            if hal != "okcu": u, v = x % 4, y % 7; k = (1.26, 1.16, 1.06, .98, .90, .80, .60)[v] * (.80 if u == 0 else 1.08 if u == 1 else 1.0)
            else: k = .58 if (x + y) % 9 == 0 or (x - y) % 9 == 0 else 1.18 if (x + y) % 9 == 1 or (x - y) % 9 == 1 else 1.0
            R_, G_, B_, a_ = p[x, y]; p[x, y] = (min(255, round(R_ * k)), min(255, round(G_ * k)), min(255, round(B_ * k)), a_)
    q = Image.composite(z, q, gog)
    q = Image.composite(rampa(im, C["deri"], kazanc=.46 * k_), q, uy); q = Image.composite(rampa(im, C["kusak"], kazanc=1.1), q, mavi); q = Image.composite(rampa(im, C["deri"], kazanc=.9), q, kayis)
    if hal != "okcu": q = Image.composite(rampa(im, C["demir"], kazanc=.86 * k_), q, demir)
    else: q = Image.composite(rampa(im, C["demir"], kazanc=1.10), q, demir)
    if C.get("acik"):
        ac = rampa(im, C["acik"], kazanc=1.0); q = Image.composite(ac, q, _maske(im.size, KUKULA[hal]))
        v = rampa(im.convert("RGB").filter(ImageFilter.GaussianBlur(3.2)).convert("RGBA"), C["acik"], kazanc=.40); pv = v.load(); gog = ImageChops.lighter(gog, ImageChops.multiply(_maske(im.size, KOL[hal]), ten)); kt = ImageChops.subtract(ImageChops.multiply(_maske(im.size, KOLTUK[hal]), a), gog); gog = ImageChops.lighter(gog, kt); kt = kt.load(); gm = gog.filter(ImageFilter.MinFilter(3)).load(); ga = gog.load()
        for y in range(h):
            for x in range(w):
                if not ga[x, y]: continue
                kk = .92 if kt[x, y] else .58 if not gm[x, y] else .74 if y % 9 == 4 else 1.10 if y % 9 == 5 else 1.0
                R_, G_, B_, a_ = pv[x, y]; pv[x, y] = (min(255, round(R_ * kk)), min(255, round(G_ * kk)), min(255, round(B_ * kk)), 255)
        q = Image.composite(v, q, gog)
    elif hal in YUZ_K and C["ten"] is _ten: q = Image.composite(rampa(im, KEMIK, kazanc=1.0), q, _maske(im.size, YUZ_K[hal]))
    if C["ten"] is _ten: _goz(q, hal)
    q.putalpha(a); return q


def _goz(q, hal):
    p = q.load()
    for n, (x, y) in enumerate(GOZ[hal]): p[round(x), round(y)] = ((168, 240, 226) if n == 1 else (72, 178, 170)) + (255,)


def boya_domuz(im, C):
    a = im.getchannel("A"); q = rampa(im, C["kil"], kazanc=.80); q = Image.composite(rampa(im, C["demir"], kazanc=1.1), q, _maske(im.size, [YUZLUK])); "ten" in C or _goz(q, "domuz"); q.putalpha(a); return q


def dusman(hal, renk):
    y, a, b, k, i = KA[hal]; im, kok = kare(f"assets/character/{y}.png", a, b, i, k, False); kt = im.getbbox(); f = im.crop(kt)
    return (boya_domuz(f, renk_(renk, hal)) if hal == "domuz" else boya_kormos(f, hal, renk_(renk, hal))), (kok[0] - kt[0], kok[1] - kt[1])


if __name__ == "__main__":
    J = {}
    g = kare("assets/character/kormos/attack_eye_glow.png", 4, 4, 5, (-314, -509), False); b = g[0].getbbox(); J["goz_attack"] = ((b[0] + b[2]) / 2 - g[1][0], (b[1] + b[3]) / 2 - g[1][1]); J["goz_domuz"] = (-70.8, -64.2)
    for r in RENK:
        for hal in KA: q, k = dusman(hal, r); q.save(f"{CIK}kr_{r}_{hal}.png"); J[f"kr_{r}_{hal}"] = k
    for ad, hr, i in (("cirak_vur", "attack_1", 3), ("cirak_dur", "idle", 0), ("cirak_kos", "run", 6), ("cirak_dus", "jump_fall", 2), ("cirak_zipla", "jump_rise", 3)):
        q, k = ck.cirak(hr, i, False, None, cirak_kat); b = q.getbbox(); q.crop(b).save(f"{CIK}{ad}.png"); J[ad] = (k[0] - b[0], k[1] - b[1])
    json.dump(J, open(CIK + "kr.json", "w")); print(J)
    if len(sys.argv) > 1:
        o = Image.new("RGB", (1900, 1560), (188, 158, 98)); yy = 510
        for r in RENK:
            x = 10
            for hal in KA: f = Image.open(f"{CIK}kr_{r}_{hal}.png"); f = f.resize((f.width * 2, f.height * 2), 0); o.paste(f, (x, yy - f.height), f); x += f.width + 14
            f = Image.open(CIK + "cirak_vur.png"); f = f.resize((f.width * 2, f.height * 2), 0); o.paste(f, (x, yy - f.height), f); yy += 520
        o.save(sys.argv[1])
