"""Okçu Körmös v9: sargılı yüz, insan biçiminde baş (kredisiz, yerel).
Yandan, sola bakar. En öndeki nokta burun (bezin altında); çene burundan geride, ağızda şişkinlik yok.
Kaş belirgin, göz çukuru kaşın altında ve içeride; kaşla başlık arasında ince alın payı. Kafatası arkaya ve yukarı dolu.
1: dik sivri keçe börk + koyu bez; 2: aynı börk + soluk kemik rengi bez (bacak sargıları gibi); 3: yatık takke + koyu bez.
Gövde, yay, sadak, kelepçe v7-1'den aynen (v8 kurulumu). Delik denetimi: başın içinde saydam piksel sayılır."""
import math, random
from PIL import Image, ImageDraw, ImageChops, ImageFilter
import okcu_kormos_v8_baslar as V
from okcu_kormos_v8_baslar import Q, boya, cizgi, kontur, doku, katman, sil, t, CIZ, KECE, TEN, OX, OY, TW, TH
O = V.O
BEZ_KOYU = [(22,23,26),(30,31,34),(40,40,43),(51,51,53),(63,62,63),(77,75,75),(92,89,87)]
BEZ_KEMIK = [(66,64,58),(90,87,79),(114,110,100),(138,134,122),(160,156,144),(181,177,165),(200,197,186)]
# ---------------- başın parçaları (v4 koordinatı) ----------------
KAFA = [(296,186),(300,168),(330,150),(380,140),(440,144),(490,166),(516,206),(522,250),(512,300),(480,330),(420,346),(330,346),(304,330),(288,318),(286,290),(274,268),(272,262),(284,244),(292,214)]
def taban():
    """Bütün başın altında tek parça, delik bırakmayan ten tabanı."""
    k = katman(); boya(k, KAFA, t(7)); return k
def yuz_ust(k):
    """Alın payı, kaş kemiği, iki göz çukuru, şakak. Göz çukuru kaşın altında ve içeride."""
    alin = [(296,188),(300,176),(440,176),(440,246),(300,246),(290,222),(290,208)]
    boya(k, alin, t(7)); doku(k, alin, TEN, adim=9, tohum=31, taban=lambda x, y: 8 + (x < 320) * 2 - (x > 380) * 3 - (y > 226) * 2)
    boya(k, [(289,206),(296,198),(372,196),(380,206),(370,212),(300,212)], t(10))             # kaş kemiği: önde hafif çıkıntı
    cizgi(k, [(290,205),(330,201),(372,202)], t(14), 4)
    cizgi(k, [(296,212),(330,212),(370,214)], t(3), 4)                                        # kaşın altındaki gölge
    boya(k, [(305,217),(312,217),(313,226),(310,234),(306,234),(304,226)], (8, 8, 10, 255))   # uzaktaki göz çukuru: küçük, burun kökünün ardında
    boya(k, [(326,214),(360,213),(371,222),(370,236),(358,245),(338,246),(326,240),(321,228)], (8, 8, 10, 255))   # yakındaki göz çukuru: iri
    boya(k, [(290,214),(301,214),(300,240),(292,244),(288,230)], t(9))                       # burun kökü (profilde, çukurun önünde)
    cizgi(k, [(318,216),(319,240)], t(11), 4)                                                 # iki çukur arasındaki kemik
    cizgi(k, [(330,247),(364,246)], t(10), 3)                                                 # elmacığın üst kenarı
    cizgi(k, [(372,212),(386,226),(390,244)], t(5), 4)                                        # şakak çukuru
    return k
