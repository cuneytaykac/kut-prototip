"""Körmös v6: üretilen silahsız gövde (ham -> yeşil kesme -> küçültme) ve karşılaştırma sayfası. Parça boyanmaz; yalnız yeşil sızıntısı alınır."""
from yerel_ornek import *
from duzeltme import font, koy, ZEMIN, KOYU, YAZI
from taslak import kucuk
ac = lambda k: Image.open(KL + k).convert('RGBA'); kirp = lambda o: o.crop(o.getbbox())
RF = Image.new('RGBA', TUV)
for k in ('beden', 'giyim', 'bas'): RF.alpha_composite(ac(f'kormos_v5_{k}.png'))
KU = RF.getbbox()                                                        # referansın tuvaldeki kutusu: 328 px = sivri uçla boy (uçsuz ~312)
def kucult():
    h = kes_yesil('kormos_v6_govde_ham.png'); o = h[0]; b = o.getbbox(); W, H = KU[2] - KU[0], KU[3] - KU[1]; q = o.crop(b); p = q.load()
    print('parça', len(h), 'ham kutu', b, 'hücre', round(q.width / W, 3), round(q.height / H, 3)); k = q.height / H; W = round(q.width / k); s = Image.new('RGBA', (W, H)); sp = s.load()
    for y in range(H):                                                   # her hücrenin ortası okunur: kenar yumuşaması karışmaz
        for x in range(W):
            c = [p[X, Y] for X in range(int((x + .25) * k), min(q.width, int((x + .75) * k) + 1)) for Y in range(int((y + .25) * k), min(q.height, int((y + .75) * k) + 1))]; d = [v for v in c if v[3]]
            if len(d) * 2 > len(c):
                r, g, b_ = (sorted(v[i] for v in d)[len(d) // 2] for i in range(3)); sp[x, y] = (r, min(g, max(r, b_) + 3), b_, 255)
    t = Image.new('RGBA', TUV); t.alpha_composite(s, (KU[2] - W, KU[1])); return t
def kayma(a, b):
    """İki silüetin en iyi örtüşmesi: (pay, dx, dy)"""
    A, B = a.getchannel('A'), b.getchannel('A'); en = (0,)
    for dx in range(-6, 7):
        for dy in range(-4, 5):
            c = ImageChops.offset(B, dx, dy); n = sum(1 for v in ImageChops.multiply(A, c).tobytes() if v); u = sum(1 for v in ImageChops.lighter(A, c).tobytes() if v); en = max(en, (n / u, dx, dy))
    return en
if __name__ == '__main__':
    g = kucult(); n = kayma(RF, g); print('örtüşme', n); g = ImageChops.offset(g, n[1], n[2]); g.save(KL + 'kormos_v6_govde.png')
    B = g.copy(); B.alpha_composite(ac('kormos_v5_silah.png')); el = Image.new('RGBA', TUV); el.paste(g, (0, 0), ac('kormos_v5_eller.png').getchannel('A')); B.alpha_composite(el)
    F = [('Referans (v5)', kirp(RF)), ('Üretilen', kirp(g)), ('Üretilen + yerel balta', kirp(B)), ('ÇIRAK', kirp(ac('../../../character/player_demirci/hedef_294.png')))]
    W = 80 + sum(i.width * 2 + 60 for _, i in F); s = Image.new('RGB', (W, 2080), (238, 240, 240)); d = ImageDraw.Draw(s); yaz = lambda x, y, m, b=32: d.text((x, y), m, font=font(b, True), fill=YAZI)
    yaz(40, 16, 'Körmös silahsız gövde: üretilen ve referansı', 44); d.rectangle((0, 130, W, 850), fill=ZEMIN); d.rectangle((0, 850, W, 862), fill=KOYU); x = 40
    for ad, im in F: yaz(x, 84, ad); koy(s, im.resize((im.width * 2, im.height * 2), 0), x, 850); x += im.width * 2 + 60
    yaz(40, 885, 'Yakından: referans ve üretilen'); x = 40
    for im, k, z in ((RF, (232, 38, 358, 176), 4), (g, (232, 38, 358, 176), 4), (B, (160, 110, 300, 248), 4)): q = im.crop(k); q = q.resize((q.width * z, q.height * z), 0); d.rectangle((x, 935, x + q.width, 935 + q.height), fill=ZEMIN); s.paste(q, (x, 935), q); x += q.width + 25
    yaz(40, 1520, 'Oyundaki boy'); P = W // 2 - 50
    for j, (gok, yr) in enumerate(((ZEMIN, KOYU), ((62, 68, 75), (32, 34, 40)))):
        x0 = 40 + j * (P + 20); d.rectangle((x0, 1575, x0 + P, 2030), fill=gok); d.rectangle((x0, 2015, x0 + P, 2035), fill=yr); X = x0 + 30
        for _, im in F: q = kucuk(im); koy(s, q, X, 2015); X += q.width + 50
    s.save(KL + 'kormos_v6_karsilastirma.png'); print(s.size)
