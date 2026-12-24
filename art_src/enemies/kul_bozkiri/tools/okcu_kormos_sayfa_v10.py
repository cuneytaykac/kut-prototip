"""Okçu Körmös v10 sayfası: v9-2, v10a, v10b ve baltalı büyük, üstlerinde ölçü çizgileri (göğsün önü, baş ortası, arka omuz);
baş ve omuz 4 kat altın zeminde (gözler sönük ve yanık); oyun boyu, gölge, altın bozkır. Kredisiz, yerel."""
from PIL import Image, ImageDraw
from duzeltme import font
import okcu_kormos_v8_baslar as V, okcu_kormos_v9_baslar as B9, okcu_kormos_v10 as M
BG, YER, CIZGI, YAZI, ACIK, ALTIN = (41, 46, 61), (107, 110, 115), (140, 144, 150), (225, 228, 232), (200, 204, 210), (200, 168, 92)
RENK = {'gogus': (255, 150, 60), 'orta': (90, 220, 255), 'arka': (255, 90, 170)}
def ac(f): return Image.open(f).convert('RGBA')
def yarim(im):
    r = im.resize((round(im.width / 2), round(im.height / 2)), Image.BOX); r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 127 else 0)); return r
def golge(im):
    g = Image.new('RGBA', im.size, (0, 0, 0, 255)); g.putalpha(im.getchannel('A').point(lambda v: 255 if v else 0)); return g
def buyut(im, k): return im.resize((im.width * k, im.height * k), Image.NEAREST)
TUV = {'v9-2': ac('okcu_kormos/okcu_v9_2_339tuval.png'), 'v10a': ac('okcu_kormos/okcu_v10a_339tuval.png'), 'v10b': ac('okcu_kormos/okcu_v10b_339tuval.png')}
ISK = {'v9-2': ac('okcu_kormos/okcu_v9_2_339tuval_isik.png'), 'v10a': ac('okcu_kormos/okcu_v10a_339tuval_isik.png'), 'v10b': ac('okcu_kormos/okcu_v10b_339tuval_isik.png')}
BAS = {'v9-2': ac('okcu_kormos/okcu_v9_2_bas339.png'), 'v10a': ac('okcu_kormos/okcu_v10a_bas339.png'), 'v10b': ac('okcu_kormos/okcu_v10b_bas339.png')}
OLCU = {a: M.olc(TUV[a], BAS[a]) for a in TUV}
DELIK = {a: M.delik(TUV[a], BAS[a]) for a in ('v10a', 'v10b')}
for a in ('v10a', 'v10b'):
    TUV[a].crop(TUV[a].getbbox()).save(f'okcu_kormos/okcu_{a}_339.png'); r = yarim(TUV[a]); r.crop(r.getbbox()).save(f'okcu_kormos/okcu_{a}_170.png')
BALTA = ac('kormos/kormos_v6_birlesik.png'); bb = BALTA.getbbox(); BALTA = BALTA.crop((bb[0], bb[1], bb[2], 371))
BALTA_OLCU = dict(gogus=130, yuz=150, arka=260, orta=179.4, yuzde=38, pay=20)          # Şef'in ölçüsü
CIRAK = ac('../../character/player_demirci/hedef_294.png'); CIRAK = CIRAK.crop(CIRAK.getbbox())
AD = {'v9-2': 'v9-2 (önceki)', 'v10a': 'v10a: kemik rengi bez', 'v10b': 'v10b: koyu bez', 'balta': 'baltalı (karşılaştırma)'}
W = 2400; s = Image.new('RGB', (W, 3600), BG); d = ImageDraw.Draw(s)
d.text((20, 12), 'Okçu Körmös v10: baş geriye, ön omuz görünür (kredisiz, yerel). Gövdenin kalanı, omuz eni, bacaklar, yay, el ve önkol v7-1\'den aynen.', font=font(25, True), fill=(235, 236, 238))
d.text((20, 46), 'Ölçü çizgileri (339 ölçeği, figür kutusunun solundan px): turuncu göğsün önü, mavi baş ortası, pembe arka omuz. Büyük: 339 ölçeği, 2 kat.', font=font(18), fill=ACIK)
ZEMIN = 860; x = 30
for a in ('v9-2', 'v10a', 'v10b', 'balta'):
    im = BALTA if a == 'balta' else TUV[a]; b = im.getbbox(); r = buyut(im.crop(b), 2); y0 = ZEMIN - r.height
    s.paste(r, (x, y0), r); o = BALTA_OLCU if a == 'balta' else OLCU[a]
    for key in ('gogus', 'orta', 'arka'):
        xx = x + round(o[key] * 2); d.line((xx, y0 - 30, xx, y0 + 330), fill=RENK[key], width=2)
    d.text((x, ZEMIN + 10), AD[a], font=font(20, True), fill=YAZI)
    d.text((x, ZEMIN + 38), f"göğüs önü {o['gogus']:.0f} · yüz önü {o['yuz']:.0f} · arka omuz {o['arka']:.0f}", font=font(16), fill=ACIK)
    d.text((x, ZEMIN + 60), f"baş ortası %{o['yuzde']:.1f} · yüz göğsün {o['pay']:.0f} px gerisinde" + (' (Şef ölçüsü)' if a == 'balta' else ''), font=font(16), fill=ACIK)
    if a in DELIK: d.text((x, ZEMIN + 82), f'baş ve boyunda saydam piksel: {DELIK[a]}', font=font(16), fill=ACIK)
    x += r.width + 40
