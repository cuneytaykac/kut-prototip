# Bugünkü resimlerden renk değişimi: bulut ve dağ. Karakterlerin renk tablosu ve sahne ışığı. python boya.py <1|3>  → takımın bulut/dağ dosyaları
import os, sys
from PIL import Image, ImageChops, ImageFilter
import sahne as sh
from renk import rampa, kenar_isigi
ESKI = sh.P + "assets/scenery/steppe/"
hx = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
R = lambda *q: [(a, hx(b)) for a, b in q]
TABLO = {"1": dict(
    bulut=R((0, "#75584c"), (95, "#8b5e48"), (135, "#b56d43"), (175, "#e39352"), (205, "#ffc583"), (255, "#fff0be")),
    ufuk=R((0, "#9c7a60"), (120, "#bd8a64"), (160, "#e2a66c"), (200, "#fbcb8a"), (255, "#fff3c6")),
    dag=R((0, "#232c3a"), (40, "#323a49"), (80, "#4d4a55"), (120, "#8b6b66"), (165, "#cf9a78"), (215, "#ffdc98"), (255, "#fff6cc")), dag_pus=("#f2b682", .62), dag_kenar="#ffe3a0",
    # düşman: gövde kömür ve gece mavisi; en açık tonlar (yüz, sakal, boya, balta ağzı) kemik beyazı
    dusman=R((0, "#05060c"), (30, "#0a0d17"), (62, "#121929"), (96, "#1a2338"), (128, "#222d45"), (158, "#2d3a55"), (178, "#46536c"), (190, "#8f8d8a"), (206, "#e0d3ba"), (255, "#fff8e2")),
    yuz=R((0, "#0a0a12"), (60, "#1a1c28"), (100, "#6a6060"), (135, "#c0ab90"), (165, "#e9d9bb"), (200, "#fff3d6"), (255, "#fffbea")),
    okcu=R((0, "#05060c"), (24, "#0b0d18"), (50, "#151a2a"), (84, "#222b41"), (118, "#2c3850"), (150, "#435069"), (172, "#66718a"), (188, "#c9bca4"), (255, "#fff4d8")),
    murdum=R((0, "#0a060b"), (24, "#1a0f1a"), (50, "#2f1b2b"), (84, "#4b2c40"), (118, "#6a4153"), (150, "#8d6069"), (188, "#d6bda2"), (255, "#fff4d8")),   # yalnız okçunun kumaşı ve sadağı
    domuz=R((0, "#070708"), (34, "#0d0e11"), (62, "#161a20"), (92, "#232b34"), (124, "#33404c"), (150, "#4a5a66"), (172, "#6f7d84"), (188, "#aca291"), (206, "#e4d8c0"), (255, "#fff8e2")),   # yele is karası, gövde kurşun, diş kemik
    pul=((62, 54, 52), (128, 116, 108)), kenar="#ffd584", golge=(58, 26, 34)),
"3": dict(
    bulut=R((0, "#2a5569"), (95, "#305f71"), (135, "#3a6b7a"), (175, "#4a7e89"), (205, "#5f9094"), (255, "#a9b39a")),
    ufuk=R((0, "#25505f"), (120, "#2f606f"), (160, "#3f7280"), (200, "#688f8b"), (255, "#d9c28a")),
    dag=R((0, "#122732"), (40, "#1b3542"), (80, "#2b4853"), (120, "#6a6a58"), (165, "#c7965a"), (215, "#ffd57c"), (255, "#fff2bc")), dag_pus=("#d9b475", .50), dag_kenar="#ffdc8a",
    # düşman: baştan ayağa kemik; zırh kül grisi. Kara yalnız en koyu dilimde (göz çukuru, kayış, çizgi) kalır
    dusman=R((0, "#120e0f"), (15, "#2b2525"), (24, "#67625d"), (36, "#8e8a80"), (52, "#aca692"), (72, "#cbbd99"), (100, "#e0cfa3"), (142, "#f0e1b8"), (190, "#fbeeca"), (255, "#fffaea")),
    yuz=R((0, "#0c090b"), (48, "#1b1516"), (72, "#6d6155"), (100, "#b3a68c"), (135, "#dfd0ac"), (175, "#f6eaca"), (255, "#fffcf0")),
    okcu=R((0, "#120e0f"), (9, "#2b2525"), (17, "#67625d"), (28, "#8e8a80"), (44, "#aca692"), (63, "#cbbd99"), (92, "#e0cfa3"), (134, "#f0e1b8"), (185, "#fbeeca"), (255, "#fffaea")),
    domuz=R((0, "#120e0f"), (9, "#2b2525"), (18, "#67625d"), (30, "#8e8a80"), (46, "#aca692"), (68, "#cbbd99"), (100, "#e0cfa3"), (140, "#f0e1b8"), (190, "#fbeeca"), (255, "#fffaea")),
    pul=((22, 36, 43), (74, 92, 96)), kenar="#ffd272", golge=(16, 30, 38))}


