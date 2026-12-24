"""Okçu Körmös v9 sayfası: 1, 2, 3 tam boy; baş ve omuz 4 kat ALTIN zeminde, gözler sönük ve yanık; yalnız başın düz gölgesi;
oyun boyu ve gölge (baltalı, çırak); altın bozkır sahnesi. Kredisiz, yerel."""
from PIL import Image, ImageDraw
from duzeltme import font
import okcu_kormos_v9_baslar as B9
BG, YER, CIZGI, YAZI, ACIK = (41, 46, 61), (107, 110, 115), (140, 144, 150), (225, 228, 232), (200, 204, 210)
ALTIN = (200, 168, 92)
AD = [1, 2, 3]
BASLIK = {1: '1: dik sivri börk, koyu bez', 2: '2: aynı börk, soluk kemik rengi bez', 3: '3: yatık takke, koyu bez (karşılaştırma)'}
def ac(f): return Image.open(f).convert('RGBA')
TUV = {a: ac(f'okcu_kormos/okcu_v9_{a}_339tuval.png') for a in AD}
ISK = {a: ac(f'okcu_kormos/okcu_v9_{a}_339tuval_isik.png') for a in AD}
BAS = {a: ac(f'okcu_kormos/okcu_v9_{a}_bas339.png') for a in AD}
def yarim(im):
    r = im.resize((round(im.width / 2), round(im.height / 2)), Image.BOX); r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 127 else 0)); return r
R170 = {a: yarim(TUV[a]) for a in AD}
for a in AD: R170[a].crop(R170[a].getbbox()).save(f'okcu_kormos/okcu_v9_{a}_170.png'); TUV[a].crop(TUV[a].getbbox()).save(f'okcu_kormos/okcu_v9_{a}_339.png')
BALTA = ac('kormos/kormos_v6_birlesik.png'); bb = BALTA.getbbox(); BALTA = BALTA.crop((bb[0], bb[1], bb[2], 371))
CIRAK = ac('../../character/player_demirci/hedef_294.png'); CIRAK = CIRAK.crop(CIRAK.getbbox())
def golge(im, renk=(0, 0, 0)):
    g = Image.new('RGBA', im.size, renk + (255,)); g.putalpha(im.getchannel('A').point(lambda v: 255 if v else 0)); return g
def buyut(im, k): return im.resize((im.width * k, im.height * k), Image.NEAREST)
DELIK = {a: B9.delik(TUV[a], BAS[a]) for a in AD}
W = 2400; s = Image.new('RGB', (W, 3400), BG); d = ImageDraw.Draw(s)
d.text((20, 12), 'Okçu Körmös v9: sargılı yüz, insan biçiminde baş; üstünde iki başlık (kredisiz, yerel). Gövde, yay, sadak, kelepçe v7-1\'den aynen.', font=font(25, True), fill=(235, 236, 238))
d.text((20, 46), 'Önde burun (bezin altında), çene burundan geride, ağızda şişkinlik yok; kaş belirgin, göz çukuru kaşın altında; kaşla başlık arasında ince alın. Büyük: 339 ölçeği, 2 kat.', font=font(18), fill=ACIK)
ZEMIN = 830; x = 40
for a in AD:
    im = TUV[a]; b = im.getbbox(); r = buyut(im.crop(b), 2); s.paste(r, (x, ZEMIN - r.height), r)
    d.text((x, ZEMIN + 12), BASLIK[a], font=font(20, True), fill=YAZI)
    d.text((x, ZEMIN + 40), f'başın içinde saydam piksel: {DELIK[a]}', font=font(16), fill=ACIK)
    x += r.width + 150