def bez(k, ramp, tohum, arka_yukari=False):
    """Burnu, ağzı, çeneyi ve boynu saran bez. Ön çizgi: burun sırtı -> burun ucu (en önde) -> geriye inen ağız ve çene."""
    on = [(304,244),(294,242),(284,248),(276,255),(270,262),(272,268),(280,273),(286,277),(287,290),(285,302),(284,310),(289,320),(304,330),(318,338),(324,350)]
    alt = [(346,358),(372,364),(400,358),(426,366),(452,360),(478,366),(504,358)]
    arka = [(522,330),(524,280),(520,246)] if not arka_yukari else [(524,320),(528,260),(520,206),(500,184)]
    ust = [(470,240),(430,246),(392,248),(356,250),(326,248)] if not arka_yukari else [(470,190),(440,196),(420,236),(392,248),(356,250),(326,248)]
    P = on + alt + arka + ust
    boya(k, P, ramp[3] + (255,))
    rnd = random.Random(tohum)
    doku(k, P, ramp, adim=9, tohum=tohum, taban=lambda x, y: 3 + (x < 300) + (y < 270 and x < 330) - (x > 470) - (y > 350))
    # sargı katları: eğimleri ve aralıkları farklı, biri ötekinin üstüne biner; altlarında gölge, üst kenarlarında ışık
    katlar = [[(272,262),(300,268),(340,262),(386,258),(430,262),(476,278),(518,300)],
              [(284,290),(312,298),(346,290),(384,296),(420,288),(462,300),(506,318),(522,330)],
              [(290,318),(330,322),(362,334),(398,326),(446,330),(494,344)],
              [(318,340),(346,350),(380,344),(412,352),(452,346),(500,352)]]
    if arka_yukari: katlar.insert(0, [(392,250),(430,240),(470,222),(500,214),(522,236)])
    for j, kat in enumerate(katlar):
        kat = [(x, y + rnd.randint(-3, 3)) for x, y in kat]
        cizgi(k, [(x, y + 5) for x, y in kat], ramp[1] + (255,), 6)                             # kat altı gölge
        cizgi(k, kat, CIZ, 3)
        n = len(kat) - rnd.randint(1, 2); cizgi(k, [(x + 1, y - 5) for x, y in kat[:n]], ramp[5] + (255,), 3)   # kat üstü ışık
    for a, b in (((330,272),(346,286)), ((398,268),(392,286)), ((352,306),(368,316)), ((440,308),(452,326)),
                 ((312,336),(320,346)), ((470,284),(480,300)), ((400,340),(394,354))):          # buruşuk ve yırtık izleri
        cizgi(k, [a, b], ramp[1] + (255,), 4)
    cizgi(k, [(276,257),(290,250),(310,252)], ramp[6] + (255,), 3)                            # burun sırtının ışığı
    cizgi(k, [(278,272),(290,278),(302,282)], ramp[1] + (255,), 4)                            # burun altının gölgesi
    cizgi(k, [(288,296),(300,298)], ramp[2] + (255,), 3)                                      # dudakların bezdeki izi
    cizgi(k, [(286,306),(296,310)], ramp[5] + (255,), 3)                                      # çene ucunun ışığı
    cizgi(k, [(306,326),(330,334)], ramp[1] + (255,), 4)                                      # çene altı gölgesi
    for x0, y0 in ((350,360),(378,364),(404,360),(430,366),(456,362),(482,366)):              # alt kenarda saçak
        cizgi(k, [(x0, y0), (x0 + rnd.randint(-4, 4), y0 + rnd.randint(8, 14))], ramp[2] + (255,), 4)
    return k
def uc(ramp, tohum):
    """Enseden sarkan uç: omuz eklemine (598,372) binmez, x 548'de biter."""
    k = katman(); rnd = random.Random(tohum)
    P = [(500,300),(520,306),(536,336),(546,372),(540,396),(528,392),(522,370),(512,342)]
    boya(k, P, ramp[2] + (255,)); boya(k, [(518,312),(532,330),(544,372),(538,390),(530,372)], ramp[1] + (255,))
    cizgi(k, [(506,304),(518,340),(526,376)], ramp[4] + (255,), 3)
    for x0, y0 in ((524,392),(532,396),(540,394)): cizgi(k, [(x0, y0), (x0 + rnd.randint(-3, 3), y0 + 12)], ramp[2] + (255,), 4)
    return kontur(k, 3)
