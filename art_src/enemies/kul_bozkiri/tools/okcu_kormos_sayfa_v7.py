"""Okçu Körmös v7 taslak sayfası: 1 ve 2 büyük (ek: 1'in sadağı bel hizasında); boyun ve omuz yakın karesi (v4, v7-1, v7-2, 4 kat);
oyun boyu, düz gölge, baltalı ve çırak; Kül Bozkırı altın sahnesinde oyun boyu. Kredisiz, yerel."""
from PIL import Image, ImageDraw
from duzeltme import font
import okcu_kormos_v7_taslak as T
BG, YER, CIZGI, YAZI, ACIK = (41, 46, 61), (107, 110, 115), (140, 144, 150), (225, 228, 232), (200, 204, 210)
def ac(f): return Image.open(f).convert('RGBA')
R339 = {n: ac(f'okcu_kormos/okcu_v7_{n}_339.png') for n in ('1', '2', '1C')}
R170 = {n: ac(f'okcu_kormos/okcu_v7_{n}_170.png') for n in ('1', '2')}
BALTA = ac('kormos/kormos_v6_birlesik.png'); bb = BALTA.getbbox(); BALTA = BALTA.crop((bb[0], bb[1], bb[2], 371))
CIRAK = ac('../../character/player_demirci/hedef_294.png'); CIRAK = CIRAK.crop(CIRAK.getbbox())
def yarim(im):
    r = im.resize((round(im.width / 2), round(im.height / 2)), Image.BOX); r.putalpha(r.getchannel('A').point(lambda v: 255 if v > 127 else 0)); return r
def golge(im):
    g = Image.new('RGBA', im.size, (0, 0, 0, 255)); g.putalpha(im.getchannel('A')); return g
def buyut(im, k): return im.resize((im.width * k, im.height * k), Image.NEAREST)
# ---- ölçüler (betik ölçer) ----
OLC = {}
for n in (1, 2):
    o, g = T.kur(n); OLC[n] = (T.omuz_en(g), T.bel_uyluk(g), T.kenar_denetimi(o))
# ---- boyun ve omuz yakın karesi: hepsi 339 boyda, aynı kutu, 4 kat ----
def yakin_v4():
    w = T.W4.copy(); w.alpha_composite(Image.new('RGBA', w.size, (0, 0, 0, 0))); b = w.getbbox(); k = 339 / (b[3] - b[1])
    r = w.convert('RGBa').resize((round(w.width * k), round(w.height * k)), Image.BOX).convert('RGBA'); r.putalpha(w.getchannel('A').resize(r.size, Image.BOX).point(lambda v: 255 if v > 127 else 0))
    return r, k, (0, 0)
def yakin_v7(n):
    o, g = T.kur(n); gb = g.getbbox(); k = 339 / (gb[3] - gb[1])
    r = o.convert('RGBa').resize((round(o.width * k), round(o.height * k)), Image.BOX).convert('RGBA'); r.putalpha(o.getchannel('A').resize(r.size, Image.BOX).point(lambda v: 255 if v > 127 else 0))
    return r, k, (T.OX, T.OY)
def kutu(r, k, off, x0=250, y0=150, x1=790, y1=470):
    return buyut(r.crop((round((x0 + off[0]) * k), round((y0 + off[1]) * k), round((x1 + off[0]) * k), round((y1 + off[1]) * k))), 4)
W = 2400; s = Image.new('RGB', (W, 3100), BG); d = ImageDraw.Draw(s)
d.text((20, 12), 'Okçu Körmös v7 taslakları (kredisiz, yerel): üst gövde v4\'ten bütün (baş, boyun, omuz, kollar yerinde); bacak, çizme, peştamal ve yay v5\'ten', font=font(26, True), fill=(235, 236, 238))
d.text((20, 48), 'Büyük: çizim boyu 339 px, 2 kat (piksel piksel). Sadak ikisinde de çapraz, ağzı arka omuz başının ardında; bilekte yalnız sade kelepçe. Bitmiş resim değil; seçilen, sonraki üretimin tam gövde referansı olur.', font=font(19), fill=ACIK)
Y0 = 110; ZEMIN = Y0 + 720; x = 40
for n in ('1', '2'):
    r = buyut(R339[n], 2); s.paste(r, (x, ZEMIN - r.height), r)
    (omz, bel_uy, kenar) = OLC[int(n)]
    baslik = {'1': '1: omuz v4 gibi, yalnız bel hafif dar', '2': '2: bir tık ince; daralma kolda ve belde'}[n]
    d.text((x, ZEMIN + 12), baslik, font=font(20, True), fill=YAZI)
    d.text((x, ZEMIN + 40), f'omuz {omz[0]:.0f}–{omz[2]:.0f} px · bel {bel_uy[0]:.0f} · iki uyluk {bel_uy[1]:.0f} (339 boyda)', font=font(17), fill=ACIK)
    d.text((x, ZEMIN + 62), f'tuval kenarına değen kenar: {kenar}', font=font(17), fill=ACIK)
    x += r.width + 90
