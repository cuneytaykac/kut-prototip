"""Okçu'nun börkünü ve sadağını işaretler: o piksellerin saydamlığı 255 yerine 254 olur, rengi değişmez.
Gölgelendirici (character_body, cap_bone) işaretli pikseli kemik rengine çevirir; cap_bone = 0 iken eski hâli birebir.
Kalıp idle'ın ilk karesinden; her karede yeri ve açısı aranır. python -B okcu_isaret.py"""
import os, sys
sys.argv = [sys.argv[0], "1"]
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageStat
import karakter_al as k
BORK = [(262, 3), (276, 3), (281, 12), (285, 22), (288, 34), (295, 40), (297, 52), (296, 53), (236, 53), (235, 42), (244, 37), (250, 28), (256, 15)]
# sadak her duruşta başka açıdan çizilmiş: (sayfa, sütun, satır, kare, çevresi)
SADAKLAR = [("idle", 4, 2, 0, [(312, 56), (321, 54), (321, 32), (328, 29), (341, 30), (344, 38), (354, 39), (356, 56), (340, 66), (339, 73), (332, 84), (326, 91), (318, 83), (309, 78), (309, 66)]),
    ("walk", 7, 4, 0, [(322, 76), (324, 66), (331, 58), (334, 55), (334, 38), (338, 33), (350, 34), (354, 27), (362, 27), (363, 42), (366, 46), (366, 54), (358, 61), (350, 66), (349, 74), (338, 94), (332, 92), (326, 84)]),
    ("attack", 6, 4, 4, [(366, 224), (370, 214), (383, 214), (388, 216), (388, 204), (395, 197), (402, 194), (410, 198), (415, 203), (413, 212), (407, 221), (398, 224), (397, 232), (390, 243), (381, 256), (378, 250), (372, 243), (364, 240)]),
    ("attack", 6, 4, 6, [(354, 232), (357, 220), (370, 220), (370, 208), (376, 200), (383, 198), (393, 201), (396, 206), (391, 220), (385, 226), (386, 236), (380, 252), (370, 285), (356, 285), (355, 270), (350, 255), (350, 245)]),
    ("attack", 6, 4, 8, [(334, 300), (337, 290), (341, 288), (338, 272), (341, 259), (350, 257), (360, 263), (368, 263), (375, 268), (372, 282), (364, 290), (362, 298), (362, 310), (356, 330), (346, 338), (340, 325), (335, 310)]),
    ("attack", 6, 4, 10, [(346, 302), (350, 292), (358, 290), (356, 272), (361, 263), (370, 260), (376, 266), (384, 268), (392, 276), (390, 285), (384, 293), (376, 298), (377, 306), (370, 322), (362, 340), (356, 342), (357, 325), (354, 312)]),
    ("attack", 6, 4, 14, [(380, 292), (384, 280), (390, 276), (396, 277), (399, 286), (404, 292), (403, 302), (398, 310), (384, 310), (380, 302)]),
    ("attack", 6, 4, 17, [(333, 300), (335, 286), (342, 283), (340, 262), (347, 251), (356, 252), (362, 258), (371, 257), (380, 260), (385, 268), (380, 282), (377, 288), (377, 294), (384, 304), (378, 304), (368, 302), (360, 306), (354, 304), (346, 297)]),
    ("attack", 6, 4, 19, [(318, 238), (321, 227), (327, 224), (326, 200), (330, 195), (344, 197), (352, 200), (358, 200), (360, 208), (358, 217), (350, 224), (349, 236), (346, 252), (343, 272), (338, 266), (330, 256), (322, 250)])]
