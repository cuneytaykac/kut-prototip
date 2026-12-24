# -*- coding: utf-8 -*-
"""Okçu Körmös saldırı v5 (nişan): 07–16. kareler dönen katmanlara ayrılır. Kredisiz.

A: bacak + ust                 üst gövde bütünüyle belden döner
B: bacak + govde + omuz        açının yarısı belden, yarısı omuzdan (koltuk altı hizası)

Kaynak: anim/saldiri_v4_339/ (değişmez).  Çıktı: anim/saldiri_v5_nisan/.
Yeni çizim yok. Örtülen yerin dolgusu:
  bel    : gövdenin o yerdeki kendi pikselleri (0°'de üstü örtülü)
  diz    : aynı videonun 10. karesindeki aynı bacak (ön ayak 08–11'de yerinden oynamıyor)
  koltuk : karnın kendi renkleri (komşu pikselden yayılır)

Çalıştır (okcu_kormos klasöründen):
  PYTHONIOENCODING=utf-8 PYTHONDONTWRITEBYTECODE=1 python -W ignore ../tools/okcu_nisan_v5.py
"""
import json, math, os, sys
from collections import deque
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

KAYNAK = 'anim/saldiri_v4_339'
CIKIS = 'anim/saldiri_v5_nisan'
TUVAL = (595, 547); KOK = 322; ZEMIN = 507
KARELER = list(range(7, 17))
EN_COK = 60
MS = [40, 40, 90, 60, 60, 60, 50, 50, 50, 50, 50, 200, 60, 60, 60, 60, 110, 70, 70, 70, 70, 70]      # v4 ile aynı; toplam 1.500
BAS = [sum(MS[:i]) for i in range(len(MS) + 1)]
ATIS = BAS[12]                                                                           # 800. ms: ok çıkar
GOZ = {6: (292, 230), 7: (269, 279), 8: (275, 305), 9: (284, 303), 10: (297, 295), 11: (305, 294)}      # v4 notu, tuval px
OK_UCU = (74, 287)                                                                       # 11. kare, v3/v4 notu: köke göre −248, −220
ALTIN, YER, YER_UST = (200, 168, 92, 255), (120, 94, 52, 255), (150, 118, 66, 255)
ACILAR = [-60, -40, -20, 0, 20, 40, 60]


def yumusak(a, b, t):
    t = min(max((t - a) / (b - a), 0), 1)
    return t * t * (3 - 2 * t)


def pay(ms, donus='birden'):
    """hedef açının o anda uygulanan payı: 07–10'da (400–600. ms) yumuşak çıkar, 11–16'da 1, 17'de 0.
    donus='yumusak' öneridir: 14–16'da (920–1.150. ms) yumuşak iner; 16→17 sıçramaz, yay basamağa daha az girer (bkz. basamak)."""
    if ms >= BAS[17]:
        return 0.0
    return yumusak(BAS[7], BAS[11], ms) * (1 - yumusak(BAS[14], BAS[17], ms) if donus == 'yumusak' else 1)


# 07–10'un çizimi zaten aşağı bakıyor (ok 07–08'de ~40°, 09'da ~23° aşağıda); daha çok eğilirse ok yere dik girer.
# Bu karelerde açı bundan aşağı inmez (düz yerde zemine değmeden son derece, bkz. analiz).
ALT_SINIR = {'A': {7: -3, 8: -3, 9: -14, 10: -40}, 'B': {7: -3, 8: -3, 9: -14, 10: -42}}


def kare_acisi(yol, i, ms, hedef_aci, donus='birden'):
    """hedef açıdan karede uygulanan açı"""
    return max(hedef_aci * pay(ms, donus), ALT_SINIR[yol].get(i, -EN_COK))


# ================================================================ temel
def lum(p):
    return 0.299 * p[0] + 0.587 * p[1] + 0.114 * p[2]


def oku(i):
    return Image.open(f'{KAYNAK}/{i:02d}.png').convert('RGBA')


def dolu(im):
    a = im.getchannel('A').load(); W, H = im.size
    return {(x, y) for y in range(H) for x in range(W) if a[x, y]}


def ic(poly, x, y):
    r = False; n = len(poly)
    for a in range(n):
        x1, y1 = poly[a]; x2, y2 = poly[(a + 1) % n]
        if (y1 > y) != (y2 > y) and x < x1 + (y - y1) * (x2 - x1) / (y2 - y1):
            r = not r
    return r


def serit(cizgi, x, y, en):
    """nokta, kırık çizgiye en px'ten yakın mı"""
    for (x1, y1), (x2, y2) in zip(cizgi, cizgi[1:]):
        dx, dy = x2 - x1, y2 - y1
        t = max(0, min(1, ((x - x1) * dx + (y - y1) * dy) / (dx * dx + dy * dy)))
        if math.hypot(x - x1 - t * dx, y - y1 - t * dy) <= en:
            return True
    return False


def cizgi_y(cizgi, x):
    if x <= cizgi[0][0]:
        return cizgi[0][1]
    for (x1, y1), (x2, y2) in zip(cizgi, cizgi[1:]):
        if x <= x2:
            return y1 + (y2 - y1) * (x - x1) / (x2 - x1)
    return cizgi[-1][1]


def cizgi_x(cizgi, y):
    return cizgi_y([(b, a) for a, b in cizgi], y)


def komsu(p, r=1):
    return [(p[0] + dx, p[1] + dy) for dx in range(-r, r + 1) for dy in range(-r, r + 1) if dx or dy]


def bilesenler(noktalar):
    kalan = set(noktalar); out = []
    while kalan:
        s = kalan.pop(); q = deque([s]); b = {s}
        while q:
            for r in komsu(q.popleft()):
                if r in kalan:
                    kalan.remove(r); q.append(r); b.add(r)
        out.append(b)
    return sorted(out, key=len, reverse=True)


def resim(noktalar, renk):
    im = Image.new('RGBA', TUVAL, (0, 0, 0, 0)); p = im.load()
    for n in noktalar:
        p[n] = renk(n)
    return im


# ================================================================ ayırma
# Gövde ile kuşak arasındaki koyu çizginin üst kenarı (8 kat büyütmede izlendi). Çizgi bütünüyle bacakta kalır.
KUSAK = {
    7: [(294, 378.5), (300, 380), (306, 381), (316, 381), (322, 379.5), (327, 377), (333, 374.5), (340, 372.5), (350, 371)],
    8: [(292, 402.5), (300, 404), (318, 404), (324, 402.5), (332, 400.5), (340, 398), (350, 395)],
    9: [(294, 401.5), (300, 402), (318, 402.5), (326, 401), (334, 399), (342, 397), (350, 394)],
    10: [(293, 394.5), (297, 396.5), (301, 397), (313, 397), (320, 396), (328, 395), (335, 394), (350, 393)],
    11: [(293, 394.5), (298, 395.5), (302, 396.5), (313, 397), (320, 396), (330, 394), (340, 393), (350, 393)],
    12: [(294, 394), (298, 395), (302, 396), (320, 396), (332, 395), (340, 393.5), (351, 393)],
    13: [(293, 393), (298, 394), (303, 395), (320, 395), (330, 394), (340, 393), (351, 392.5)],
    14: [(293, 393), (298, 394), (303, 395.5), (318, 395.5), (330, 394), (340, 393), (351, 392)],
    15: [(293, 393), (298, 394), (303, 395.5), (318, 396), (330, 394), (340, 393), (351, 392.5)],
    16: [(292, 395.5), (298, 396), (302, 397), (312, 397), (320, 396), (330, 394.5), (340, 393), (350, 391.5)],
}


