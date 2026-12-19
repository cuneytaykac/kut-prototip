"""Körmös v5 taslağı = onaylı v4 + toparlama (kül yok, eğri kayış, halka kelepçe, ten bir basamak açık). Üretim referansları da burada.
Çıktı: kormos/kormos_v5_{beden,giyim,bas,silah,eller,goz_isik,taslak,ref_silahsiz,ref_balta,onizleme}.png"""
import yerel_v4 as V
from yerel_v4 import *
from duzeltme import font, koy, ZEMIN, KOYU, YAZI
from taslak import kucuk
DUZ = (40, 190, 80)          # referans zemini: kes_yesil ile ayrılır; gri zemin gri tene karışıyordu
def ac_ten(im):
    U = RAMPA + [(181, 187, 184)]; p = im.load()
    for y in range(TUV[1]):
        for x in range(TUV[0]):
            c = p[x, y]
            if c[3] and c[:3] in RAMPA[4:]: p[x, y] = U[RAMPA.index(c[:3]) + 1] + (255,)
    return im
V.V5 = True; g = beden(); R = {'beden': g, 'giyim': giyim(g), 'bas': bas(), 'silah': silah(), 'goz_isik': goz()}; ac_ten(g); p = g.load()
for x, y in ((226, 119), (227, 119), (231, 118), (234, 117), (235, 117), (229, 121)): p[x, y] = (150, 155, 158, 255)      # omuz başında birkaç kül pikseli
R['eller'] = eller(g); e = R['eller'].load()
for y in range(205, 215):
    for x in range(330, 372): e[x, y] = (0, 0, 0, 0)
for k, im in R.items(): im.save(KL + f'kormos_v5_{k}.png')
A = ust(R, SIRA); A.save(KL + 'kormos_v5_taslak.png')
def ref(im, ad, z, pay=60):
    q = im.crop(im.getbbox()); q = q.resize((q.width * z, q.height * z), 0); n = max(q.size) + 2 * pay; s = Image.new('RGB', (n, n), DUZ); s.paste(q, ((n - q.width) // 2, (n - q.height) // 2), q); s.save(KL + ad); return s.size
print(ref(ust(R, ('beden', 'giyim', 'bas')), 'kormos_v5_ref_silahsiz.png', 4), ref(R['silah'], 'kormos_v5_ref_balta.png', 4))
E = Image.new('RGBA', TUV)
for k in SIRA: E.alpha_composite(ac('v4_' + k))
kirp = lambda o: o.crop(o.getbbox()); F = [('v4 (onaylı)', kirp(E)), ('v5', kirp(A)), ('ÇIRAK', kirp(Image.open(K + '../../character/player_demirci/hedef_294.png').convert('RGBA')))]
W = 80 + sum(i.width * 2 + 60 for _, i in F); s = Image.new('RGB', (W, 1960), (238, 240, 240)); d = ImageDraw.Draw(s); d.text((40, 16), 'Körmös v5: küçük toparlama', font=font(44, True), fill=YAZI)
d.rectangle((0, 130, W, 850), fill=ZEMIN); d.rectangle((0, 850, W, 862), fill=KOYU); x = 40
for ad, im in F: d.text((x, 84), ad, font=font(32, True), fill=YAZI); koy(s, im.resize((im.width * 2, im.height * 2), 0), x, 850); x += im.width * 2 + 60
d.text((40, 885), 'Yakından: v4 ve v5', font=font(32, True), fill=YAZI)
for i, im in enumerate((E, A)): q = im.crop((172, 40, 376, 226)).resize((204 * 3, 186 * 3), 0); X = 40 + i * 640; d.rectangle((X, 935, X + 612, 935 + 558), fill=ZEMIN); s.paste(q, (X, 935), q)
d.text((40, 1520), 'Oyundaki boy', font=font(32, True), fill=YAZI); P = W // 2 - 50
for j, (gok, yr) in enumerate(((ZEMIN, KOYU), ((62, 68, 75), (32, 34, 40)))):
    x0 = 40 + j * (P + 20); d.rectangle((x0, 1570, x0 + P, 1910), fill=gok); d.rectangle((x0, 1900, x0 + P, 1920), fill=yr); X = x0 + 30
    for _, im in F: q = kucuk(im); koy(s, q, X, 1900); X += q.width + 50
s.save(KL + 'kormos_v5_onizleme.png'); print(s.size)
