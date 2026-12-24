"""Okçu Körmös v4 (Seedream, kaslı beden) karşılaştırması: ham resim; baltalı v6, okçu v2, okçu v4, çırak; 294 px, 147 px, düz gölge; düz renk zemin."""
from PIL import Image, ImageDraw
from duzeltme import font
BG, YER, CIZGI = (41, 46, 61), (107, 110, 115), (140, 144, 150)
def ac(f): return Image.open(f).convert('RGBA')
F = [('Körmös v6 (baltalı)', ac('kormos/kormos_v6_birlesik.png')),
     ('Okçu v2 (eski)', ac('okcu_kormos/okcu_v2_1_hazir.png')),
     ('Okçu v4 (Seedream)', ac('okcu_kormos/okcu_v4_294.png')),
     ('Çırak', ac('../../character/player_demirci/hedef_294.png'))]
def kirp(im):
    b = im.getbbox(); z = 371 if im.size == (539, 411) else b[3]; return im.crop((b[0], b[1], b[2], z)), z - b[1]
K = [kirp(im) for _, im in F]
ham = Image.open('okcu_kormos/okcu_v4_ham.png').convert('RGB').resize((1000, 1000), Image.LANCZOS)
ARA = 60; sag = sum(k[0].width for k in K) + ARA * (len(K) + 1); gen = 1000 + 40 + sag
s = Image.new('RGB', (gen, 1180), BG); d = ImageDraw.Draw(s); X0 = 1040
s.paste(ham, (20, 120)); d.text((20, 1128), 'Ham resim (2560 px, küçültülmüş)', font=font(19, True), fill=(225, 228, 232))
def sira(y0, kat, golge=False, etiket=True):
    x = X0 + ARA
    for (ad, _), (im, ay) in zip(F, K):
        r = im if kat == 1 else im.resize((round(im.width / 2), round(im.height / 2)), Image.BOX)
        if kat != 1: r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 127 else 0))
        if golge: g = Image.new('RGBA', r.size, (0, 0, 0, 255)); g.putalpha(r.getchannel('A')); r = g
        s.paste(r, (x, y0 - (ay if kat == 1 else round(ay / 2))), r)
        if etiket: d.text((x, y0 + 10), ad, font=font(19, True), fill=(225, 228, 232))
        x += im.width + ARA
d.rectangle((X0, 470, gen, 520), fill=YER); d.line((X0, 470, gen, 470), fill=CIZGI, width=2); sira(470, 1)
d.rectangle((X0, 760, gen, 800), fill=YER); d.line((X0, 760, gen, 760), fill=CIZGI, width=2); sira(760, 2, etiket=False)
d.rectangle((X0, 840, gen, 1180), fill=(200, 208, 210)); sira(1100, 2, golge=True, etiket=False)
d.text((16, 10), 'Okçu Körmös v4, ayakta (Seedream 5 Lite, tek resim). Sağ üst: çizim boyu 294 px. Orta: oyun boyu 147 px. Alt: düz gölge.', font=font(24, True), fill=(235, 236, 238))
d.text((16, 42), 'Okçu v4 baştan ayağa 294 px; baltalı ve v2 kendi çizim ölçeğinde (aynı yer çizgisi). Zeminden ayırma dışında dokunulmadı.', font=font(19), fill=(200, 204, 210))
s.save('okcu_kormos/okcu_kormos_v4_onizleme.png'); print(s.size)