def bork(k):
    """Dik sivri keçe börk: ucu dik ve hafif küt, kıvrılmaz, geriye yatmaz; dar kenar bandı; enseye inen kulaklık."""
    kul = [(426,180),(480,180),(504,214),(518,262),(516,306),(494,318),(468,306),(450,268),(432,222)]
    kk = katman(); boya(kk, kul, KECE[2] + (255,)); doku(kk, kul, KECE, tohum=41, taban=lambda x, y: 2 - (x > 490) + (x < 450))
    cizgi(kk, [(446,222),(462,268),(480,308)], KECE[0] + (255,), 4); cizgi(kk, [(436,186),(470,190)], KECE[4] + (255,), 3)
    k.alpha_composite(kontur(kk, 3))
    govde = [(300,186),(301,150),(308,110),(322,72),(342,40),(366,16),(388,6),(404,8),(416,22),(434,56),(452,96),(466,140),(474,186)]   # dışa dolgun (kukuleta gibi), ucu dik ve küt
    kb = katman(); boya(kb, govde, KECE[3] + (255,))
    doku(kb, govde, KECE, tohum=43, taban=lambda x, y: 3 + (x < 360) - (x > 440) + (y < 60))
    cizgi(kb, [(318,150),(326,96),(350,46),(380,16)], KECE[5] + (255,), 4)                  # önden gelen ışık
    cizgi(kb, [(400,12),(416,60),(430,120),(436,184)], KECE[1] + (255,), 4)                 # keçenin dikişi
    boya(kb, [(296,170),(478,170),(482,190),(296,192)], KECE[1] + (255,))                    # dar kenar bandı (geniş kenar yok)
    cizgi(kb, [(298,174),(478,174)], KECE[4] + (255,), 3)
    for x0 in range(306, 476, 18): cizgi(kb, [(x0, 182), (x0 + 6, 182)], KECE[0] + (255,), 2)   # band dikişi
    k.alpha_composite(kontur(kb, 3))
    return k
def takke(k):
    """C'nin yatık takkesi, dolu kafatasının üstüne oturur."""
    tak = [(294,192),(300,168),(326,146),(372,132),(424,132),(470,146),(504,172),(516,206),(486,210),(440,196),(380,190)]
    kt = katman(); boya(kt, tak, KECE[3] + (255,))
    doku(kt, tak, KECE, tohum=5, taban=lambda x, y: 3 + (y < 150) - (x > 460))
    cizgi(kt, [(300,190),(360,184),(430,192),(492,206)], KECE[1] + (255,), 5)
    cizgi(kt, [(330,148),(372,136),(414,136)], KECE[5] + (255,), 4)
    k.alpha_composite(kontur(kt, 3)); return k
def bas_kur(tur):
    def fn(ust):
        sil(ust, [(240,-20),(600,-20),(600,206),(560,330),(548,366),(470,366),(432,348),(330,346),(300,340),(262,330),(262,206),(240,206)])
        ramp = BEZ_KEMIK if tur == 2 else BEZ_KOYU
        on = katman(); on.alpha_composite(taban()); yuz_ust(on)
        on.alpha_composite(uc(ramp, 7))
        kb = katman(); bez(kb, ramp, 13 + tur, arka_yukari=(tur == 3)); on.alpha_composite(kontur(kb, 3))
        if tur == 3: takke(on)
        else: bork(on)
        # dış çizgi: alın ve kaş (bezin ve başlığın arasında kalan ten)
        cizgi(on, [(298,190),(294,200),(289,206),(292,214),(298,228),(300,242)], CIZ, 4)
        return ust, on
    return fn
TURLER = {1: bas_kur(1), 2: bas_kur(2), 3: bas_kur(3)}
def bas_katmani(tur):
    f = V.T.KALINLIK[1]; ust = V.T.tuval(V.T.sik_bel(V.T.sik(V.T.UST4, f['sag'], f['on']), f['bel']))
    return TURLER[tur](ust)[1]
def delik(r339, bas339):
    """Başın içindeki saydam pikseller: başın dolu gölgesinin (dıştan taşkınla bulunur) içinde, birleşik resimde alfası 0 olanlar."""
    a = bas339.getchannel('A').point(lambda v: 255 if v else 0); w, h = a.size
    dis = Image.new('L', (w + 2, h + 2), 0); dis.paste(a, (1, 1)); ImageDraw.floodfill(dis, (0, 0), 128)
    dolu = dis.crop((1, 1, w + 1, h + 1)).point(lambda v: 0 if v == 128 else 255)
    bos = r339.getchannel('A').point(lambda v: 255 if v == 0 else 0)
    return sum(1 for v in ImageChops.multiply(dolu, bos).tobytes() if v)
if __name__ == '__main__':
    for tur, fn in TURLER.items():
        o, g = V.kur8(fn); r = V.indir(o); r.save(O + f'okcu_v9_{tur}_339tuval.png'); V.isik(r).save(O + f'okcu_v9_{tur}_339tuval_isik.png')
        b = V.indir(bas_katmani(tur)); b.save(O + f'okcu_v9_{tur}_bas339.png')
        u = g.copy(); u.alpha_composite(bas_katmani(tur)); gb = V.indir(u).getbbox()
        print(tur, 'boy (339 ölçekte):', gb[3] - gb[1], ' baştaki delik:', delik(r, b))