Y2 = ZEMIN + 130; d.text((20, Y2), 'Baş ve omuz, 4 kat, altın zeminde: v9-2 | v10a sönük, yanık | v10b sönük, yanık.', font=font(20, True), fill=YAZI)
KUTU = (95, 15, 200, 140); x = 20; yy = Y2 + 34
for a, kaynak in (('v9-2', TUV), ('v10a', TUV), ('v10a', ISK), ('v10b', TUV), ('v10b', ISK)):
    cr = kaynak[a].crop(KUTU); bg = Image.new('RGBA', cr.size, ALTIN + (255,)); bg.alpha_composite(cr); bg = buyut(bg, 4)
    if bg.width * 5 + 60 > W: bg = bg.resize((bg.width * 9 // 10, bg.height * 9 // 10), Image.NEAREST)
    s.paste(bg, (x, yy)); x += bg.width + 12
Y3 = yy + bg.height + 330
d.text((20, Y3 - 280), 'Oyun boyu: baltalı, v9-2, v10a, v10b (gövde 170 px), çırak (147 px). Altta düz gölge.', font=font(21, True), fill=(235, 236, 238))
d.rectangle((0, Y3, W, Y3 + 40), fill=YER); d.line((0, Y3, W, Y3), fill=CIZGI, width=2)
sira = [yarim(BALTA)] + [yarim(TUV[a]).crop(yarim(TUV[a]).getbbox()) for a in ('v9-2', 'v10a', 'v10b')] + [yarim(CIRAK)]; x = 60
for im in sira: s.paste(im, (x, Y3 - im.height), im); x += im.width + 70
d.rectangle((0, Y3 + 60, W, Y3 + 270), fill=(200, 208, 210)); x = 60
for im in sira: g = golge(im); s.paste(g, (x, Y3 + 250 - g.height), g); x += im.width + 70
x3 = 1000; d.text((x3, Y3 - 280), 'Oyun boyu, 3 kat: baş ve omuz (baltalı, v9-2, v10a, v10b)', font=font(19, True), fill=(235, 236, 238))
for im in sira[:4]:
    r = buyut(im, 3); r = r.crop((round(r.width * .25), 0, r.width, 230)); bg = Image.new('RGBA', r.size, ALTIN + (255,)); bg.alpha_composite(r); s.paste(bg, (x3, Y3 - 245)); x3 += r.width + 14
g = Image.open('../../../design/ui/preview/kul_bozkiri/hareketli/h2_bozkir_v2.gif'); g.seek(0); sah = g.convert('RGB').resize((1920, 1080), Image.NEAREST)
YS = Y3 + 360; sah = sah.crop((0, 520, 1920, 930)); s.paste(sah, (240, YS))
for a, (gx, gy) in (('v10a', (345, 433)), ('v10b', (612, 433)), ('v9-2', (815, 347))):
    im = yarim(TUV[a]); im = im.crop(im.getbbox()); s.paste(im, (240 + gx * 2 - im.width // 2, YS + gy * 2 - 520 - im.height + 2), im)
d.text((20, YS - 40), 'Kül Bozkırı altın sahnesinde oyun boyu (h2_bozkir_v2 ilk karesi, 1080p). Soldan: çırak, v10a, iki baltalı, v10b; sağdaki taşta v9-2.', font=font(21, True), fill=(235, 236, 238))
s = s.crop((0, 0, W, YS + 430)); s.save('okcu_kormos/okcu_kormos_v10.png'); print(s.size, {a: {k: round(v, 1) for k, v in o.items()} for a, o in OLCU.items()}, DELIK)
