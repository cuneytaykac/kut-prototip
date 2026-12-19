"""taslak_v1.png (değişecek yerler işaretli, siluet karalamaları) ve referans/ resimleri. Yalnız Pillow, üretim yok."""
import math
from concurrent.futures import ProcessPoolExecutor
from PIL import Image, ImageDraw
from kes import K
from duzeltme import hazir, font, koy, ZEMIN, KOYU, YAZI
from netlestirme import ton
from karalama import kormos, domuz, golge
A, KIRMIZI, SOLUK = (.985, 1, 1.03), (190, 40, 34), (90, 94, 100)

def ref(im, ad, boyut, kat=3):
    """Düz gri zeminde tek figür."""
    b = im.resize((im.width * kat, im.height * kat), 0); t = Image.new('RGB', boyut, (154, 156, 159))
    t.paste(b, ((boyut[0] - b.width) // 2, boyut[1] - 110 - b.getbbox()[3]), b); t.save(K + 'referans/' + ad)
def ok(d, a, b):
    d.line((*a, *b), fill=KIRMIZI, width=5); u = math.atan2(b[1] - a[1], b[0] - a[0])
    d.polygon([b] + [(b[0] - 24 * math.cos(u + s), b[1] - 24 * math.sin(u + s)) for s in (-.42, .42)], fill=KIRMIZI)
def not_(d, x, y, satirlar, hedef=None, cikis=None, renk=KIRMIZI):
    for i, s in enumerate(satirlar): d.text((x, y + i * 33), s, font=font(27, i == 0), fill=renk if i == 0 else YAZI)
    if hedef: ok(d, cikis, hedef)
def kucuk(im):
    q = im.convert('RGBa').resize((im.width // 2, im.height // 2), Image.BOX).convert('RGBA')
    q.putalpha(im.getchannel('A').resize(q.size, Image.BOX).point(lambda z: 255 if z > 127 else 0)); return q

if __name__ == '__main__':
    with ProcessPoolExecutor(3) as e: cir, kor, dom = e.map(hazir, ('cirak_v2', 'kormos_v2', 'domuz_v2'))
    KR, DM = ton('kormos_v2', kor, A), ton('domuz_v2', dom, A)
    S = {t: kormos(t) for t in ('capraz', 'alcak', 'dik')}; B = kormos('capraz', True); D = {t: domuz(DM, t) for t in 'ABC'}
    ref(D['A'], 'domuz_govde.png', (1600, 1200))
    W, kn = 2760, 40; s = Image.new('RGB', (W, 2360), (238, 240, 240)); d = ImageDraw.Draw(s)
    d.text((kn, 20), 'Taslak 1: heybetli Körmös, gerçek yaban domuzu', font=font(52, True), fill=YAZI)
    d.text((kn, 90), '19 Aralık 2026 · kredisiz · katı beden, mavi yok, savaşçı duruş · gri A, ışık 1 (öneri)', font=font(27), fill=SOLUK)
    d.text((kn, 138), '1. Eldeki çizim: neresi kalır, neresi değişir', font=font(40, True), fill=YAZI)
    T = 1000; d.rectangle((0, 205, W, T), fill=ZEMIN); d.rectangle((0, T, W, T + 26), fill=KOYU)
    iki = lambda im: im.resize((im.width * 2, im.height * 2), 0)
    koy(s, iki(cir), 40, T); koy(s, iki(KR), 620, T); koy(s, iki(DM), 1640, T); ky = T - KR.getbbox()[3] * 2; dy = T - DM.getbbox()[3] * 2
    not_(d, 300, 240, ['SİLAH DEĞİŞİR', 'omuzdan iner, iki elle', 'önde tutulur; kazma', 'yerine kazma-balta'], (655, ky + 190), (560, 375))
    not_(d, 300, 520, ['IŞIK KÜÇÜK', 'sönük; yalnız saldırıda', 'turkuaz parlar'], (755, ky + 215), (560, 580))
    not_(d, 300, 770, ['DURUŞ DEĞİŞİR', 'ayaklar açık, ağırlık', 'bacaklarda'], (770, T - 150), (560, 825))
    not_(d, 1060, 240, ['KALIR', 'omuz demiri, çatlak', 'kabuk, kopuk zincir,', 'belde görünen kemik,', 'bilek sargısı, keçe'], renk=(24, 104, 62))
    not_(d, 1330, 560, ['KAFA DEĞİŞİR', 'gergedan değil, uzun', 'burunlu yaban domuzu;', 'dişler alt çeneden'], (1690, dy + 330), (1600, 680))
    not_(d, 2330, 600, ['GÖVDE UZAR', 'çırağın boyunun', '1,3 katı (şimdi 1,03)'], (2245, dy + 290), (2322, 660))
    not_(d, 2330, 800, ['ÇAPRAZ KEMİK KALKAR', 'yerine kapalı kabuk'], (2110, dy + 345), (2322, 830))
    not_(d, 1760, 240, ['KALIR', 'iri sırt dikenleri, yüksek omuz,', 'kaburga oyuğu, alın demiri'], renk=(24, 104, 62))
    y = 1060; d.text((kn, y), '2. Siluet karalamaları (yalnız yön gösterir, oyuna girecek çizim değil)', font=font(40, True), fill=YAZI)
    T = y + 590; d.rectangle((0, y + 130, W, T), fill=ZEMIN); d.rectangle((0, T, W, T + 20), fill=KOYU)
    x = 40
    for im, b, a in ((cir, 'Çırak', 'ölçü'), (S['capraz'], 'K1 · Çapraz önde', 'öneri'), (S['alcak'], 'K2 · Arkada alçak', 'savurmaya hazır'), (S['dik'], 'K3 · Önde dik', 'nöbetçi'), (B, 'Baş Körmös', 'elit: boy, miğfer, zırh')):
        d.text((x, y + 60), b, font=font(26, True), fill=YAZI); d.text((x, y + 92), a, font=font(23), fill=SOLUK); koy(s, im, x, T); x += max(im.width, 235) + 22
    for t, b, a in (('A', 'D1 · Uzun kama', 'öneri'), ('B', 'D2 · Ağır kafa', 'iri diş'), ('C', 'D3 · Yere yakın', 'hamleye hazır')):
        d.text((x, y + 60), b, font=font(26, True), fill=YAZI); d.text((x, y + 92), a, font=font(23), fill=SOLUK)
        im = D[t]; koy(s, im, x, T); x += im.width + 14
    print('son x', x)
    y = T + 60; d.text((kn, y), '3. Oyundaki boyda: gölgeden tanınıyor mu?', font=font(40, True), fill=YAZI)
    for j, (gok, yr, b) in enumerate(((ZEMIN, KOYU, 'açık zemin'), ((92, 99, 105), (40, 42, 48), 'koyu zemin'))):
        x0 = kn + j * 1360; t = y + 70; d.rectangle((x0, t, x0 + 1320, t + 270), fill=gok); d.rectangle((x0, t + 270, x0 + 1320, t + 300), fill=yr)
        x = x0 + 30
        for im in (cir, KR, DM): q = kucuk(im); koy(s, q, x, t + 270); x += q.width + 45
        x += 30
        for im in (S['capraz'], D['A'], B):
            q = kucuk(golge(im, (44, 46, 52) if j == 0 else (24, 25, 29))); koy(s, q, x, t + 270); x += q.width + 45
        d.text((x0, t + 306), f'{b}: solda eldeki çizim, sağda K1, D1 ve Baş Körmös gölgesi', font=font(24), fill=SOLUK)
    s.crop((0, 0, W, y + 430)).save(K + 'taslak_v1.png'); print({k: i.size for k, i in {**S, **D, 'bas': B}.items()})
