"""Okçu Körmös v5 karşılaştırması: ham v5; baltalı v6, okçu v4, okçu v5, çırak; çizim boyu, oyun boyu (yarısı), düz gölge;
oyun boyunun 3 kat büyütülmüşü (oklar ve zincir okunuyor mu). Okçular börk ucundan ayağa 339 px (oyunda 170)."""
from PIL import Image, ImageDraw
from duzeltme import font
from kormos_parca import indir
BG, YER, CIZGI = (41, 46, 61), (107, 110, 115), (140, 144, 150)
def ac(f): return Image.open(f).convert('RGBA')
v4 = ac('okcu_kormos/okcu_v4_kesik.png'); v4 = indir(v4, 339 / v4.height)
F = [('Körmös v6 (baltalı)', ac('kormos/kormos_v6_birlesik.png')),
     ('Okçu v4', v4),
     ('Okçu v5', ac('okcu_kormos/okcu_v5_339.png')),
     ('Çırak', ac('../../character/player_demirci/hedef_294.png'))]
def kirp(im):
    b = im.getbbox(); z = 371 if im.size == (539, 411) else b[3]; return im.crop((b[0], b[1], b[2], z)), z - b[1]
K = [kirp(im) for _, im in F]
def yarim(im):
    r = im.resize((round(im.width / 2), round(im.height / 2)), Image.BOX); r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 127 else 0)); return r
ham = Image.open('okcu_kormos/okcu_v5_ham.png').convert('RGB').resize((900, 900), Image.LANCZOS)
ARA = 60; X0 = 940; sag = sum(k[0].width for k in K) + ARA * (len(K) + 1); gen = X0 + sag
H = 1720; s = Image.new('RGB', (gen, H), BG); d = ImageDraw.Draw(s)
s.paste(ham, (20, 120)); d.text((20, 1028), 'Ham v5 (2560 px, küçültülmüş)', font=font(19, True), fill=(225, 228, 232))
def sira(y0, kat, golge=False, etiket=True):
    x = X0 + ARA
    for (ad, _), (im, ay) in zip(F, K):
        r = im if kat == 1 else yarim(im)
        if golge: g = Image.new('RGBA', r.size, (0, 0, 0, 255)); g.putalpha(r.getchannel('A')); r = g
        s.paste(r, (x, y0 - (ay if kat == 1 else round(ay / 2))), r)
        if etiket: d.text((x, y0 + 10), ad, font=font(19, True), fill=(225, 228, 232))
        x += im.width + ARA
d.rectangle((X0, 500, gen, 550), fill=YER); d.line((X0, 500, gen, 500), fill=CIZGI, width=2); sira(500, 1)
d.rectangle((X0, 800, gen, 840), fill=YER); d.line((X0, 800, gen, 800), fill=CIZGI, width=2); sira(800, 2, etiket=False)
d.rectangle((X0, 870, gen, 1100), fill=(200, 208, 210)); sira(1080, 2, golge=True, etiket=False)
# oyun boyu, 3 kat büyütülmüş: okçu v5 (170) ve çırak (147) yan yana
d.text((20, 1110), 'Oyun boyu 3 kat büyütülmüş (piksel piksel): okçu v4, okçu v5, çırak. Oklar ve zincir bu boyda okunuyor mu?', font=font(21, True), fill=(235, 236, 238))
x = 40; yer = 1700
for i in (1, 2, 3):
    im, ay = K[i]; r = yarim(im); r = r.resize((r.width * 3, r.height * 3), Image.NEAREST)
    s.paste(r, (x, yer - r.height), r); x += r.width + 80
d.line((0, yer, x, yer), fill=CIZGI, width=2)
d.text((16, 10), 'Okçu Körmös v5 (Seedream 5 Lite, tek resim; referans yalnız baş). Sağ üst: çizim boyu. Orta: oyun boyu. Alt: düz gölge.', font=font(24, True), fill=(235, 236, 238))
d.text((16, 42), 'Okçular börk ucundan ayağa 339 px (oyunda 170). Baltalı ve çırak kendi çizim ölçeğinde. Zeminden ayırma dışında dokunulmadı.', font=font(19), fill=(200, 204, 210))
s.save('okcu_kormos/okcu_kormos_v5_onizleme.png'); print(s.size)