def kusak_ustu(i, px):
    """sütun başına koyu çizginin ilk satırı (x 294–350): izlenen çizginin ±2 satırında ilk koyu piksel"""
    ku = {}
    for x in range(294, 351):
        y0 = cizgi_y(KUSAK[i], x + .5); ku[x] = round(y0)
        for y in range(round(y0) - 2, round(y0) + 2):
            if lum(px[x, y - 1]) >= 45 and lum(px[x, y]) < 45 and lum(px[x, y + 1]) < 45:
                ku[x] = y; break
        for _ in range(2):                                              # çizginin yarı koyu üst satırı da çizgiyle kalır
            if lum(px[x, ku[x] - 1]) < .74 * lum(px[x, ku[x] - 4]):
                ku[x] -= 1
    return ku


# Bel hizasının altına inen üst parçalar (el, yay, kiriş), 6 kat büyütmede elle izlendi.
# sol_y: gövdenin solunda (x < 294) bu satırdan aşağısı incelenir. 10–16'da yay bacağa değmiyor, gerek yok.
ALT_PARCA = {
    7: {'sol_y': 380,
        'cokgen': [[(284, 370), (290.5, 370), (290.5, 380.5), (287, 383), (284, 389.5)],
                   [(100, 366), (284, 366), (284, 389.5), (278, 391), (271, 393), (266, 397), (261, 399.5), (255, 402), (247, 406.5), (241, 411),
                    (239, 418), (237, 427), (231, 431), (222, 430), (200, 421), (100, 500)]],
        'kiris': None},
    8: {'sol_y': 397,
        'cokgen': [[(284, 390), (295, 390), (295, 402.5), (284, 402.5)],
                   [(80, 390), (285, 390), (285, 404.5), (281, 404.5), (276, 406), (268, 409.5), (262, 412), (259, 415.5), (252, 419.5),
                    (244, 422), (237, 426), (231, 430), (230.5, 436), (231.5, 441), (235.5, 442.5), (238, 447), (242.5, 451), (249, 455),
                    (257, 456.8), (264, 457.3), (297.5, 457.3), (298.5, 464.6), (264, 464.6), (255, 463.8), (247, 461.2), (236, 460.8),
                    (232.5, 458.5), (228, 455), (222, 449.5), (80, 500)]],
        'kiris': ([(283, 439), (291, 448), (298, 457.5)], 1.4)},
    9: {'sol_y': 397,
        'cokgen': [[(286, 390), (295, 390), (295, 401.5), (286, 401.5)],
                   [(40, 390), (290, 390), (290, 399), (262, 399), (256, 401), (252, 402.5), (248, 404), (244, 404.7), (240, 405.5),
                    (236, 407), (232, 407.6), (229.5, 410.5), (226.5, 411.5), (223.5, 413), (223.5, 446),
                    (229, 449.5), (234, 452.2), (240, 456.8), (247, 459.3), (254, 460.8), (259.5, 461.8), (263.5, 463.5), (267, 467),
                    (271, 471.5), (275, 476.5), (277.5, 482), (277.5, 489), (274, 492.5), (267, 492.5), (264.3, 487), (262.8, 480),
                    (260.5, 475), (257, 470.3), (252.5, 466.3), (247, 463.7), (243, 462.2), (236, 461.2), (230, 461), (222, 458), (150, 470), (40, 500)]],
        'kiris': ([(233.5, 411), (238, 423), (242.5, 431.5), (247.5, 438), (253, 443.5), (258.5, 452.5), (262.5, 461)], 1.5)},
}


def ayir(i, im):
    """bacak ve ust piksel kümeleri; kuşak çizgisi"""
    px = im.load(); hep = dolu(im); ku = kusak_ustu(i, px)
    sinir = lambda x: ku[min(max(x, 294), 350)]
    g = ALT_PARCA.get(i)
    alt = {p for p in hep if p[1] >= sinir(p[0]) or (g and p[0] < 294 and p[1] >= g['sol_y'])}
    ust = hep - alt
    par = bilesenler(alt); bacak = par[0]
    for b in par[1:]:
        ust |= b                                                        # bacağa değmeyen yay ucu ve ok
    if g:
        for p in list(bacak):
            x, y = p[0] + 0.5, p[1] + 0.5
            if any(ic(c, x, y) for c in g['cokgen']) or (g['kiris'] and serit(g['kiris'][0], x, y, g['kiris'][1])):
                bacak.discard(p); ust.add(p)
        # kesimden artan kırıntılar öbür katmana
        for a, b in ((bacak, ust), (ust, bacak)):
            for k in bilesenler(a)[1:]:
                if len(k) < 12:
                    a -= k; b |= k
    return bacak, ust, ku


def golge(i, px, bacak, ust, verici):
    """elin ve yayın bacağa değdiği yerdeki koyu kenar elin katmanına geçer; altı 10. karenin bacağıyla dolar.
    Ölçü: 08'de aynı yerde vericiden belirgin koyu ya da vericide hiç yok; 09'da yalnız vericide olmayan. Kıyısı çoğunlukla düzelir."""
    asil = set(ust); tasinan = set(); sira = {p for p in bacak if any(k in ust for k in komsu(p))}
    for d in range(1, 8):
        al = {p for p in sira if p[0] < 292 and p[1] > 396 and
              ((i == 8 and lum(px[p]) < min(62, lum(verici[p]) - 22)) if p in verici else (d <= 2 or p[0] < 245))}
        bacak -= al; ust |= al; tasinan |= al
        sira = {k for p in al for k in komsu(p) if k in bacak}
    for _ in range(3):                                                  # ince dişler geri döner, oyuklar dolar
        say = lambda p: (sum(1 for k in komsu(p, 2) if k in ust), sum(1 for k in komsu(p, 2) if k in bacak))
        geri = {p for p in tasinan if say(p)[1] > say(p)[0]}
        al = {k for p in tasinan for k in komsu(p) if k in bacak and say(k)[0] > 1.5 * say(k)[1]}
        ust -= geri; bacak |= geri; tasinan -= geri
        bacak -= al; ust |= al; tasinan |= al
    for x, y in ((bacak, ust), (ust, bacak)):
        for k in bilesenler(x)[1:]:
            if len(k) < 12:
                x -= k; y |= k
    return len(ust - asil)


UYLUK_USTU_08 = [(224, 414), (229, 411.5), (240, 409), (257, 407), (292, 406)]      # 08'de kolun altındaki üst kenar: dizde 10 ile aynı, kalçada karenin kendi aralığı


