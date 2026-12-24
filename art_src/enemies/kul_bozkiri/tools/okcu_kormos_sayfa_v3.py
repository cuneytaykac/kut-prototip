"""Okçu Körmös v3 önizlemesi: baltalı (v6), v2 ve v3 ayakta; çizim boyu (294), oyun boyu (147), düz gölge; oyunun zemininde."""
from PIL import Image, ImageDraw
from duzeltme import font
BG, YER, CIZGI = (41, 46, 61), (107, 110, 115), (140, 144, 150)
def ac(f): return Image.open(f).convert('RGBA')
F = [('Körmös v6 (baltalı, onaylı)', ac('kormos/kormos_v6_birlesik.png')),
     ('Okçu v2 (daraltılmış)', ac('okcu_kormos/okcu_v2_1_hazir.png')),
     ('Okçu v3 (yeni beden)', ac('okcu_kormos/okcu_v3_hazir.png')),
     ('Okçu v3, göz yanık', ac('okcu_kormos/okcu_v3_hazir_goz_yanik.png')),
     ('Çırak', ac('../../character/player_demirci/hedef_294.png'))]
def kirp(im):
    b = im.getbbox(); z = 371 if im.size == (539, 411) else b[3]; return im.crop((b[0], b[1], b[2], z)), z - b[1]
K = [kirp(im) for _, im in F]
ARA = 60; gen = sum(k[0].width for k in K) + ARA * (len(K) + 1); s = Image.new('RGB', (gen, 1180), BG); d = ImageDraw.Draw(s)
def sira(y0, kat, golge=False, etiket=True):
    x = ARA
    for (ad, _), (im, ay) in zip(F, K):
        r = im if kat == 1 else im.resize((round(im.width / 2), round(im.height / 2)), Image.BOX)
        if kat != 1: r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 127 else 0))
        if golge: g = Image.new('RGBA', r.size, (0, 0, 0, 255)); g.putalpha(r.getchannel('A')); r = g
        s.paste(r, (x, y0 - (ay if kat == 1 else round(ay / 2))), r)
        if etiket: d.text((x, y0 + 10), ad, font=font(19, True), fill=(225, 228, 232))
        x += im.width + ARA
d.rectangle((0, 470, gen, 520), fill=YER); d.line((0, 470, gen, 470), fill=CIZGI, width=2); sira(470, 1)
d.rectangle((0, 760, gen, 800), fill=YER); d.line((0, 760, gen, 760), fill=CIZGI, width=2); sira(760, 2, etiket=False)
d.rectangle((0, 840, gen, 1180), fill=(200, 208, 210)); sira(1100, 2, golge=True, etiket=False)
d.text((16, 10), 'Okçu Körmös v3, ayakta (kredisiz, yerel). Üst: çizim boyu 294 px. Orta: oyun boyu 147 px. Alt: düz gölge.', font=font(24, True), fill=(235, 236, 238))
d.text((16, 42), 'v3 beden Körmös\'ten kopyalanmadı, elle kuruldu: oran ve gölge doğru, ayrıntı sade. Üretim referansı: uretim_ref_v3_hazir.png', font=font(19), fill=(200, 204, 210))
s.save('okcu_kormos/okcu_kormos_v3_onizleme.png'); print(s.size)