# elin ya da kolun örttüğü duruşlar kalıba uymaz: bu karelerin çevresi tek tek
ELLE = {("attack", 2): [(378, 232), (384, 219), (392, 216), (398, 214), (406, 206), (416, 204), (419, 212), (417, 221), (408, 226), (399, 228), (398, 238), (391, 248), (386, 244), (378, 240)],
    ("attack", 11): [(358, 291), (364, 284), (361, 275), (365, 265), (373, 263), (379, 268), (380, 274), (386, 272), (394, 278), (394, 287), (388, 296), (378, 297), (374, 302), (366, 297)],
    ("attack", 12): [(378, 292), (382, 282), (389, 278), (391, 285), (394, 289), (400, 283), (400, 296), (398, 304), (393, 310), (386, 309), (381, 306), (379, 300)],
    ("attack", 16): [(370, 286), (372, 275), (379, 268), (384, 271), (384, 278), (391, 279), (392, 286), (389, 298), (385, 307), (378, 309), (370, 303), (366, 300), (372, 294)],
    ("attack", 20): [(338, 232), (347, 226), (350, 214), (357, 208), (357, 194), (363, 187), (376, 187), (379, 196), (388, 195), (390, 204), (387, 214), (378, 222), (373, 226), (370, 240), (367, 250), (362, 246), (352, 240), (344, 240)],
    ("hurt", 1): [(340, 82), (349, 76), (352, 66), (358, 64), (364, 60), (364, 48), (369, 39), (379, 38), (383, 44), (382, 52), (390, 48), (397, 52), (397, 62), (390, 72), (383, 76), (379, 84), (371, 98), (366, 90), (354, 86), (346, 88)],
    ("attack_arms", 4): [(299, 113), (304, 108), (303, 97), (308, 87), (317, 85), (323, 91), (323, 97), (331, 93), (338, 99), (338, 107), (332, 117), (322, 120), (318, 126), (308, 120)],
    ("attack_arms", 9): [(312, 98), (317, 87), (324, 80), (329, 83), (329, 90), (334, 90), (336, 97), (333, 110), (327, 121), (318, 122), (310, 116), (306, 113), (315, 106)]}
BAS_K, ESIK = (230, 0, 302, 90), 30
SAYFA = [("idle", 4, 2), ("walk", 7, 4), ("attack", 6, 4), ("hurt", 4, 1), ("attack_arms", 5, 2)]


def gri(im): s = Image.new("RGBA", im.size, (150, 150, 150, 255)); s.alpha_composite(im); return s.convert("L")
def kalip(ilk, kutu, sekil, aci, pay=10, tam=True):
    """Kalıbın döndürülmüş grisi, maskesi ve boyanacak bölgesi (pay: dönünce taşmasın)"""
    q = (kutu[0] - pay, kutu[1] - pay, kutu[2] + pay, kutu[3] + pay); g = ilk.crop(q); s = Image.new("L", g.size); ImageDraw.Draw(s).polygon([(x - q[0], y - q[1]) for x, y in sekil], fill=255)
    m = Image.new("L", g.size); m.paste(255, (pay, pay, g.width - pay, g.height - pay)); m = ImageChops.multiply(m, g.getchannel("A").point(lambda v: 255 if v else 0)); d = lambda i: i.rotate(aci, Image.NEAREST)
    return gri(d(g)), d(m), d(s)