# yalnız başın düz gölgesi (339 ve oyun boyu)
xg = x - 40; d.text((xg, 110), 'Yalnız başın düz gölgesi', font=font(20, True), fill=YAZI); d.text((xg, 138), '339 ölçeği 2 kat ve oyun boyu 3 kat', font=font(16), fill=ACIK)
yy = 175
for a in AD:
    g = golge(BAS[a].crop(BAS[a].getbbox())); bg = Image.new('RGB', (g.width * 2 + 20, g.height * 2 + 20), (225, 228, 230)); bg.paste(buyut(g, 2), (10, 10), buyut(g, 2))
    h = yarim(BAS[a]); h = golge(h.crop(h.getbbox())); bg2 = Image.new('RGB', (h.width * 3 + 20, h.height * 3 + 20), (225, 228, 230)); bg2.paste(buyut(h, 3), (10, 10), buyut(h, 3))
    s.paste(bg, (xg, yy)); s.paste(bg2, (xg + bg.width + 20, yy)); d.text((xg + bg.width + bg2.width + 34, yy + 4), str(a), font=font(22, True), fill=YAZI)
    yy += max(bg.height, bg2.height) + 16
# 4 kat yakın, altın zeminde: sönük ve yanık
Y2 = ZEMIN + 100; d.text((20, Y2), 'Baş ve omuz, 4 kat, altın zeminde: solda gözler sönük, sağda yanık (oyundaki turkuaz).', font=font(20, True), fill=YAZI)
KUTU = (100, 10, 190, 126); x = 30; yy = Y2 + 36
for a in AD:
    for kaynak in (TUV, ISK):
        cr = kaynak[a].crop(KUTU); bg = Image.new('RGBA', cr.size, ALTIN + (255,)); bg.alpha_composite(cr); bg = buyut(bg, 4)
        s.paste(bg, (x, yy)); x += bg.width + 8
    d.text((x - 2 * (bg.width + 8) + 8, yy + bg.height + 6), BASLIK[a], font=font(17, True), fill=YAZI)
    x += 26
Y3 = yy + 4 * 116 + 330
d.text((20, Y3 - 250), 'Oyun boyu: baltalı, 1, 2, 3 (gövde 170 px), çırak (147 px). Altta düz gölge.', font=font(21, True), fill=(235, 236, 238))
d.rectangle((0, Y3, W, Y3 + 40), fill=YER); d.line((0, Y3, W, Y3), fill=CIZGI, width=2)
sira = [yarim(BALTA)] + [R170[a].crop(R170[a].getbbox()) for a in AD] + [yarim(CIRAK)]; x = 60
for im in sira: s.paste(im, (x, Y3 - im.height), im); x += im.width + 70
d.rectangle((0, Y3 + 60, W, Y3 + 270), fill=(200, 208, 210)); x = 60
for im in sira: g = golge(im); s.paste(g, (x, Y3 + 250 - g.height), g); x += im.width + 70
x3 = 1000; d.text((x3, Y3 - 250), 'Oyun boyu, 3 kat: baş ve omuz (baltalı, 1, 2, 3)', font=font(19, True), fill=(235, 236, 238))
for im in sira[:4]:
    r = buyut(im, 3); r = r.crop((round(r.width * .3), 0, r.width, 200)); bg = Image.new('RGBA', r.size, ALTIN + (255,)); bg.alpha_composite(r); s.paste(bg, (x3, Y3 - 215)); x3 += r.width + 14
g = Image.open('../../../design/ui/preview/kul_bozkiri/hareketli/h2_bozkir_v2.gif'); g.seek(0); sah = g.convert('RGB').resize((1920, 1080), Image.NEAREST)
YS = Y3 + 360; sah = sah.crop((0, 520, 1920, 930)); s.paste(sah, (240, YS))
for a, (gx, gy) in zip(AD, ((345, 433), (612, 433), (815, 347))):
    im = R170[a].crop(R170[a].getbbox()); s.paste(im, (240 + gx * 2 - im.width // 2, YS + gy * 2 - 520 - im.height + 2), im)
d.text((20, YS - 40), 'Kül Bozkırı altın sahnesinde oyun boyu (h2_bozkir_v2 ilk karesi, 1080p). Soldan: çırak, 1, iki baltalı, 2; sağdaki taşta 3.', font=font(21, True), fill=(235, 236, 238))
s = s.crop((0, 0, W, YS + 430)); s.save('okcu_kormos/okcu_kormos_v9_baslar.png'); print(s.size, DELIK)
