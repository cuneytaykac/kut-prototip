"""Kül tek aile: ılık, biraz koyu gri. Altın ışıkta beyaz kül kar gibi okunuyordu.
ilik(im): resimdeki soluk külü bu aileye çeker · tahta(im, tohum): sahanlığın üst yüzü ince ışık hattı + düzensiz kül öbekleri"""
import random
from PIL import Image
BASAMAK = [(135, (112, 93, 80)), (152, (124, 104, 88)), (170, (140, 118, 98)), (188, (156, 132, 107)), (206, (174, 147, 116)), (224, (192, 162, 125)), (245, (208, 175, 133))]
SICRAMA = [f"leap_{t}_{i}" for t in ("bow", "tree") for i in (1, 2, 3)]; YENI_SICRAMA = [f"leap_{t}_{i}" for t in ("tree_b", "tree_c", "bow_b") for i in (1, 2, 3)]
KULLU = ["catlak_tas_1", "catlak_tas_2", "catlak_tas_3", "bayrak_direk", "ground_heap_left_1", "ground_heap_left_2", "ground_heap_right_1", "ground_heap_right_2", "ground_top", "ground_lip_left_1", "ground_lip_left_2", "ground_lip_left_3", "ground_lip_right_1", "ground_lip_right_2",
         "ground_lip_right_3", "kagni_tekeri", "koz", "kul_yigini_1", "kul_yigini_2", *SICRAMA, "siper", "sahanlik_2", "sahanlik_3", "sahanlik_4", "kasa", "odun", "agil"]        # sıra değişmez, yeni ad sona: sahanlığın kül öbekleri sıra numarasından tohum alır
ac = lambda c: .299 * c[0] + .587 * c[1] + .114 * c[2]


def ton(l):
    for (a, p), (b, q) in zip(BASAMAK, BASAMAK[1:]):
        if l <= b: t = max(0, (l - a) / (b - a)); return tuple(round(x + (y - x) * t) for x, y in zip(p, q))
    return BASAMAK[-1][1]


def kul_mu(c): return c[3] > 0 and min(c[:3]) > 122 and max(c[:3]) - min(c[:3]) < 56 and ac(c) < 238
def ilik(im):
    im = im.copy(); im.putdata([(*ton(ac(c)), c[3]) if kul_mu(c) else c for c in im.get_flattened_data()]); return im


def tahta(im, tohum):
    im = im.copy(); p = im.load(); W, H = im.size; r = random.Random(tohum); ISIK, ISIK2, YUZ, YUZ2 = (255, 222, 160), (214, 168, 114), (170, 128, 88), (150, 110, 77)
    ust = []
    for x in range(W):          # tahtanın üstü: krem bandın ilk satırı; öbeğin altında kalıyorsa bandın kendisi
        s = [y for y in range(min(H, 16)) if p[x, y][3] and max(p[x, y][:3]) > 236]; ust.append(s[0] if s else None)
        for k, y in enumerate(s): p[x, y] = (*(ISIK if k == 0 else ISIK2 if k == 1 else YUZ if k < 3 + (x // 7) % 2 else YUZ2), 255)
    # kül: eni, kalınlığı ve arası düzensiz öbekler; tahtanın yarısı açık kalır
    x = r.randint(2, 18)
    while x < W - 14:
        en = r.choice((r.randint(8, 16), r.randint(18, 40), r.randint(36, 62))); kal = r.uniform(1.0, 2.2) if en < 18 else r.uniform(1.8, 4.6); tepe = r.uniform(.25, .75); dal = r.random() * 9
        for k in range(en):
            q = x + k
            if q >= W or ust[q] is None: continue
            u = k / en; h = kal * (u / tepe if u < tepe else (1 - u) / (1 - tepe)) ** .7 + .5 * ((k * 5 + int(dal)) % 7 < 2)
            for j in range(round(h)):
                y = ust[q] - (1 if h > 3 else 0) + j
                if 0 <= y < H: p[q, y] = (*((206, 180, 146) if j == 0 else (158, 140, 124) if j < h * .6 else (122, 106, 98)), 255)
        x += en + r.choice((r.randint(5, 14), r.randint(16, 44)))
    return im


def kece(im):
    """Çatıdaki düz krem alan kar gibi duruyordu: güneş hattı kenarda kalır, keçenin kendisi ılık toprak rengine iner"""
    im = im.copy(); p = im.load(); W, H = im.size; r = random.Random(5); d = im.copy().load()
    for y in range(H):
        for x in range(W):
            c = d[x, y]
            if c[3] and ac(c) > 205 and max(c[:3]) - min(c[:3]) < 90:
                kenar = y == 0 or not d[x, y - 1][3]
                if not kenar: k = .80 if ((x // 17) * 7 + (y // 3) * 3) % 5 else .72; p[x, y] = (round(c[0] * k), round(c[1] * k * .95), round(c[2] * k * .88), c[3])
    return im


def ova(im):
    """Ovadaki kül şeritleri: su ya da kar gibi parlamasın"""
    im = im.copy(); im.putdata([(round(c[0] * .92), round(c[1] * .87), round(c[2] * .80), c[3]) if c[3] and max(c[:3]) - min(c[:3]) < 74 and min(c[:3]) > 118 and ac(c) < 214 else c for c in im.get_flattened_data()]); return im


DIPLI = [*SICRAMA, *YENI_SICRAMA, "siper"]
YIGIN = ["kul_yigini_1", "kul_yigini_2", "ground_heap_left_1", "ground_heap_left_2", "ground_heap_right_1", "ground_heap_right_2"]
def dip(im, boy=22, koyu=84):
    """Ağacın ve yayın dibindeki leylak gri kül tablası: zeminin ılık külüne döner"""
    im = im.copy(); p = im.load(); W, H = im.size; alt = im.getbbox()[3]
    for y in range(max(0, alt - boy), alt):
        for x in range(W):
            c = p[x, y]
            if c[3] and max(c[:3]) - min(c[:3]) < 34 and min(c[:3]) > koyu: l = ac(c) / 140; p[x, y] = (min(255, round(136 * l)), min(255, round(112 * l)), min(255, round(88 * l)), c[3])
    return im


def akan(im):
    """Zeminin üstünden akan kül: krem çizgi kar tozu gibiydi"""
    im = im.copy(); im.putdata([(202, 164, 118, round(c[3] * .85)) for c in im.get_flattened_data()]); return im