def ara(kare, K, pencere, n=4):
    """(hata, x, y, açı): önce dörtte bir boyda, sonra tam boyda"""
    G = gri(kare); g = G.resize((G.width // n, G.height // n), Image.BOX); aday = []
    for a, (t, m, _) in K.items():
        T, M = t.resize((t.width // n, t.height // n), Image.BOX), m.resize((m.width // n, m.height // n), Image.BOX).point(lambda v: 255 if v > 127 else 0); en = []
        for y in range(pencere[1] // n, min(pencere[3] // n, g.height - T.height) + 1):
            for x in range(pencere[0] // n, min(pencere[2] // n, g.width - T.width) + 1): en.append((ImageStat.Stat(ImageChops.difference(g.crop((x, y, x + T.width, y + T.height)), T), M).mean[0], x * n, y * n, a))
        aday += sorted(en)[:2]
    en = (1e9,)
    for _, X, Y, a in sorted(aday)[:7]:
        t, m, _ = K[a]
        for y in range(Y - 4, Y + 5):
            for x in range(X - 4, X + 5):
                e = ImageStat.Stat(ImageChops.difference(G.crop((x, y, x + t.width, y + t.height)), t), m).mean[0]
                if e < en[0]: en = (e, x, y, a)
    return en


def calis():
    d = k.ac("kormos_archer/idle"); ilk = d.crop((0, 0, 404, 346)); acilar = (0, 6, -6, 12, -12, 18, -18)
    B = {a: kalip(ilk, BAS_K, BORK, a) for a in acilar}; Q = {}
    for n, (sy, ka, kb, kare, sekil) in enumerate(SADAKLAR):
        y = k.ac(f"kormos_archer/{sy}"); f = y.crop(dict(k.hucreler(y, ka, kb))[kare]); xs, ys = zip(*sekil)
        for a in (0, 6, -6, 12, -12): Q[(n, a)] = kalip(f, (min(xs) - 2, min(ys) - 2, max(xs) + 2, max(ys) + 2), sekil, a)
    KULAH = {a: kalip(ilk, BAS_K, [(262, 4), (276, 4), (285, 22), (288, 34), (293, 44), (240, 44), (246, 34), (256, 15)], a)[2] for a in acilar}; rapor = []
    for ad, a, b in SAYFA:
        ham = k.ac(f"kormos_archer/{ad}"); yol = k.YENI + f"kormos_archer/{ad}.png"; boyali = Image.open(yol).convert("RGBA"); M = Image.new("L", ham.size)
        for i, kut in k.hucreler(ham, a, b):
            f = ham.crop(kut); bb = f.getbbox()
            if not bb: continue
            e, x, y, ac = ara(f, B, (bb[0] - 12, bb[1] - 12, bb[2] - 60, bb[1] + round((bb[3] - bb[1]) * (.12 if ad == "attack" and 10 <= i <= 16 else .5)))); m = Image.new("L", f.size); m.paste(B[ac][2], (x, y), B[ac][2])
            # külahın kenarı kalıptan 4 piksel taşabilir: çevresindeki koyu pikseller de börktür (bandın altı hariç)
            u = KULAH[ac].filter(ImageFilter.MaxFilter(9)); g = gri(f).crop((x, y, x + u.width, y + u.height)).point(lambda v: 255 if v < 92 else 0); m.paste(255, (x, y), ImageChops.multiply(u, g))
            # sadak başın sağ altında; kol önündeyse eşleşmez, boyanmaz
            if (ad, i) in ELLE:
                q = Image.new("L", f.size); ImageDraw.Draw(q).polygon(ELLE[(ad, i)], fill=255); ys = [v for _, v in ELLE[(ad, i)]]; g = gri(f).point(lambda v: 255 if v < 112 else 0); g.paste(255, (0, 0, g.width, (min(ys) + max(ys)) // 2)); m.paste(255, (0, 0), ImageChops.multiply(q, g)); e2, a2 = 0, "elle"
            else:
                e2, x2, y2, a2 = ara(f, Q, (x + 40, y - 20, x + 135, y + 95))
            if e2 < ESIK and a2 != "elle":       # gövdenin açık teni sadağa karışmasın: alt yarıda yalnız koyu pikseller
                q = Q[a2][2].copy(); g = gri(f).crop((x2, y2, x2 + q.width, y2 + q.height)).point(lambda v: 255 if v < 112 else 0); g.paste(255, (0, 0, g.width, g.height // 2)); m.paste(255, (x2, y2), ImageChops.multiply(q, g))
            rapor.append(f"{ad}{i}:{e:.0f}/{ac} {'S' if e2 < ESIK else '-'}{e2:.0f}/{a2}"); M.paste(m, kut[:2])
        dolu = boyali.getchannel("A").point(lambda v: 255 if v == 255 or v == 254 else 0); M = ImageChops.multiply(M, dolu).point(lambda v: 1 if v > 127 else 0)
        alfa = boyali.getchannel("A").point(lambda v: 255 if v == 254 else v); boyali.putalpha(ImageChops.subtract(alfa, M)); boyali.save(yol, optimize=True)
    print(" ".join(rapor))


calis()