# çırak: al yalnız gömlek, kol, kuşak ve alın bağı. Eldiven, çizme, pantolon orta kahve deri; önlük koyu
CIRAK = dict(al=R((0, "#2c0a14"), (28, "#5c111e"), (52, "#96182a"), (78, "#c6262c"), (108, "#e63c30"), (150, "#ff6a45"), (255, "#ffc394")),
             deri=R((0, "#1c1210"), (18, "#3b2519"), (36, "#5e3d26"), (56, "#805634"), (80, "#a37145"), (120, "#c8935e"), (255, "#f0cf98")),
             onluk=R((0, "#0d0f14"), (30, "#1b1f27"), (52, "#2b303a"), (74, "#3d434d"), (110, "#5a606a"), (255, "#aab0b4")),
             kin=R((0, "#22090d"), (30, "#4a1518"), (60, "#7a2622"), (255, "#c0604a")))


def cirak_kat(ad, im):
    """Tek katmanı kendi tablosuyla boyar; ten, saç, yüz, kılıç ve Kor'a dokunmaz"""
    if ad in ("shirt", "sash"): return rampa(im, CIRAK["al"], kazanc=1.0 if ad == "shirt" else .82)
    if ad in ("boots", "trousers"): return rampa(im, CIRAK["deri"], kazanc=1.0 if ad == "boots" else 1.25)
    if ad == "apron": return rampa(im, CIRAK["onluk"])
    if ad == "scabbard": return rampa(im, CIRAK["kin"])
    if ad in ("arm", "arm_far", "head"):
        import colorsys
        im = im.copy(); p = im.load(); T = {k: [rampa(Image.new("RGBA", (1, 1), (v, v, v, 255)), CIRAK[k]).getpixel((0, 0))[:3] for v in range(256)] for k in ("al", "deri")}
        kut = im.getbbox()
        if not kut: return im
        # kol: kıvrık kol ağzına kadar kumaş, bilekten aşağısı deri. Ayrım bölge bölge: tek tek pikselle bakınca benek kalıyordu
        if ad != "head":
            m = Image.new("L", im.size); q = m.load(); d = Image.new("L", im.size); e = d.load()
            for y in range(kut[1], kut[3]):
                for x in range(kut[0], kut[2]):
                    r, g, b, a = p[x, y]
                    if a < 8: continue
                    h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
                    if v > .22: e[x, y] = 255; q[x, y] = 255 if v < .345 or s > .60 else 0
            m = m.filter(ImageFilter.BoxBlur(7)).load(); d = d.filter(ImageFilter.BoxBlur(7)).load()
        for y in range(kut[1], kut[3]):
            for x in range(kut[0], kut[2]):
                r, g, b, a = p[x, y]
                if a < 8: continue
                h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255); L = round(.299 * r + .587 * g + .114 * b)
                if ad == "head":
                    if (h < .06 or h > .95) and s > .52 and .34 < v < .86: p[x, y] = T["al"][L] + (a,)
                elif v > .60 and s < .62 or v > .5 and s < .5 or s < .2: continue
                else: p[x, y] = (T["deri"][min(255, round(L * 1.35))] if m[x, y] > d[x, y] * .5 else T["al"][L]) + (a,)
    return im


