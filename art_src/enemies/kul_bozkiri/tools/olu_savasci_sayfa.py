"""kormos/olu_savasci_onizleme.png"""
from PIL import Image, ImageDraw
from duzeltme import font, koy, ZEMIN, KOYU, YAZI
from olu_savasci import *
from taslak import ok, kucuk
KOL = 312 / 763                      # miğfer kubbesinden ayağa 763 px -> çizimde 312 px
SOLUK = (90, 94, 100); MAVI = (34, 92, 128); KIRMIZI = (176, 36, 30)
def kirp(o): return o.crop(o.getbbox())
if __name__ == '__main__':
    h, b, s = hazir(); kut = s.getbbox(); son = kirp(indir(s, KOL)); son.save(KL + 'olu_savasci_yerel.png')
    cir = kirp(Image.open(K + '../../character/player_demirci/hedef_294.png').convert('RGBA'))
    W = 3060; S = Image.new('RGB', (W, 1900), (238, 240, 240)); d = ImageDraw.Draw(S)
    d.text((40, 18), 'Körmös: Erlik’in ölü bozkır savaşçısı, yerel deneme', font=font(54, True), fill=YAZI)
    d.text((40, 94), 'Kredisiz. Örnek resim bilgisayarda düzenlendi, yeni üretim yok. Örnek önden bakıyor; oyunda tam YANDAN, sola dönük olacak.', font=font(29), fill=SOLUK)
    T = 1330; d.rectangle((0, 215, W, T), fill=ZEMIN); d.rectangle((0, T, W, T + 16), fill=KOYU)
    for x, y in ((40, 'Senin örneğin, olduğu gibi'), (950, 'Düzenlenmiş hâl'), (2560, 'Çırak, aynı ölçek')): d.text((x, 158), y, font=font(34, True), fill=YAZI)
    o = Image.open(ORNEK).convert('RGB').crop((115, 60, 815, 965)); k = KOL * 3; o = o.resize((round(o.width * k), round(o.height * k)), Image.LANCZOS); S.paste(o, (20, 215 + (T - 215 - o.height) // 2))
    q = son.resize((son.width * 3, son.height * 3), 0); fx, fy = 940, T - q.height; koy(S, q, fx, T); c = cir.resize((cir.width * 3, cir.height * 3), 0); koy(S, c, 2560, T)
    N = lambda X, Y: (fx + (X - kut[0]) * k, fy + (Y - kut[1]) * k)
    d.text((1790, 232), 'ÜRETİMDE DEĞİŞECEK', font=font(29, True), fill=KIRMIZI)
    L = [('YÜZ', ['daha kurumuş: çökük yanak,', 'dişleri örten ince dudak'], (545, 300), 290), ('KÜRK YAKA KALKAR', ['Baş Körmös’e saklı'], (640, 310), 425), ('TEK OMUZLUK', ['öteki omuz kumaş'], (690, 375), 530),
         ('PUL ZIRH YERİNE SADE KAFTAN', ['pul zırh Baş Körmös’ün'], (600, 440), 635), ('KOL', ['iki el balta sapında,', 'savaş duruşu'], (705, 560), 740), ('SADE ETEK', ['yırtık keçe, pul levhasız'], (650, 650), 880), ('YANDAN DURUŞ', ['bütün beden sola döner'], (685, 830), 1010)]
    for b0, sat, hed, y in L:
        d.text((1870, y), b0, font=font(27, True), fill=KIRMIZI)
        for i, t in enumerate(sat): d.text((1870, y + 35 + i * 33), t, font=font(27), fill=YAZI)
        ok(d, (1856, y + 22), N(*hed))
    d.text((1870, 1130), 'YERELDE YAPILDI', font=font(27, True), fill=MAVI)
    for i, t in enumerate(('kül ten · sönük göz · soğuk renk', 'boynuzsuz miğfer · zeminsiz', 'balta, örgü, zincir olduğu gibi')): d.text((1870, 1166 + i * 33), t, font=font(27), fill=YAZI)
    d.text((40, 1370), 'Oyundaki boy (çırak 147 px, Körmös miğferin sivri ucu hariç 156 px): açık ve koyu zemin, düz gölge', font=font(32, True), fill=YAZI)
    for j, (gok, yr) in enumerate(((ZEMIN, KOYU), ((92, 99, 105), (40, 42, 48)))):
        x0 = 40 + j * 1010; t = 1430; d.rectangle((x0, t, x0 + 970, t + 230), fill=gok); d.rectangle((x0, t + 230, x0 + 970, t + 255), fill=yr)
        for i, im in enumerate((cir, son)): koy(S, kucuk(im), x0 + 60 + i * 190, t + 230)
        for i, im in enumerate((cir, son)):
            g = Image.new('RGBA', im.size, (24, 25, 29, 255)); g.putalpha(im.getchannel('A')); koy(S, kucuk(g), x0 + 520 + i * 190, t + 230)
    d.rectangle((2060, 1430, 3020, 1685), fill=ZEMIN)
    for i, t in enumerate(('Sıradan Körmös: boynuzsuz miğfer, tek omuzluk, kaftan,', 'kuşak, yırtık etek, balta, kopuk zincir.', 'Baş Körmös: boynuz ya da tuğ, kürk yaka, pul zırh,', 'iki omuzluk, daha iri beden ve balta.')): d.text((2085, 1455 + i * 50), t, font=font(30), fill=YAZI)
    S.crop((0, 0, W, 1730)).save(KL + 'olu_savasci_onizleme.png'); print(son.size, cir.size)
