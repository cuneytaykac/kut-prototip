"""Okçu Körmös v2 önizlemesi: çizim boyu (294), oyun boyu (147), düz gölge; Körmös v6, domuz ve çırakla, oyunun zemininde."""
from PIL import Image, ImageDraw
from duzeltme import font
BG, YER, CIZGI = (41, 46, 61), (107, 110, 115), (140, 144, 150)
def ac(f): return Image.open(f).convert('RGBA')
F = [('Körmös v6 (onaylı)', ac('kormos/kormos_v6_birlesik.png'), 371),
     ('1 Okçu: hazır', ac('okcu_kormos/okcu_v2_1_hazir.png'), 371),
     ('2 Ok çekme (KABA POZ)', ac('okcu_kormos/okcu_v2_2_ok_cekme_kaba.png'), 371),
     ('3 Diz çökmüş, gerili (KABA POZ)', ac('okcu_kormos/okcu_v2_3_diz_gerili_kaba_goz_yanik.png'), 371),
     ('Kül Domuzu', ac('domuz/domuz_v2.png'), None),
     ('Çırak', ac('../../character/player_demirci/hedef_294.png'), None)]
def kirp(im, zemin): b = im.getbbox(); return im.crop((b[0], b[1], b[2], zemin)), zemin - b[1]
K = [kirp(im, z if z else im.getbbox()[3]) for _, im, z in F]
ARA = 44; gen = sum(k[0].width for k in K) + ARA * (len(K) + 1); s = Image.new('RGB', (gen, 1230), BG); d = ImageDraw.Draw(s)
def sira(y_zemin, kat, golge=False, etiket=True):
    x = ARA; xs = []
    for (ad, _, _), (im, ay) in zip(F, K):
        r = im if kat == 1 else im.resize((round(im.width / 2), round(im.height / 2)), Image.BOX)
        if kat != 1: r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 127 else 0))
        if golge: g = Image.new('RGBA', r.size, (0, 0, 0, 255)); g.putalpha(r.getchannel('A')); r = g
        s.paste(r, (x, y_zemin - (ay if kat == 1 else round(ay / 2))), r); xs.append(x)
        if etiket: d.text((x, y_zemin + 10), ad, font=font(19, True), fill=(225, 228, 232))
        x += im.width + ARA
    return xs
d.rectangle((0, 470, gen, 520), fill=YER); d.line((0, 470, gen, 470), fill=CIZGI, width=2); sira(470, 1)
d.rectangle((0, 760, gen, 800), fill=YER); d.line((0, 760, gen, 760), fill=CIZGI, width=2); xs = sira(760, 2, etiket=False)
for b in (18, 20):                                                 # okun uçması istenen kuşak: yerden 18–20 birim (oyun boyunda 72–80 px)
    y = 760 - b * 4; d.line((xs[3] - 10, y, gen - 10, y), fill=(95, 200, 190), width=1)
d.text((gen - 330, 760 - 80 - 26), 'ok: yerden 18–20 birim (çırağın beli)', font=font(16), fill=(95, 200, 190))
d.rectangle((0, 840, gen, 1230), fill=(200, 208, 210)); sira(1100, 2, golge=True, etiket=False)
d.text((16, 10), 'Okçu Körmös v2 (kredisiz, yerel). Üst: çizim boyu 294 px. Orta: oyun boyu 147 px. Alt: düz gölge.', font=font(24, True), fill=(235, 236, 238))
d.text((16, 42), '2 ve 3 kaba poz taslağı: kollar ve bacaklar elle çizildi, oyuna girmez; temizini üretim yapar.', font=font(19), fill=(200, 204, 210))
s.save('okcu_kormos/okcu_kormos_v2_onizleme.png'); print(s.size)
