"""Kül Domuzu: onaylı görünüşün (v1b) kusurlarını temizler -> domuz_v2.png, sonra katmanlara ayırır -> domuz/katman/*.png
Temizlenen: pembe yama gibi duran iki yara, yeledeki kopuk diken parçası, zincir halkalarının gövde üstündeki delikleri,
arka ayağın dümdüz kesilmiş arkası. Başka yere dokunulmaz. Katmanlar üst üste gelince v2 ile birebir aynıdır (denetlenir)."""
import os
from PIL import Image, ImageChops, ImageDraw
import domuz_sayfa as D

K = f'{D.KB}/domuz/'
YARA = [((190, 112, 224, 152), (158, 163, 158)), ((288, 100, 326, 139), (160, 165, 160))]
ARKA = [(195, 356), (199, 357), (204, 356), (210, 354), (218, 353), (234, 353), (240, 355), (245, 358), (249, 357), (252, 354), (270, 355)]
TUY = (0, 0, 1, 1, 0, -1, 0, 1, 0, 0, -1, 0, 1)          # arka ayağın kıl kenarı
isik = lambda c: (c[0] * 3 + c[1] * 5 + c[2] * 2) / 10


def temizle(m):
    m = m.copy()
    p, o = m.load(), m.copy().load()
    for (x0, y0, x1, y1), post in YARA:
        for y in range(y0, y1):
            for x in range(x0, x1):
                r, g, b, a = o[x, y]
                L, T = isik((r, g, b)), isik(post)
                pembe = r > g + 1 and L > 110                          # post yeşile çalar, yara kırmızıya
                if a and (pembe or L > 186):
                    k = (T + 10 + (min(L, 215) - T) * .18) / T          # soluk, çıplak ölü deri: posttan bir ton açık
                    p[x, y] = tuple(min(255, round(c * k)) for c in (post[0] + 2, post[1], post[2] + 5)) + (255,)
    for y in range(74, 98):
        for x in range(80, 97):
            if isik(o[x, y]) > 52:
                p[x, y] = o[x + 15, y + 1]
    for y in range(184, 216):
        for x in range(122, 138):
            if not o[x, y][3]:
                p[x, y] = (21, 24, 28, 255)
    for y in range(195, m.height):
        (ya, xa), (yb, xb) = next((a, b) for a, b in zip(ARKA, ARKA[1:]) if a[0] <= y < b[0] or b[0] == 270)
        u = round(xa + (xb - xa) * (y - ya) / (yb - ya)) + (TUY[y % len(TUY)] if y < 250 else 0)
        for x in range(u + 1, m.width):
            p[x, y] = (0, 0, 0, 0)
        if p[u, y][3]:
            p[u, y] = (6, 7, 9, 255)
            if p[u - 1, y][3] and y % 3:
                p[u - 1, y] = (10, 11, 14, 255)
    return m


def maske(boy, *cokgen):
    s = Image.new('L', boy)
    for c in cokgen:
        ImageDraw.Draw(s).polygon(c, fill=255)
    return s


def sec(m, s, kosul=lambda c: True):
    """Maskenin içinde kalan, koşula uyan pikseller"""
    p, q = m.load(), s.load()
    return {(x, y) for y in range(m.height) for x in range(m.width) if q[x, y] and p[x, y][3] and kosul(p[x, y])}


def parcalar(n):
    """Bağlı parçalar, büyükten küçüğe"""
    n, son = set(n), []
    while n:
        yig = [n.pop()]
        par = set(yig)
        while yig:
            x, y = yig.pop()
            for k in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if k in n:
                    n.remove(k)
                    par.add(k)
                    yig.append(k)
        son.append(par)
    return sorted(son, key=len, reverse=True)


buyuk = lambda n: parcalar(n)[0]


def kirintisiz(kat):
    """Ana parçadan kopuk kırıntılar, en çok değdiği katmana geçer."""
    kat, bos = [(ad, set(n)) for ad, n in kat], []
    for ad, n in kat:
        for i, par in enumerate(parcalar(n)):
            if len(par) < 70 or (ad in ('govde', 'yele', 'bas', 'demir') and i):
                n -= par
                bos.append(par)
    for par in sorted(bos, key=len):
        kom = {(x + a, y + b) for x, y in par for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))}
        max(kat, key=lambda t: (len(kom & t[1]), t[0] == 'bas'))[1].update(par)
    return kat