def verici_bacak(i, bacak10):
    """örtülen bacağın kaynağı: 10. karenin bacağı. 07'de 1 px yukarı; 08'de uyluk daha alçak, üst kenar çizgisi (3 satır) aşağı iner"""
    if i == 7:
        return {(x, y - 1): c for (x, y), c in bacak10.items()}
    if i != 8:
        return dict(bacak10)
    v = dict(bacak10)
    for x in range(224, 292):
        t = min(y for (a, y) in bacak10 if a == x and y > 396); h = max(t, round(cizgi_y(UYLUK_USTU_08, x)))
        if h > t:
            for y in range(t, h):
                v.pop((x, y), None)
            for k in range(3):
                v[(x, h + k)] = bacak10[(x, t + k)]
    return v


def kenar_temizle(i, px, bacak, ust, verici):
    """elin ve yayın bacakta kalan 1-4 piksellik koyu kenar çizgisi üst katmana geçer: örtülü yere değen, hem koyu hem vericiden belirgin koyu pikseller.
    Kirişin yanına dokunmaz: orada kalan, sargının kendi dokusundan ayrılmıyor; taşınırsa kiriş tüylenir."""
    asil = set(ust); kiris = (ALT_PARCA[i]['kiris'] or ([(0, 0), (0, 1)],))[0]
    uygun = lambda p: p[0] < (268 if i == 8 else 282) and p[1] > 396 and p in verici and not serit(kiris, p[0] + .5, p[1] + .5, 5)
    sira = {p for p in bacak if any(k in ust for k in komsu(p))}
    for d in range(1, 5):
        al = {p for p in sira if uygun(p) and lum(px[p]) < (min(100, lum(verici[p]) - 12) if d == 1 else min(62, lum(verici[p]) - 26))}
        bacak -= al; ust |= al
        sira = {k for p in al for k in komsu(p) if k in bacak}
    return len(ust - asil)


def kenar(kume, x, y):
    """(x, y)'nin bulunduğu satırdaki kesintisiz parça"""
    a = b = x
    while (a - 1, y) in kume:
        a -= 1
    while (b + 1, y) in kume:
        b += 1
    return a, b


def govde_ucu(hep, ku):
    """gövdenin kuşağa oturduğu yerdeki ön ve arka ucu (kol gövdeye değerse kuşağın ucu: x 291)"""
    a = kenar(hep, 300, ku[298] - 2)[0]; b = kenar(hep, 342, ku[346] - 2)[1]
    return max(a, 291), min(b, 355)


# ================================================================ dolgu
def acilan(donen, S, r_on, r_arka, en_cok, ek=2):
    """donen küme S çevresinde ±en_cok dönerken açılan pikseller: yarıçapı gövdenin kenarına kadar olan disk içinde"""
    aday = [p for p in donen if math.hypot(p[0] + .5 - S[0], p[1] + .5 - S[1]) <= (r_on if p[0] + .5 < S[0] else r_arka)]
    acik = set()
    for d in range(-en_cok - ek, en_cok + ek + 1):
        c, s = math.cos(math.radians(d)), math.sin(math.radians(d))
        for p in aday:
            if p in acik:
                continue
            dx, dy = p[0] + .5 - S[0], p[1] + .5 - S[1]
            if (math.floor(S[0] + c * dx + s * dy), math.floor(S[1] - s * dx + c * dy)) not in donen:
                acik.add(p)
    # 2 px pay: iki katman ayrı açıyla örneklenince arada tek piksellik çatlak kalmasın
    for _ in range(2):
        acik |= {k for p in acik for k in komsu(p) if k in donen and
                 math.hypot(k[0] + .5 - S[0], k[1] + .5 - S[1]) <= (r_on if k[0] + .5 < S[0] else r_arka)}
    return acik


def yay_mi(p, S, r_on, r_arka, kalin=2.2):
    r = r_on if p[0] + .5 < S[0] else r_arka
    return math.hypot(p[0] + .5 - S[0], p[1] + .5 - S[1]) > r - kalin


