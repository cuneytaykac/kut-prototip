"""kormos/yerel_ornek_v4.png: v3 B, çırak, v4 boşta, v4 gözler turkuaz; yakın; katmanlar; oyun boyu."""
from yerel_v4 import *
from duzeltme import font, koy, ZEMIN, KOYU, YAZI
from taslak import kucuk
R = {k: ac('v4_' + k) for k in SIRA + ('goz_isik',)}; E = Image.new('RGBA', TUV)
for k in ('govde_v3', 'kurk_v3', 'bas_v3', 'balta_v3', 'eller_v3'): E.alpha_composite(ac(k))
A = ust(R, SIRA); G = A.copy(); G.alpha_composite(R['goz_isik']); kirp = lambda o: o.crop(o.getbbox())
F = [('v3 B (önceki)', kirp(E)), ('ÇIRAK', kirp(Image.open(K + '../../character/player_demirci/hedef_294.png').convert('RGBA'))), ('v4: boşta', kirp(A)), ('v4: saldırı hazırlığı', kirp(G))]
W = 80 + sum(i.width * 2 + 50 for _, i in F); s = Image.new('RGB', (W, 3290), (238, 240, 240)); d = ImageDraw.Draw(s); bas_ = lambda x, y, m, b=32: d.text((x, y), m, font=font(b, True), fill=YAZI)
bas_(40, 18, 'Körmös yerel taslağı v4', 50); d.text((40, 84), 'Elle düzeltilmiş taslak. Yeni üretim yok, oyuna alınmaz.', font=font(27), fill=(90, 94, 100))
T = 900; d.rectangle((0, 185, W, T), fill=ZEMIN); d.rectangle((0, T, W, T + 12), fill=KOYU); x = 40
for ad, im in F: bas_(x, 138, ad); koy(s, im.resize((im.width * 2, im.height * 2), 0), x, T); x += im.width * 2 + 50
y = 940
def yakin(x, y, ad, im, k, z):
    bas_(x, y, ad); q = im.crop(k); q = q.resize((q.width * z, q.height * z), 0); d.rectangle((x, y + 48, x + q.width, y + 48 + q.height), fill=ZEMIN); s.paste(q, (x, y + 48), q); return x + q.width + 25
x = 40
for ad, im in (('Yüz: v3', E), ('Yüz: v4', A), ('Yüz: saldırı', G)): x = yakin(x, y, ad, im, (232, 40, 306, 126), 5)
x = yakin(x, y, 'Saldırıda balta ve baş', G, (84, 40, 314, 180), 3); x = 40; y = 1450
for ad, im in (('Gövde: v3', E), ('Gövde: v4', A)): x = yakin(x, y, ad, im, (176, 98, 372, 262), 3)
for ad, im in (('Bacak: v3', E), ('Bacak: v4', A)): x = yakin(x, y, ad, im, (178, 250, 356, 372), 2)
y = 2030; bas_(40, y, 'Katmanlar (arkadan öne)'); x = 40; n = 6; w = (W - 80 - (n - 1) * 14) // n
for ad, k in (('1 beden', ('beden',)), ('2 giyim', ('giyim',)), ('3 baş', ('bas',)), ('4 silah', ('silah',)), ('5 eller (beden parçası)', ('eller',)), ('6 göz ışığı', ('goz_isik',))):
    q = ust(R, k).crop((86, 34, 386, 374)); h = Image.new('RGBA', q.size, (170, 176, 178, 255)); h.putalpha(A.crop((86, 34, 386, 374)).getchannel('A')); h.alpha_composite(q); d.rectangle((x, y + 50, x + w, y + 470), fill=ZEMIN); h = h.resize((300, 340), 0); s.paste(h, (x + (w - 300) // 2, y + 100), h); d.text((x + 10, y + 56), ad, font=font(24, True), fill=YAZI); x += w + 14
y = 2540; bas_(40, y, 'Oyundaki boy ve düz gölge, aynı sırayla'); P = W // 2 - 50
for j, (gok, yr) in enumerate(((ZEMIN, KOYU), ((62, 68, 75), (32, 34, 40)))):
    for r in (0, 1):
        x0 = 40 + j * (P + 20); t = y + 55 + r * 330; d.rectangle((x0, t, x0 + P, t + 300), fill=gok); d.rectangle((x0, t + 290, x0 + P, t + 308), fill=yr); X = x0 + 30
        for _, im in F: g = Image.new('RGBA', im.size, (24, 25, 29, 255) if j == 0 else (12, 13, 16, 255)); g.putalpha(im.getchannel('A')); q = kucuk(g if r else im); koy(s, q, X, t + 290); X += q.width + 50
s.save(KL + 'yerel_ornek_v4.png'); print(s.size)
