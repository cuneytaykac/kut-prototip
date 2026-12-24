"""Okçu Körmös v1 önizlemesi (eski; v2 için okcu_kormos_sayfa_v2.py): çizim boyu (294), oyun boyu (147), düz gölge; Körmös v6, domuz ve çırakla, oyunun zemininde."""
from PIL import Image, ImageDraw
from duzeltme import font
OUT = 'okcu_kormos/v1/okcu_kormos_onizleme_v1.png'
BG, YER, CIZGI = (41, 46, 61), (107, 110, 115), (140, 144, 150)
def ac(f): return Image.open(f).convert('RGBA')
def kirp(im, zemin):
    """Ayağı zemin satırına oturan kutuya kırpar: (resim, ayak satırı)."""
    b = im.getbbox(); return im.crop((b[0], b[1], b[2], zemin)), zemin - b[1]
F = [('Körmös v6 (onaylı)', ac('kormos/kormos_v6_birlesik.png'), 371),
     ('Okçu A: hazır', ac('okcu_kormos/v1/okcu_A_v1.png'), 371),
     ('Okçu A: gerili, göz yanık', ac('okcu_kormos/v1/okcu_A_ger_goz_yanik_v1.png'), 371),
     ('Okçu B: hazır', ac('okcu_kormos/v1/okcu_B_v1.png'), 371),
     ('Kül Domuzu', ac('domuz/domuz_v2.png'), None),
     ('Çırak', ac('../../character/player_demirci/hedef_294.png'), None)]
K = [kirp(im, z if z else im.getbbox()[3]) for _, im, z in F]
ARA = 40; gen = sum(k[0].width for k in K) + ARA * (len(K) + 1); s = Image.new('RGB', (gen, 1180), BG); d = ImageDraw.Draw(s)
def sira(y_zemin, kat, golge=False, etiket=True):
    x = ARA
    for (ad, _, _), (im, ay) in zip(F, K):
        r = im if kat == 1 else im.resize((round(im.width / 2), round(im.height / 2)), Image.BOX)
        if kat != 1: r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 127 else 0))
        if golge: g = Image.new('RGBA', r.size, (0, 0, 0, 255)); g.putalpha(r.getchannel('A')); r = g
        s.paste(r, (x, y_zemin - (ay if kat == 1 else round(ay / 2))), r)
        if etiket: d.text((x, y_zemin + 10), ad, font=font(20, True), fill=(225, 228, 232))
        x += im.width + ARA
d.rectangle((0, 470, gen, 520), fill=YER); d.line((0, 470, gen, 470), fill=CIZGI, width=2); sira(470, 1)
d.rectangle((0, 760, gen, 800), fill=YER); d.line((0, 760, gen, 760), fill=CIZGI, width=2); sira(760, 2, etiket=False)
d.rectangle((0, 840, gen, 1180), fill=(200, 208, 210)); sira(1090, 2, golge=True, etiket=False)
d.text((16, 10), 'Okçu Körmös taslağı (kredisiz, yerel). Üst: çizim boyu 294 px. Orta: oyun boyu 147 px. Alt: düz gölge, oyun boyu.', font=font(24, True), fill=(235, 236, 238))
s.save(OUT); print(s.size)
