"""kormos/yerel_ornek_v3.png: saç örgüsü kaldırıldı, v2 / v3."""
from yerel_ornek import *
from duzeltme import font, koy, ZEMIN, KOYU, YAZI
from taslak import kucuk
ac = lambda k, e='': Image.open(KL + f'yerel_ornek_{k}{e}.png').convert('RGBA'); kirp = lambda o: o.crop(o.getbbox())
Y = {k: ac(k) for k in set(SA + SB)}; E = dict(Y, **{k: ac(k, '_v2') for k in ('govde', 'orgu', 'bas')}); ES = lambda S: tuple(x for k in S for x in (('orgu', k) if k == 'bas' else (k,)))
F = [('ÇIRAK', kirp(Image.open(K + '../../character/player_demirci/hedef_294.png').convert('RGBA'))), ('A', kirp(ust(Y, SA))), ('B', kirp(ust(Y, SB)))]
W = 1840; s = Image.new('RGB', (W, 1960), (238, 240, 240)); d = ImageDraw.Draw(s)
d.text((40, 18), 'Körmös yerel taslağı: saç örgüsü kaldırıldı', font=font(46, True), fill=YAZI)
for i, (ad, R, S) in enumerate((('A v2', E, ES(SA)), ('A v3', Y, SA), ('B v2', E, ES(SB)), ('B v3', Y, SB))):
    q = ust(R, S).crop((220, 38, 328, 150)); q = q.resize((q.width * 4, q.height * 4), 0); x = 40 + i * 445; d.text((x, 90), ad, font=font(32, True), fill=YAZI); d.rectangle((x, 140, x + q.width, 140 + q.height), fill=ZEMIN); s.paste(q, (x, 140), q)
T = 1380; d.rectangle((0, 650, W, T), fill=ZEMIN); d.rectangle((0, T, W, T + 12), fill=KOYU); x = 60
for ad, im in F: d.text((x, 606), ad, font=font(32, True), fill=YAZI); koy(s, im.resize((im.width * 2, im.height * 2), 0), x, T); x += im.width * 2 + 100
d.text((40, 1410), 'Oyundaki boy', font=font(32, True), fill=YAZI)
for j, (gok, yr) in enumerate(((ZEMIN, KOYU), ((92, 99, 105), (40, 42, 48)))):
    x0 = 40 + j * 890; d.rectangle((x0, 1465, x0 + 870, 1900), fill=gok); d.rectangle((x0, 1890, x0 + 870, 1910), fill=yr); X = x0 + 40
    for _, im in F: q = kucuk(im); koy(s, q, X, 1890); X += q.width + 90
s.save(KL + 'yerel_ornek_v3.png')