# 3. tasarım: Körmös'ün malzemeleri. Bölgeler duruşun kırpılmış resminde (soldan, üstten; x3 ölçekte okundu) elle çizildi.
# Oyunda katmanlar ayrı (head, body, cloth, weapon): orada poligona gerek kalmaz
_P = lambda x0, y0, *q: [((x - x0) / 3, (y - y0) / 3) for x, y in q]
BOLGE = {
    "idle": dict(demir=[_P(10, 498, (262, 494), (284, 494), (302, 520), (315, 548), (316, 606), (292, 606), (280, 582), (268, 562), (234, 564), (229, 550), (240, 520)), _P(10, 498, (343, 594), (372, 574), (408, 590), (408, 644), (350, 648), (338, 620)),
                        _P(10, 498, (6, 640), (6, 606), (34, 584), (90, 583), (128, 570), (132, 592), (114, 612), (127, 626), (122, 648), (112, 656), (128, 692), (80, 702), (38, 692)), _P(10, 498, (146, 702), (202, 698), (202, 768), (144, 768))], deri=[]),
    "walk": dict(demir=[_P(462, 477, (708, 472), (730, 472), (750, 500), (764, 528), (762, 588), (742, 590), (733, 572), (727, 550), (682, 552), (677, 532), (690, 500)), _P(462, 477, (806, 560), (832, 538), (866, 552), (870, 594), (812, 610), (798, 585)),
                        _P(462, 477, (460, 700), (478, 650), (530, 650), (554, 616), (562, 655), (592, 672), (580, 692), (560, 692), (594, 740), (560, 756), (500, 754), (462, 710)), _P(462, 477, (620, 728), (670, 724), (670, 778), (620, 778))], deri=[]),
    "attack": dict(demir=[_P(953, 393, (1106, 492), (1122, 498), (1138, 520), (1146, 548), (1146, 594), (1128, 602), (1122, 572), (1078, 564), (1075, 545), (1086, 514)), _P(953, 393, (1180, 590), (1212, 566), (1236, 600), (1214, 634), (1184, 634)),
                          _P(953, 393, (1270, 488), (1412, 488), (1412, 642), (1268, 642)), _P(953, 393, (1044, 388), (1084, 388), (1084, 430), (1044, 430))], deri=[]),
    "okcu": dict(demir=[_P(1426, 480, (1628, 474), (1652, 484), (1684, 540), (1684, 612), (1650, 612), (1648, 556), (1586, 556), (1588, 538), (1608, 503))], deri=[_P(1426, 480, (1580, 562), (1650, 562), (1650, 614), (1580, 614)), _P(1426, 480, (1580, 864), (1730, 860), (1730, 916), (1580, 916))]),
}
MALZEME = dict(
    ten=R((0, "#1c1412"), (24, "#4b3a30"), (42, "#8d765c"), (58, "#c6af8a"), (80, "#decba4"), (106, "#ecddb8"), (145, "#f1e4bf"), (175, "#faefd0"), (255, "#fff9e6")),
    demir=R((0, "#1a0f0c"), (16, "#42251a"), (32, "#744228"), (52, "#9f5f35"), (74, "#bd7946"), (100, "#cc8f56"), (128, "#dfae77"), (152, "#f0d2a5"), (178, "#fff1d8"), (255, "#fffaf0")),
    deri=R((0, "#130e0d"), (10, "#2d211a"), (20, "#4d3a2d"), (36, "#6d5440"), (58, "#8b6e54"), (90, "#ab8d6b"), (140, "#c4a784"), (255, "#e4d0ae")))


