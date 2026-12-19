"""referans/kormos_uretim.png: Körmös üretiminin TEK referansı. Gövde v2'den (gri A); istenmeyen her şey silindi
(göğüs ışığı, omuzdaki kazma, sarkan ve kalkık kol, çıplak ayak), yerine düz K1 karalaması kondu. Oyuna girmez. Yalnız Pillow."""
from PIL import Image, ImageDraw
from kes import K
from duzeltme import hazir
from netlestirme import ton
from karalama import Tuval, silah, GRI, KOYU, KEMIK, KARA
DX, G, YESIL = 106, 450, (63, 163, 91)
T = lambda y: G - 312 + y                 # 0 baş tepesi, 312 taban
CIZGI, CATLAK = (18, 14, 13, 255), (58, 60, 66, 255)

def govde(im):
    """v2 gövdesi: baş, boyun, göğüs, omuz demiri, bel kemiği, keçe kalır."""
    im = im.copy(); d = ImageDraw.Draw(im); p = im.load()
    # göğüs oyuğu ve ışık kapanır: kapalı, çatlak kabuk
    for y in range(80, 126):
        for x in range(74, 122):
            if p[x, y][3] and ((x - 93) ** 2 + (y - 102) ** 2) ** .5 < 25 and not (x > 110 and max(p[x, y][:3]) < 60):
                v = 132 - int(.9 * max(0, x - 90)) - int(.5 * max(0, y - 100)); p[x, y] = (v - 2, v, v + 4, 255)
    for n in ([(92, 82), (89, 92), (95, 101), (91, 112), (94, 122)], [(95, 101), (106, 106), (113, 102)], [(89, 92), (79, 96)]): d.line(n, fill=CATLAK, width=1)
    sil = lambda n: d.polygon(n, fill=(0, 0, 0, 0))
    sil([(0, 0), (90, 0), (90, 12), (80, 18), (79, 62), (85, 67), (93, 69), (91, 76), (77, 84), (73, 96), (74, 112), (79, 126), (79, 170), (84, 200), (0, 200)])   # kazma, kalkık kol, zincir
    sil([(114, 0), (191, 0), (191, 62), (146, 62), (133, 62), (122, 52), (114, 38)])                                                           # sapın arkası
    sil([(123, 117), (191, 112), (191, 330), (108, 330), (107, 186), (119, 170), (123, 150)])                                                  # sarkan kol, yakın bacak
    sil([(0, 196), (191, 196), (191, 330), (0, 330)])
    for y in range(18, 62):                                                # alın ve yüz çizgisi kazmanın altından tamamlanır
        x = next(i for i in range(191) if p[i, y][3]); p[x, y] = CIZGI
    # sönük göz ve sıkılı diş
    d.rectangle((86, 45, 88, 46), fill=(112, 120, 124, 255))
    d.rectangle((82, 56, 94, 61), fill=CIZGI)
    for x in (83, 86, 89, 92): d.rectangle((x, 57, x + 1, 58), fill=(176, 172, 160, 255)); d.rectangle((x, 60, x + 1, 60), fill=(150, 146, 136, 255))
    return im

def kur(v2):
    t = Tuval(440, 470)
    t.uzuv([(186, T(82), 13), (152, T(122), 13)], KOYU); t.uzuv([(152, T(122), 14), (140, T(98), 17), (134, T(82), 10)], KOYU)          # uzak kol
    t.uzuv([(226, T(176), 21), (256, T(236), 16), (264, T(262), 13)], KOYU); t.uzuv([(202, T(176), 22), (174, T(234), 17), (168, T(262), 14)], GRI)
    for x, r in ((266, (34, 36, 42, 255)), (166, KARA)):                                                                               # demir çizme
        t.cok([(x - 19, T(246)), (x + 18, T(242)), (x + 19, T(312)), (x - 42, T(312)), (x - 42, T(298)), (x - 20, T(286))], r)
        t.cok([(x - 22, T(246)), (x + 21, T(241)), (x + 21, T(251)), (x - 22, T(256))], (90, 96, 107, 255))
    t.cok([(184, T(150)), (234, T(150)), (248, T(204)), (238, T(222)), (230, T(210)), (220, T(230)), (210, T(212)), (200, T(226)), (192, T(210)), (182, T(218))], (58, 60, 65, 255))
    t.cok([(200, T(60)), (176, T(66)), (164, T(80)), (162, T(100)), (170, T(120)), (182, T(134)), (188, T(156)), (232, T(156)), (234, T(120)), (226, T(64))], GRI)   # göğüs dışarıda, geniş
    alt = t.bitir(); alt.alpha_composite(govde(v2), (DX, T(-14)))
    u = Tuval(440, 470); silah(u, (206, T(196)), (96, T(22)))
    u.uzuv([(247, T(100), 15), (256, T(144), 14)], GRI); u.uzuv([(256, T(144), 15), (226, T(158), 19), (192, T(172), 11)], GRI)           # iri önkol
    u.uzuv([(236, T(153), 19), (216, T(162), 17)], (44, 46, 52, 255))                                                                   # sargı
    u.top(188, T(172), 13, 12, GRI); u.top(133, T(82), 12, 11, KOYU)
    for i in range(4):                                                                                                                 # kopuk zincir
        u.top(206, T(184) + i * 10, 4.2, 5.6, KARA); u.top(206, T(184) + i * 10, 1.6, 2.8, KEMIK)
    alt.alpha_composite(u.bitir()); return alt.crop(alt.getbbox())

if __name__ == '__main__':
    o = kur(ton('kormos_v2', hazir('kormos_v2'), (.985, 1, 1.03), 0)); n = 4
    b = o.resize((o.width * n, o.height * n), 0); s = Image.new('RGB', (1664, 1664), YESIL)
    s.paste(b, ((1664 - b.width) // 2, 1664 - 200 - b.height), b); s.save(K + 'referans/kormos_uretim.png'); print(o.size)