def katmanla(m):
    B = m.size
    g = lambda *c, k=lambda c: True: sec(m, maske(B, *c), k)
    dis = g([(38, 174), (46, 178), (59, 199), (66, 211), (56, 222), (47, 219), (43, 198)], k=lambda c: isik(c) > 70 and c[2] < c[0] + 8)
    dis |= g([(11, 195), (12, 175), (20, 166), (27, 169), (25, 186), (19, 191)])
    demir = g([(62, 103), (95, 113), (103, 130), (107, 145), (99, 162), (88, 174), (70, 169), (58, 172), (51, 180), (55, 195), (48, 212), (40, 200),
               (28, 189), (24, 183), (33, 166), (37, 145), (43, 114), (54, 106)]) - dis
    tasma = g([(117, 126), (124, 126), (134, 138), (139, 160), (138, 178), (138, 219), (136, 248), (105, 248), (105, 219), (113, 214), (123, 219),
               (123, 178), (117, 168), (113, 150), (107, 138), (111, 137), (119, 137)])
    bas = g([(0, 190), (22, 180), (36, 140), (42, 100), (62, 100), (92, 112), (101, 96), (119, 83), (125, 98), (121, 126), (108, 138), (116, 152), (121, 170), (123, 190),
             (120, 206), (112, 216), (92, 222), (60, 240), (30, 240), (0, 216)]) - dis - demir - tasma
    diken = g([(128, 50), (135, 51), (151, 74), (159, 94), (159, 102), (147, 104), (141, 99), (139, 79)], [(180, 40), (184, 44), (182, 90), (172, 93), (162, 87), (162, 77), (169, 67), (174, 50)],
              [(200, 46), (204, 51), (201, 81), (195, 85), (185, 82), (184, 72), (192, 63), (197, 51)], k=lambda c: isik(c) > 66)
    kuyruk = g([(335, 105), (350, 96), (384, 96), (384, 158), (350, 158), (350, 120), (337, 117)])
    uzak = g([(122, 271), (122, 222), (138, 218), (181, 218), (188, 236), (172, 250), (165, 271)], k=lambda c: isik(c) < 60) | g([(232, 271), (232, 204), (262, 197), (289, 195), (292, 214), (285, 262)], k=lambda c: isik(c) < 60)
    on = dis | demir | tasma | bas | diken | kuyruk | uzak
    yele = buyuk(g([(50, 110), (50, 0), (300, 0), (300, 84), (262, 90), (214, 101), (196, 118), (186, 140), (188, 170), (182, 218), (100, 218)], k=lambda c: isik(c) < 66) - on)
    govde = g([(0, 0), (384, 0), (384, 271), (0, 271)]) - on - yele
    return [('uzak_bacak', uzak), ('kuyruk', kuyruk), ('govde', govde), ('yele', yele), ('diken', diken), ('tasma', tasma), ('bas', bas), ('demir', demir), ('dis', dis)]


DOLGU = {'uzak_bacak': 14, 'kuyruk': 5, 'govde': 40, 'yele': 22, 'bas': 60}   # örtülü yere kendi rengiyle kaç piksel uzar


def doldur(m, kat):
    """Her katman yalnız ÜSTÜNDEKİLERİN örttüğü yere, en yakın kendi rengiyle uzar: tam giyimde görünmez."""
    p, son = m.load(), {}
    for i, (ad, n) in enumerate(kat):
        ust = set().union(*(k for _, k in kat[i + 1:]), set())
        renk, sinir = {q: p[q] for q in n}, set(n)
        for _ in range(DOLGU.get(ad, 0)):
            yeni = {}
            for x, y in sinir:
                for k in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if k in ust and k not in renk and k not in yeni:
                        yeni[k] = renk[x, y]
            renk.update(yeni)
            sinir = set(yeni)
        im = Image.new('RGBA', m.size)
        q = im.load()
        for k, c in renk.items():
            q[k] = c
        son[ad] = im
    return son


if __name__ == '__main__':
    m = temizle(Image.open(K + 'domuz_v1b.png').convert('RGBA'))
    m.save(K + 'domuz_v2.png')
    kat = kirintisiz(katmanla(m))
    son = doldur(m, kat)
    os.makedirs(K + 'katman', exist_ok=True)
    b = Image.new('RGBA', m.size)
    for i, (ad, n) in enumerate(kat):
        son[ad].save(f'{K}katman/{i:02d}_{ad}.png')
        b.alpha_composite(son[ad])
        print(ad, len(n))
    assert ImageChops.difference(b, m).getbbox(alpha_only=False) is None, 'katmanlar birleşince aynı değil'
    print('birleşim v2 ile birebir aynı')
    R = [(230, 80, 80), (80, 200, 90), (90, 120, 240), (240, 200, 60), (230, 90, 220), (70, 220, 220), (250, 150, 60), (160, 100, 240), (255, 255, 255)]
    e = Image.new('RGB', m.size, (30, 30, 34))
    q = e.load()
    for (ad, n), r in zip(kat, R):
        for k in n:
            v = .45 + isik(m.getpixel(k)) / 460
            q[k] = tuple(min(255, round(c * v)) for c in r)
    s = Image.new('RGB', (m.width * 4 + 20, m.height * 4 + 10), D.ZEMIN)
    u = m.resize((m.width * 2, m.height * 2), 0)
    s.paste(u, (0, 0), u)
    s.paste(e.resize(u.size, 0), (m.width * 2 + 20, 0))
    for i, ad in enumerate(('govde', 'yele', 'bas', 'uzak_bacak')):
        w = son[ad]
        s.paste(w, (i * 392, m.height * 2 + 10), w)
    s.save(K + 'domuz_katman_denetim.png')
    D.sayfa(m, K + 'domuz_v2_karsilastirma.png', 'Kül Domuzu, temizlenmiş: Körmös ve çırakla yan yana')