# ek: sadak bel hizasında (1 numaranın gövdesi)
r = R339['1C']; s.paste(r, (x + 10, ZEMIN - r.height), r)
d.text((x, ZEMIN - r.height - 60), 'Ek: sadak bel hizasında', font=font(18, True), fill=YAZI)
d.text((x, ZEMIN - r.height - 34), '(1 numaranın gövdesi, 339 px, 1 kat)', font=font(16), fill=ACIK)
x += r.width + 70
# boyun ve omuz yakın karesi (sağ sütun)
d.text((x, Y0 - 4), 'Boyun ve omuz, 4 kat (hepsi 339 boyda, aynı kutu)', font=font(20, True), fill=YAZI)
yk = [('v4 (kaynak)', kutu(*yakin_v4())), ('v7-1', kutu(*yakin_v7(1))), ('v7-2', kutu(*yakin_v7(2)))]
yy = Y0 + 30; YX = x
for ad, im in yk:
    bg = Image.new('RGB', im.size, (200, 208, 210)); bg.paste(im, (0, 0), im)
    sc = min(1.0, (W - YX - 30) / bg.width); bg = bg.resize((round(bg.width * sc), round(bg.height * sc)), Image.NEAREST) if sc < 1 else bg
    s.paste(bg, (YX, yy)); d.text((YX + 8, yy + 6), ad, font=font(18, True), fill=(30, 30, 40)); yy += bg.height + 12
# oyun boyu, gölge
Y1 = max(ZEMIN + 330, yy + 400); d.text((20, Y1 - 200), 'Oyun boyu: baltalı, v7-1, v7-2 (170 px), çırak (147 px). Altta düz gölge.', font=font(21, True), fill=(235, 236, 238))
d.rectangle((0, Y1, W, Y1 + 40), fill=YER); d.line((0, Y1, W, Y1), fill=CIZGI, width=2)
sira = [yarim(BALTA), R170['1'], R170['2'], yarim(CIRAK)]; x = 60
for im in sira: s.paste(im, (x, Y1 - im.height), im); x += im.width + 80
d.rectangle((0, Y1 + 60, W, Y1 + 270), fill=(200, 208, 210)); x = 60
for im in sira: g = golge(im); s.paste(g, (x, Y1 + 250 - g.height), g); x += im.width + 80
# 3 kat oyun boyu (sağda)
x3 = 900; d.text((x3, Y1 - 375), 'Oyun boyu 3 kat: baltalı, v7-1, v7-2', font=font(19, True), fill=(235, 236, 238))
for im in [yarim(BALTA), R170['1'], R170['2']]:
    r = buyut(im, 3).crop((0, 0, im.width * 3, 330)); s.paste(r, (x3, Y1 - 335), r); x3 += r.width + 40
# sahne
g = Image.open('../../../design/ui/preview/kul_bozkiri/hareketli/h2_bozkir_v2.gif'); g.seek(0); sah = g.convert('RGB').resize((1920, 1080), Image.NEAREST)
YS = Y1 + 360; sah = sah.crop((0, 520, 1920, 930)); s.paste(sah, (240, YS))
for n, (gx, gy) in zip(('1', '2'), ((345, 433), (640, 433))):
    im = R170[n]; s.paste(im, (240 + gx * 2 - im.width // 2, YS + gy * 2 - 520 - im.height + 2), im)
d.text((20, YS - 40), 'Kül Bozkırı altın sahnesinde oyun boyu (h2_bozkir_v2 ilk karesi, 1080p). Soldan: çırak, v7-1, iki baltalı, v7-2.', font=font(21, True), fill=(235, 236, 238))
s = s.crop((0, 0, W, YS + 430)); s.save('okcu_kormos/okcu_kormos_v7_taslak.png'); print(s.size, OLC)