def kontur_rengi(px, kume, x, y):
    """gövdenin o yöredeki kendi dış çizgi rengi (en koyu üçte birin ortancası)"""
    yore = sorted((px[p][:3] for p in kume if abs(p[0] - x) <= 5 and abs(p[1] - y) <= 5), key=lum)
    return yore[len(yore) // 6] if yore else (18, 22, 28)


def yay_(px, bilinen, bos):
    """her boş piksel, çevresindeki 12 en yakın kaynak pikselin uzaklıkla ağırlıklı ortalamasını alır;
    sonunda kaynağın kendi renklerinden en yakınına iner (yeni renk yok)"""
    kay = sorted(bilinen); renk = sorted({px[p][:3] for p in kay}); out = {}
    for p in bos:
        yakin = sorted(((q[0] - p[0]) ** 2 + (q[1] - p[1]) ** 2, q) for q in kay)[:12]
        w = [1 / (d + 1) for d, _ in yakin]; t = sum(w)
        v = [sum(k * px[q][j] for k, (_, q) in zip(w, yakin)) / t for j in range(3)]
        out[p] = min(renk, key=lambda c: sum((c[j] - v[j]) ** 2 for j in range(3)))
    return out


# ================================================================ B: omuz kesimi
# Kesim ön koltuktan başlar, göğüs kasının alt çizgisinin hemen altından geçer, arka koltukta biter (8 kat büyütmede izlendi).
# Üstünde kalan her şey omuz katmanı: baş, kollar, omuzlar, göğüs kası, kürek, sadak, yay, ok.
# on / arka: kesimin gövde kıyısındaki iki ucu; S tam ortaları, böylece dönerken kıyı aynı yayın üstünde kalır.
# kayis: sadak kayışının orta çizgisi (kendi pikseliyle sürer, kopmaz).
_12 = {'kesim': [(277, 351), (283, 352), (288, 354), (293, 357), (299, 361), (306, 366), (314, 368.5), (322, 367.5), (330, 362), (337, 360),
                 (347, 363), (356, 364), (366, 362), (374, 358)],
       'on': (282.5, 352), 'arka': (373, 358), 'kayis': [(326, 332), (335, 350), (342, 362), (348, 380), (350, 392)]}
OMUZ = {
    7: {'kesim': [(282, 384), (290, 381), (297, 375.5), (303, 370), (309, 362.5), (314, 355.5), (318, 351.5), (326, 354), (334, 357), (341, 356), (346, 350),
                  (353, 345)],
        'on': (292, 379), 'arka': (350, 346), 'kayis': None},
    8: {'kesim': [(284, 395), (296, 394.5), (301, 392), (306, 387.5), (311, 383), (316, 379), (320, 377), (326, 379), (336, 381), (344, 375), (353, 363)],
        'on': (293, 395), 'arka': (352, 363), 'kayis': None},
    9: {'kesim': [(284, 392), (293, 391), (297, 386), (302, 382.5), (307, 378.5), (311, 374.5), (314, 373), (320, 377), (328, 380.5), (338, 378.5),
                  (346, 370.5), (353, 361)],
        'on': (291.5, 391), 'arka': (352, 361), 'kayis': None},
    10: {'kesim': [(276, 356), (281, 357), (288, 358), (295, 361), (302, 365), (308, 369), (316, 372.5), (324, 371.5), (331, 367), (338, 363), (347, 364),
                   (356, 363), (363, 359)],
         'on': (281, 357), 'arka': (361, 360), 'kayis': [(328, 335), (336, 350), (341, 362), (345, 380), (347, 392)]},
    11: {'kesim': [(276, 351), (280, 352), (284, 354), (290, 358), (298, 363), (306, 367), (313, 369.5), (321, 368.5), (329, 363), (336, 360), (346, 362),
                   (356, 363), (364, 361), (372, 357)],
         'on': (280, 352), 'arka': (369, 358), 'kayis': [(321, 335), (332, 350), (340, 365), (346, 380), (348, 392)]},
    12: _12, 13: {**_12, 'arka': (374, 358)}, 14: _12, 15: _12,
    16: {'kesim': [(274, 363), (280, 364), (286, 364), (292, 366), (298, 368.5), (304, 371.5), (312, 372.5), (320, 369.5), (328, 363), (335, 361),
                   (345, 364), (355, 365), (362, 363), (369, 359)],
         'on': (280, 364), 'arka': (367, 360), 'kayis': [(318, 335), (330, 350), (338, 362), (345, 378), (349, 392)]},
}


def ayir_omuz(i, ust):
    g = OMUZ[i]; kesim = g['kesim']; x0, x1 = kesim[0][0], kesim[-1][0]
    S = (round((g['on'][0] + g['arka'][0]) / 2), round((g['on'][1] + g['arka'][1]) / 2))
    govde = {p for p in ust if x0 <= p[0] + .5 <= x1 and p[1] + .5 > cizgi_y(kesim, p[0] + .5)}
    # gövde = belin hemen üstüne bağlı parça; kesimin altında kalan kol, yay, ok omuzda kalır
    govde = max(bilesenler(govde), key=lambda b: sum(1 for p in b if abs(p[0] - KOK) < 25 and p[1] > 365))
    return govde, ust - govde, S


# ================================================================ katmanlar
def kur(i, bacak10=None):
    im = oku(i); px = im.load()
    bacak, ust, ku = ayir(i, im)
    verici = verici_bacak(i, bacak10) if i in (7, 8, 9) and bacak10 else {}
    n_golge = (golge(i, px, bacak, ust, bacak10) if i in (8, 9) and verici else 0) + (kenar_temizle(i, px, bacak, ust, verici) if verici else 0)
    P = (KOK, ku[KOK])
    a, b = govde_ucu(dolu(im), ku)
    r_on, r_arka = P[0] - a + 1, b + 1 - P[0] + 1
    # --- bel: açılan yer gövdenin kendi pikselleriyle; yayın dışı gövdenin dış çizgi rengiyle biter
    bel = acilan(ust, P, r_on, r_arka, EN_COK)
    kr = {-1: kontur_rengi(px, ust, a, P[1] - 5), 1: kontur_rengi(px, ust, b, P[1] - 5)}
    renk_b = {p: px[p] for p in bacak}
    for p in bel:
        renk_b[p] = kr[-1 if p[0] + .5 < P[0] else 1] + (255,) if yay_mi(p, P, r_on, r_arka) else px[p]
    # --- diz: elin ve yayın örttüğü ön bacak, 10. karenin aynı bacağından
    diz = set()
    for p, c in verici.items():
        if p in ust and p not in renk_b and p[1] > ku[294] and p[0] < 300:
            renk_b[p] = c; diz.add(p)
    # --- B: omuz kesimi
    govde, omuz, S = ayir_omuz(i, ust); g = OMUZ[i]
    s_on, s_ark = (math.hypot(g[u][0] - S[0], g[u][1] - S[1]) + ek for u, ek in (('on', .5), ('arka', 1.5)))
    kol = acilan(omuz, S, s_on, s_ark, EN_COK // 2)
    ten = {p for p in govde if lum(px[p]) >= 48 and p[1] < P[1] - 6}      # dolgu kaynağı: karnın teni, koyu çizgiler değil
    yayilan = yay_(px, ten, kol)
    kr2 = {-1: kontur_rengi(px, govde, round(g['on'][0]) + 2, round(g['on'][1]) + 6), 1: kontur_rengi(px, govde, round(g['arka'][0]) - 4, round(g['arka'][1]) + 6)}
    renk_g = {p: px[p] for p in govde}
    for p in kol:
        x, y = p[0] + .5, p[1] + .5
        if g['kayis'] and serit(g['kayis'], x, y, 7) and lum(px[p]) < 48:
            renk_g[p] = px[p]                                           # kayış kendi pikseliyle sürer
        elif yay_mi(p, S, s_on, s_ark):
            renk_g[p] = kr2[-1 if x < S[0] else 1] + (255,)
        elif g['kayis'] and x > cizgi_x(g['kayis'], y) and lum(px[p]) >= 48:
            renk_g[p] = px[p]                                           # kürek altı: sırtın kendi pikseli
        else:
            renk_g[p] = yayilan.get(p, px[p][:3]) + (255,)
    K = {'bacak': resim(renk_b, renk_b.get), 'ust': resim(ust, lambda p: px[p]),
         'govde': resim(renk_g, renk_g.get), 'omuz': resim(omuz, lambda p: px[p])}
    return {'i': i, 'im': im, 'P': P, 'S': S, **K, 'bacak_px': {p: px[p] for p in bacak}, 'bacak_asil': bacak,
            'olcu': {'bel_px': len(bel), 'diz_px': len(diz), 'golge_px': n_golge, 'koltuk_px': len(kol), 'bel_yaricap': [r_on, r_arka], 'omuz_yaricap': [round(s_on, 1), round(s_ark, 1)]}}


def birlesik(d, yol):
    s = d['bacak'].copy()
    for k in (('ust',) if yol == 'A' else ('govde', 'omuz')):
        s.alpha_composite(d[k])
    return s


def hepsini_kur():
    d10 = kur(10); D = {10: d10}
    for i in KARELER:
        if i != 10:
            D[i] = kur(i, d10['bacak_px'])
    for i, d in D.items():
        for yol in 'AB':
            f = ImageChops.difference(birlesik(d, yol), d['im']).getbbox()
            if f:
                sys.exit(f'HATA: {i:02d} {yol} 0°\'de kaynakla aynı değil: {f}')
    return dict(sorted(D.items()))


# ================================================================ döndürme (y aşağı; + açı = saat yönü = sola bakan figürde yukarı)
def R(f, v):
    c, s = math.cos(f), math.sin(f)
    return c * v[0] - s * v[1], s * v[0] + c * v[1]


def donusler(d, yol, aci):
    """çizim sırasıyla (katman, f, t):  p' = R(f)·p + t.   aci: karede uygulanan açı, derece"""
    f = math.radians(aci); P, S = d['P'], d['S']
    if yol == 'A':
        r = R(f, P)
        return [('bacak', 0.0, (0.0, 0.0)), ('ust', f, (P[0] - r[0], P[1] - r[1]))]
    h = f / 2; r = R(h, P); s = R(h, (S[0] - P[0], S[1] - P[1])); q = R(f, S)
    return [('bacak', 0.0, (0.0, 0.0)), ('govde', h, (P[0] - r[0], P[1] - r[1])), ('omuz', f, (P[0] + s[0] - q[0], P[1] + s[1] - q[1]))]


def nokta(p, f, t):
    r = R(f, p)
    return r[0] + t[0], r[1] + t[1]


def don(L, f, t, olcek=1.0, O=(0.0, 0.0), boyut=None):
    """oyundaki gibi tek örneklemede döndürür ve küçültür, en yakın piksel; çıktı (u, v) = tuvalde O + (u, v) / olcek"""
    c, s = math.cos(f), math.sin(f); q = (O[0] - t[0], O[1] - t[1])
    return L.transform(boyut or L.size, Image.AFFINE,
                       (c / olcek, s / olcek, c * q[0] + s * q[1], -s / olcek, c / olcek, -s * q[0] + c * q[1]), resample=Image.NEAREST)


def ciz(d, yol, aci, olcek=1.0, O=(0, 0), boyut=None, siyah=False):
    boyut = boyut or TUVAL; s = Image.new('RGBA', boyut, (0, 0, 0, 0))
    for k, f, t in donusler(d, yol, aci):
        s.alpha_composite(don(d[k], f, t, olcek, O, boyut))
    if siyah:
        s = Image.composite(Image.new('RGBA', boyut, (0, 0, 0, 255)), Image.new('RGBA', boyut, (0, 0, 0, 0)), s.getchannel('A'))
    return s


def son_katman(d, yol, aci):
    return donusler(d, yol, aci)[-1]


# ================================================================ denetim
def delikler(d, yol, aci, uzak=52, en_buyuk=70):
    """dikişin yakınında, dört yanı kapalı küçük zemin parçaları: [(piksel sayısı, x, y)]"""
    P, S = d['P'], d['S']; x0, y0, x1, y1 = 215, 290, 430, 470
    a = ciz(d, yol, aci, 1.0, (x0, y0), (x1 - x0, y1 - y0)).getchannel('A').load(); W, H = x1 - x0, y1 - y0
    bos = {(x, y) for y in range(H) for x in range(W) if not a[x, y]}; out = []
    for b in bilesenler(bos):
        if len(b) > en_buyuk or any(x in (0, W - 1) or y in (0, H - 1) for x, y in b):
            continue
        mx, my = sum(p[0] for p in b) / len(b) + x0, sum(p[1] for p in b) / len(b) + y0
        if min(math.hypot(mx - P[0], my - P[1]), math.hypot(mx - S[0], my - S[1])) <= uzak:
            out.append((len(b), round(mx), round(my)))
    return out


def alt_uc(L):
    """katmanın dolu piksellerinin sütun başına en alt köşeleri: dönünce en alt noktayı bulmaya yeter (dışbükey zarfın noktaları içinde)"""
    a = L.getchannel('A').load(); W, H = L.size; pts = []
    for y in range(H):
        xs = [x for x in range(W) if a[x, y]]
        if xs:
            pts += [(xs[0], y), (xs[0], y + 1), (xs[-1] + 1, y), (xs[-1] + 1, y + 1)]
    pts = sorted(set(pts)); zar = []
    for sira in (pts, pts[::-1]):
        b = []
        for p in sira:
            while len(b) > 1 and (b[-1][0] - b[-2][0]) * (p[1] - b[-2][1]) - (b[-1][1] - b[-2][1]) * (p[0] - b[-2][0]) <= 0:
                b.pop()
            b.append(p)
        zar += b[:-1]
    return zar


def analiz(D):
    """karede uygulanan açıya göre: yay/ok zemin çizgisini (507) kaçta geçer, yay ya da kol dizin ve baldırın önüne kaçta gelir"""
    out = {}
    for yol in 'AB':
        out[yol] = {}
        for i, d in D.items():
            ust = [k for k, _, _ in donusler(d, yol, 0)][1:]; zar = {k: alt_uc(d[k]) for k in ust}; P = d['P']
            kutu = (195, 400, 300, 507); w, h = kutu[2] - kutu[0], kutu[3] - kutu[1]
            bacak = resim({p for p in d['bacak_asil'] if kutu[0] <= p[0] < kutu[2] and p[1] >= P[1] + 14 and math.hypot(p[0] - P[0], p[1] - P[1]) > 50},
                          lambda p: (0, 0, 0, 255)).crop(kutu).getchannel('A')

            def en_alt(aci):
                return max(nokta(p, f, t)[1] for k, f, t in donusler(d, yol, aci)[1:] for p in zar[k])

            def ortus(aci):
                m = Image.new('L', (w, h), 0)
                for k, f, t in donusler(d, yol, aci)[1:]:
                    m = ImageChops.lighter(m, don(d[k], f, t, 1.0, kutu[:2], (w, h)).getchannel('A'))
                return ImageChops.multiply(m, bacak).histogram()[255]
            o0 = ortus(0)
            out[yol][i] = {'zemin': next((a for a in range(0, -61, -1) if en_alt(a) > ZEMIN), None),
                           'diz': next((a for a in range(0, -61, -1) if ortus(a) - o0 > 40), None),
                           'en_alt_60': round(en_alt(-60), 1)}
    return out


def basamak(D, kenar_birim=22):
    """Okçu basamağın kenarında, kenar kökün 22 birim önünde: germeden 17'ye kadar yay basamağın içine en çok kaç px, kaç ms (2 px'ten çok) giriyor"""
    x0 = KOK - kenar_birim * 8; bel, out = {}, {}

    def derin(i, yol, aci):
        k = (i, yol, round(aci))
        if k not in bel:
            b = ciz(D[i], yol, k[2], 1.0, (x0, ZEMIN + 1), (TUVAL[0] - x0, 200)).getchannel('A').getbbox(); bel[k] = b[3] if b else 0
        return bel[k]
    for yol in 'AB':
        for donus in ('birden', 'yumusak'):
            for hedef in (-30, -40, -50, -60):
                r = [derin(i, yol, kare_acisi(yol, i, ms, hedef, donus)) for ms in range(BAS[7], BAS[17], 10) for i in [max(k for k in KARELER if BAS[k] <= ms)]]
                out[f'{yol} {donus} {hedef}'] = [max(r), 10 * sum(1 for v in r if v > 2)]
    return out


# ================================================================ nişan: ok ucu, göz, hedefe göre açı
def ok_ucu(d, yol, aci):
    _, f, t = son_katman(d, yol, aci)
    return nokta(OK_UCU, f, t)


def ok_yonu(aci):
    return -math.cos(math.radians(aci)), -math.sin(math.radians(aci))           # tuvalde, sola bakarken


def nisan(d, yol, hedef):
    """okun çizgisi hedefin tam ortasından geçsin: uygulanacak açı, derece (hedef: tuval px, sola bakarken)"""
    if yol == 'A':
        q, h = d['P'], d['P'][1] - OK_UCU[1]
        x, y = q[0] - hedef[0], q[1] - hedef[1]
        return math.degrees(math.atan2(y, x) - math.asin(h / math.hypot(x, y)))
    h, aci = d['S'][1] - OK_UCU[1], 0.0
    for _ in range(4):                                                          # omuz da yarım açıyla yer değiştirir: dört adımda oturur
        s = R(math.radians(aci / 2), (d['S'][0] - d['P'][0], d['S'][1] - d['P'][1]))
        x, y = d['P'][0] + s[0] - hedef[0], d['P'][1] + s[1] - hedef[1]
        aci = math.degrees(math.atan2(y, x) - math.asin(h / math.hypot(x, y)))
    return aci


# ================================================================ sahne
def goz_resmi(i):
    """oyundaki göz ışığıyla aynı biçim: açık çekirdek, turkuaz halka (tools/pack_archer_anim.py)"""
    im = Image.new('RGBA', TUVAL, (0, 0, 0, 0))
    for dx in range(-9, 10):
        for dy in range(-6, 7):
            u = (dx / 9) ** 2 + (dy / 5.5) ** 2
            if u <= 1:
                im.putpixel((GOZ[i][0] + dx, GOZ[i][1] + dy), (190, 255, 250, 255) if u < .3 else (38, 190, 196, 255))
    return im


def ok_resmi():
    ok = Image.open('ok_efekt/ok_ucan.png').convert('RGBA'); genis = Image.new('L', (ok.width + 4, ok.height + 4), 0)
    genis.paste(ok.getchannel('A').point(lambda a: 255 * (a > 40)), (2, 2))
    r = Image.new('RGBA', genis.size, (14, 18, 20, 0)); r.putalpha(genis.filter(ImageFilter.MaxFilter(5)))
    r.alpha_composite(ok, (2, 2))
    return r                                                                    # uç (2, 6)


class Sahne:
    def __init__(self, D):
        self.D = D; self.tek = {i: oku(i) for i in range(22) if i not in D}
        self.goz = {i: goz_resmi(i) for i in GOZ}; self.ok = ok_resmi()

    def zemin(self, olcek, O, boyut, uc=None):
        """uc: basamağın sol kenarı (tuval px); None ise düz yer"""
        s = Image.new('RGBA', boyut, ALTIN); dr = ImageDraw.Draw(s)
        x = 0 if uc is None else round((uc - O[0]) * olcek); y = round((ZEMIN - O[1]) * olcek)
        if y < boyut[1]:
            dr.rectangle((x, y, boyut[0], boyut[1]), fill=YER); dr.rectangle((x, y, boyut[0], y + round(6 * olcek)), fill=YER_UST)
        return s

    def figur(self, yol, i, aci, olcek, O, boyut, goz=True, siyah=False):
        if i in self.D:
            s = ciz(self.D[i], yol, aci, olcek, O, boyut, siyah); k = son_katman(self.D[i], yol, aci)[1:]
        else:
            s = don(self.tek[i], 0, (0, 0), olcek, O, boyut); k = (0.0, (0.0, 0.0))
        if goz and not siyah and i in GOZ:
            s.alpha_composite(don(self.goz[i], *k, olcek, O, boyut))
        return s

    def ok_ciz(self, s, yol, aci, yol_px, olcek, O):
        """uçan ok ve turkuaz izi; yol_px: çıkıştan beri gidilen yol"""
        u, y = ok_ucu(self.D[11], yol, aci), ok_yonu(aci); uc = (u[0] + y[0] * yol_px, u[1] + y[1] * yol_px)
        n = int(min(yol_px, 120) // 4); iz = Image.new('RGBA', s.size, (0, 0, 0, 0)); dr = ImageDraw.Draw(iz)
        for k in range(n):
            g = 80 + 4 * k; x, yy = ((uc[0] - y[0] * g - O[0]) * olcek, (uc[1] - y[1] * g - O[1]) * olcek); w = 1 - k / n
            dr.rectangle((x - 5 * olcek, yy - 5 * olcek, x + 5 * olcek, yy + 5 * olcek), fill=(38, 190, 196, int(204 * w)))
        for k in range(n):
            g = 80 + 4 * k; x, yy = ((uc[0] - y[0] * g - O[0]) * olcek, (uc[1] - y[1] * g - O[1]) * olcek); w = (1 - k / n) ** 2
            dr.rectangle((x - 2 * olcek, yy - 2 * olcek, x + 2 * olcek, yy + 2 * olcek), fill=(190, 255, 250, int(255 * w)))
        s.alpha_composite(iz)
        f = math.radians(aci); r = R(f, (2, 6))
        s.alpha_composite(don(self.ok, f, (uc[0] - r[0], uc[1] - r[1]), olcek, O, s.size))

    def hedef_ciz(self, s, p, olcek, O):
        x, y = (p[0] - O[0]) * olcek, (p[1] - O[1]) * olcek; r = 13 * olcek; dr = ImageDraw.Draw(s)
        dr.ellipse((x - r, y - r, x + r, y + r), outline=(150, 28, 24, 255), width=max(2, round(5 * olcek)))
        dr.ellipse((x - r / 3, y - r / 3, x + r / 3, y + r / 3), fill=(150, 28, 24, 255))


def yazi(b, kalin=False):
    return ImageFont.truetype('C:/Windows/Fonts/' + ('segoeuib.ttf' if kalin else 'segoeui.ttf'), b)


# ================================================================ GIF
HIZ = 2560                                                                      # ok: 320 birim/sn (data/enemies/kormos_arrow.tres)


def gif(D, yol):
    sh = Sahne(D); O = (-76, 0); B = (308, 345); GEN, YUK, UST = B[0] * 2, B[1] * 2, 30; KENAR = 170
    ad = {'A': 'A · bütün üst gövde belden döner', 'B': 'B · yarısı belden, yarısı omuzdan'}[yol]
    kareler, sureler = [], []

    def hedef_yeri(fi):                                                         # nişan çizgisinin üstünde, ok ucunun 110 px önünde
        u, y = ok_ucu(D[11], yol, fi), ok_yonu(fi)
        return u[0] + y[0] * 110, u[1] + y[1] * 110

    def an(ms, fi, donus):
        """bir okçu, oyun ölçeğinde (1080p'nin yarı ölçeği)"""
        i = max(k for k in range(22) if BAS[k] <= min(ms, BAS[22] - 1)); s = sh.zemin(.5, O, B, KENAR); h = hedef_yeri(fi)
        sh.hedef_ciz(s, h, .5, O)
        s.alpha_composite(sh.figur(yol, i, kare_acisi(yol, i, ms, nisan(D[11], yol, h), donus), .5, O, B))
        g = (ms - ATIS) * HIZ / 1000
        if 0 <= g < 900:
            sh.ok_ciz(s, yol, fi, g, .5, O)
        return s

    def ekle(govde, metin, sure):
        s = Image.new('RGB', (GEN, YUK + UST), (41, 46, 61)); s.paste(govde.convert('RGB'), (0, UST))
        ImageDraw.Draw(s).text((8, 5), metin, font=yazi(14, True), fill=(238, 238, 240)); kareler.append(s); sureler.append(sure)

    iki_kat = lambda s: s.resize((GEN, YUK), Image.NEAREST)
    # 1) iki kat büyük: hedef aşağıdan yukarı geçer, gerili kare gösterim için uzatılır
    m1 = ad + ' · 2 kat büyük (germe uzatıldı)'
    for i in range(7):
        ekle(iki_kat(an(BAS[i], -58, 'birden')), m1, MS[i])
    for ms in range(BAS[7], BAS[11], 20):
        ekle(iki_kat(an(ms, -58, 'birden')), m1, 20)
    yol_ = [(-58, 400)] + [(-58 + 116 * yumusak(0, 66, k), 40) for k in range(1, 67)] + [(58, 300)] + [(58 - 23 * yumusak(0, 12, k), 40) for k in range(1, 13)] + [(35, 300)]
    for fi, sure in yol_:
        ekle(iki_kat(an(BAS[11], fi, 'birden')), m1, sure)
    for ms in list(range(ATIS, BAS[16], 20)) + [BAS[16]]:
        ekle(iki_kat(an(ms, 35, 'birden')), m1, 20 if ms < BAS[16] else MS[16])
    for i in range(17, 22):
        ekle(iki_kat(an(BAS[i], 35, 'birden')), m1, MS[i] + (400 if i == 21 else 0))
    # 2) oyun boyunda, gerçek hızda: dört açı birden; önce istenen dönüş, sonra öneri
    for donus, metin in (('birden', 'oyun boyu, gerçek hız · atıştan sonra birden doğrulur'),
                         ('yumusak', 'oyun boyu, gerçek hız · atıştan sonra yumuşak doğrulur (öneri)')):
        anlar = BAS[:7] + list(range(BAS[7], BAS[11], 20)) + [BAS[11]]
        anlar += (list(range(ATIS, BAS[17] - 10, 20)) if donus == 'yumusak' else list(range(ATIS, BAS[15], 20)) + BAS[15:17]) + BAS[17:22]
        for k, ms in enumerate(anlar):
            s = Image.new('RGBA', (GEN, YUK)); dr = ImageDraw.Draw(s)
            for n, fi in enumerate((50, 25, -25, -50)):
                x, y = (n % 2) * B[0], (n // 2) * B[1]
                s.paste(an(ms, fi, donus), (x, y)); dr.text((x + B[0] - 44, y + 6), f'{fi:+d}°'.replace('-', '−'), font=yazi(14, True), fill=(60, 44, 20))
            dr.line((B[0], 0, B[0], YUK), fill=(41, 46, 61)); dr.line((0, B[1], GEN, B[1]), fill=(41, 46, 61))
            son = anlar[k + 1] if k + 1 < len(anlar) else BAS[22] + 350
            ekle(s, metin, son - ms)
    # ortak palet: örnek karelerden, titretmesiz
    orn = kareler[::max(1, len(kareler) // 24)]; w, h = orn[0].size; m = Image.new('RGB', (w * 4, h * (-(-len(orn) // 4))))
    for k, o in enumerate(orn):
        m.paste(o, ((k % 4) * w, (k // 4) * h))
    palet = m.quantize(colors=128, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    q = [k.quantize(palette=palet, dither=Image.Dither.NONE) for k in kareler]
    yer = f'{CIKIS}/okcu_nisan_{yol.lower()}.gif'
    q[0].save(yer, save_all=True, append_images=q[1:], duration=sureler, loop=0, disposal=1, optimize=False)
    return yer, len(q), sum(sureler), os.path.getsize(yer)


# ================================================================ önizleme sayfası
def onizleme(D, A):
    sh = Sahne(D); d = D[11]; O = (-50, 50); BOY = (680, 530); oy = (BOY[0] // 2, BOY[1] // 2)
    Z = (196, 250, 452, 474); zk = ((Z[2] - Z[0]) // 2, (Z[3] - Z[1]) // 2); z3 = (zk[0] * 3, zk[1] * 3)
    sol, ara = 112, 12; sut = max(oy[0], z3[0]) + ara; gen = sol + len(ACILAR) * sut
    yuk = 150 + 2 * (44 + (oy[1] + 28) + (oy[1] + 10) + (z3[1] + 24)) + 10
    s = Image.new('RGB', (gen, yuk), (41, 46, 61)); dr = ImageDraw.Draw(s); f1, f2, f3 = yazi(24, True), yazi(18), yazi(16, True)
    son = lambda yol, i: str(A[yol][i]['zemin'] + 1).replace('-', '−') + '°'
    dr.text((12, 8), 'Okçu Körmös · yukarı ve aşağı nişan (saldırı v5) · gerili kare (11)', font=f1, fill=(238, 238, 240))
    dr.text((12, 44), 'A: bütün üst gövde belden döner.   B: açının yarısı belden, yarısı omuzdan (baş, kollar, yay, ok).   0° iki yolda da bugünkü kareyle birebir aynı.',
            font=f2, fill=(205, 206, 212))
    dr.text((12, 72), f'Düz yerde yay ve ok zemine değmeden: gerili karede A {son("A", 11)}, B {son("B", 11)} · atıştan sonraki karelerde (12–15) A {son("A", 12)}, B {son("B", 12)} · '
            f'son ceza karesinde (16) A {son("A", 16)}, B {son("B", 16)}. Basamağın kenarında ok ucu boşlukta kalır, yayın alt ucu yine biraz girer.', font=f2, fill=(236, 220, 160))
    dr.text((12, 100), 'Satırlar: oyun boyu (1080p) · siyah gölge · oyun boyunun 3 katı, yalnız bel ve omuz dikişi (bütün figür: _3kat sayfası). Turkuaz: göz ışığı. Kahverengi: düz zemin.',
            font=f2, fill=(205, 206, 212))
    y = 146
    for yol in 'AB':
        dr.text((12, y + 6), 'A · belden' if yol == 'A' else 'B · yarısı belden, yarısı omuzdan', font=f1, fill=(236, 220, 160)); y += 44
        for tur, h in (('oyun boyu', oy[1] + 28), ('gölge', oy[1] + 10), ('3 kat', z3[1] + 24)):
            dr.text((12, y + 26), tur, font=f3, fill=(205, 206, 212))
            for k, aci in enumerate(ACILAR):
                x = sol + k * sut
                if tur == '3 kat':
                    r = sh.zemin(.5, Z[:2], zk); r.alpha_composite(sh.figur(yol, 11, aci, .5, Z[:2], zk)); s.paste(r.resize(z3, Image.NEAREST).convert('RGB'), (x, y))
                    continue
                r = sh.zemin(.5, O, oy); r.alpha_composite(sh.figur(yol, 11, aci, .5, O, oy, siyah=tur == 'gölge')); ust = 24 if tur == 'oyun boyu' else 0
                s.paste(r.convert('RGB'), (x, y + ust))
                if ust:
                    dr.text((x, y), f'{aci:+d}°'.replace('-', '−') if aci else '0°', font=f3, fill=(238, 238, 240))
            y += h
    s.save(f'{CIKIS}/okcu_nisan_onizleme.png')
    return s.size


def onizleme_3kat(D):
    """aynı yedi açı, bütün figür: oyun boyunun 3 katı; üstte A, altta B"""
    sh = Sahne(D); O = (40, 94); BOY = (430, 470); oy = (BOY[0] // 2, BOY[1] // 2); z3 = (oy[0] * 3, oy[1] * 3); f1, f3 = yazi(24, True), yazi(18, True)
    s = Image.new('RGB', (len(ACILAR) * (z3[0] + 10) + 10, 2 * (z3[1] + 66) + 8), (41, 46, 61)); dr = ImageDraw.Draw(s)
    for r, (yol, ad) in enumerate((('A', 'A · bütün üst gövde belden döner'), ('B', 'B · açının yarısı belden, yarısı omuzdan'))):
        y = r * (z3[1] + 66) + 8; dr.text((12, y), ad + ' · oyun boyunun 3 katı', font=f1, fill=(236, 220, 160))
        for k, aci in enumerate(ACILAR):
            x = 10 + k * (z3[0] + 10); g = sh.zemin(.5, O, oy); g.alpha_composite(sh.figur(yol, 11, aci, .5, O, oy))
            s.paste(g.resize(z3, Image.NEAREST).convert('RGB'), (x, y + 54)); dr.text((x, y + 32), f'{aci:+d}°'.replace('-', '−') if aci else '0°', font=f3, fill=(238, 238, 240))
    s.save(f'{CIKIS}/okcu_nisan_onizleme_3kat.png')
    return s.size


# ================================================================ kayıt ve sayılar
KATLAR = {'bacak': 'bacak', 'A_ust': 'ust', 'B_govde': 'govde', 'B_kol_bas': 'omuz'}


def kaydet(D):
    for k, ad in KATLAR.items():
        os.makedirs(f'{CIKIS}/{k}', exist_ok=True)
        for i, d in D.items():
            d[ad].save(f'{CIKIS}/{k}/{i:02d}.png')
    # diskten geri okuyup denetle: 0°'de kaynakla birebir aynı mı
    for i in D:
        for yol, sira in (('A', ('bacak', 'A_ust')), ('B', ('bacak', 'B_govde', 'B_kol_bas'))):
            s = Image.new('RGBA', TUVAL, (0, 0, 0, 0))
            for k in sira:
                s.alpha_composite(Image.open(f'{CIKIS}/{k}/{i:02d}.png').convert('RGBA'))
            if ImageChops.difference(s, oku(i)).getbbox():
                sys.exit(f'HATA: diskteki {i:02d} {yol} kaynakla aynı değil')


def hucre(D, ad, eksen):
    """katmanın on karede kapladığı yer, dönme noktasına göre: ortak hücre (sol, üst, en, boy)"""
    b = []
    for d in D.values():
        x0, y0, x1, y1 = d[ad].getbbox(); q = d[eksen] if eksen else (KOK, ZEMIN); b.append((x0 - q[0], y0 - q[1], x1 - q[0], y1 - q[1]))
    sol, ust = min(k[0] for k in b), min(k[1] for k in b)
    return [sol, ust, max(k[2] for k in b) - sol, max(k[3] for k in b) - ust]


def sayilar(D, A, B):
    bir = lambda p: [round((KOK - p[0]) / 8, 2), round((ZEMIN - p[1]) / 8, 2)]          # [önde, yukarı] birim
    kok = lambda p: [p[0] - KOK, p[1] - ZEMIN]
    kareler = {}
    for i, d in D.items():
        kareler[f'{i:02d}'] = {'bel_P_tuval': list(d['P']), 'bel_P_koke_gore': kok(d['P']), 'omuz_S_tuval': list(d['S']), 'omuz_S_bele_gore': [d['S'][0] - d['P'][0], d['S'][1] - d['P'][1]],
                               'ms': MS[i], 'basla_ms': BAS[i], 'pay_basta': round(pay(BAS[i]), 3), 'pay_sonda': round(pay(BAS[i + 1] - .01), 3),
                               'alt_sinir': {y: ALT_SINIR[y].get(i) for y in 'AB'}, 'goz_tuval': list(GOZ[i]) if i in GOZ else None,
                               'zemine_degmeden': {y: A[y][i]['zemin'] + 1 for y in 'AB'}, 'dizin_onune_gelmeden': {y: A[y][i]['diz'] + 1 for y in 'AB'}}
    tablo = {}
    for yol in 'AB':
        tablo[yol] = {}
        for a in range(-60, 61, 10):
            _, f, t = son_katman(D[11], yol, a)
            tablo[yol][str(a)] = {'ok_ucu': bir(ok_ucu(D[11], yol, a)), 'goz': bir(nokta(GOZ[11], f, t))}
    cikti = {'kaynak': KAYNAK, 'tuval': list(TUVAL), 'kok_x': KOK, 'zemin_y': ZEMIN, 'birim_px': 8,
             'tek_parca': [f'saldiri_v4_339/{i:02d}.png' for i in list(range(7)) + list(range(17, 22))],
             'katman_sirasi': {'A': ['bacak', 'A_ust'], 'B': ['bacak', 'B_govde', 'B_kol_bas']},
             'aci': '+ yukarı, − aşağı; Godot rotation = +radyan (düğüm yön çevirmesinin altında)', 'aci_sinir': [-60, 60],
             'pay': 'smoothstep(0.40, 0.60, t); t >= 1.15 s iken 0', 'pay_oneri': 'ayrıca * (1 - smoothstep(0.92, 1.15, t))',
             'kareler': kareler, 'kare_11_aciya_gore_birim': tablo, 'basamak_kenarinda [en derin px, 2 px ustu ms]': B,
             'hucre_donme_noktasina_gore_px': {'bacak (köke göre)': hucre(D, 'bacak', None), 'A_ust (P)': hucre(D, 'ust', 'P'), 'B_govde (P)': hucre(D, 'govde', 'P'),
                                               'B_kol_bas (S)': hucre(D, 'omuz', 'S')}}
    with open(f'{CIKIS}/okcu_kod_notu_v5.json', 'w', encoding='utf-8', newline='\n') as f:
        json.dump(cikti, f, ensure_ascii=False, indent=1)
    return cikti


def main():
    D = hepsini_kur(); kaydet(D); print('katmanlar yazıldı; 0° iki yolda, on karede kaynakla birebir aynı (bellekte ve diskten)')
    for yol in 'AB':                                                            # her karede, uygulanan bütün açılarda
        n = {}
        for i, d in D.items():
            ust = {7: 10, 8: 30, 9: 51}.get(i, EN_COK)
            r = {a: k for a in range(ALT_SINIR[yol].get(i, -EN_COK), ust + 1) for k in [[q for q in delikler(d, yol, a) if q[0] <= 8]] if k}
            if r:
                n[i] = r
        print(f'dikiş boşluğu {yol}:', n or 'yok')
    A = analiz(D); B = basamak(D); c = sayilar(D, A, B)
    for yol in 'AB':
        print(yol, 'zemine değmeden son açı:', {i: r['zemin'] + 1 for i, r in A[yol].items()}, '| dizin önüne gelmeden:', {i: r['diz'] + 1 for i, r in A[yol].items()})
        print(yol, '−60 derecede en alt satır (zemin 507):', {i: r['en_alt_60'] for i, r in A[yol].items()})
    print('basamak kenarında [en derin px, ms]:', B)
    print('hücreler:', c['hucre_donme_noktasina_gore_px'])
    print('önizleme', onizleme(D, A), '| 3 kat', onizleme_3kat(D))
    for yol in 'AB':
        print('gif', gif(D, yol))


if __name__ == '__main__':
    main()