def malzemele(im, hal):
    """Kırpılmış, çevrilmemiş duruş: her piksel ten, demir ya da deri tablosuyla boyanır"""
    from PIL import ImageDraw
    a = im.getchannel("A"); L = im.convert("L"); dolu = a.point(lambda v: 255 if v > 90 else 0)
    ust = ImageChops.multiply(L, dolu).filter(ImageFilter.BoxBlur(1.5)); alt = dolu.filter(ImageFilter.BoxBlur(1.5)); esik = 74 if hal != "okcu" else 70
    ten = Image.new("L", im.size); ten.putdata([255 if q and u * 255 / max(q, 1) > esik else 0 for u, q in zip(ust.get_flattened_data(), alt.get_flattened_data())]); ten = ten.filter(ImageFilter.MedianFilter(5))
    # elin ve kolun açık pikselleri deri lekesi olmasın: tek tek çok açık piksel hep ten
    ten = ImageChops.lighter(ten, L.point(lambda v: 255 if v > 104 else 0)); r, g, m = im.convert("RGB").split(); mavi = ImageChops.subtract(m, r).point(lambda v: 255 if v > 22 else 0).filter(ImageFilter.MedianFilter(3)); ten = ImageChops.subtract(ten, mavi)
    d = {k: Image.new("L", im.size) for k in ("demir", "deri")}
    for k in d:
        for p in BOLGE[hal][k]: ImageDraw.Draw(d[k]).polygon(p, fill=255)
    q = Image.composite(rampa(im, MALZEME["ten"]), rampa(im, MALZEME["deri"]), ten); q = Image.composite(rampa(im, MALZEME["deri"], kazanc=.80 if hal == "okcu" else 1), q, d["deri"]); q = Image.composite(rampa(im, MALZEME["demir"], kazanc=1.25 if hal == "okcu" else 1.0), q, d["demir"]); q.putalpha(a); return q


def isikla(f, no, sol=None, guc=1.0, kalin=2):
    """Güneş arkada: çepeçevre ince altın hat, güneşe bakan yanda ve üstte tam. sol: güneş figürün solunda mı"""
    im, kok = f; k = hx(TABLO[no]["kenar"]); d = -2 if not sol else 2
    im = kenar_isigi(im, k, kalin=1, yon=(d, 2), cevre=.38 * guc, guc=.92 * guc)
    return im, kok


def dag_boya(ad, no):
    t = TABLO[no]; im = rampa(Image.open(ESKI + ad + ".png").convert("RGBA"), t["dag"])
    if ad == "mountain":
        a = im.getchannel("A"); c, g = hx(t["dag_pus"][0]), t["dag_pus"][1]; m = Image.new("L", im.size)
        m.putdata([round(255 * g * max(0, (y / im.height - .30) / .70) ** 1.25) for y in range(im.height) for _ in range(im.width)])
        q = Image.composite(Image.new("RGB", im.size, c), im.convert("RGB"), m).convert("RGBA"); q.putalpha(a)
        im = kenar_isigi(q, hx(t["dag_kenar"]), kalin=1, yon=(0, 2), cevre=.55, guc=.95)
    return im


if __name__ == "__main__":
    no = sys.argv[1]; t = TABLO[no]; C = sh.S
    rampa(Image.open(ESKI + "clouds.png").convert("RGBA"), t["bulut"]).save(C + "clouds.png")
    rampa(Image.open(ESKI + "clouds_low.png").convert("RGBA"), t["ufuk"]).save(C + "clouds_low.png")
    for ad in ("mountain", "mountain_light", "mountain_dim"): dag_boya(ad, no).save(C + ad + ".png")
    g = Image.open(ESKI + "mountain_glow.png").convert("RGBA"); q = Image.new("RGBA", g.size, (255, 226, 150, 255)); q.putalpha(g.getchannel("A")); q.save(C + "mountain_glow.png")
